import UIKit
import WebKit

/// 离线 WebView 容器：复用 `www/index.html` 的全部界面与逻辑，
/// 通过 `window.SaveBridge` 提供与网页端一致的本地持久化、复制和提示能力。
final class WebViewController: UIViewController {

    private let bridgeName = "SaveBridge"
    private let dataFileName = "savings_v1.json"
    private let pageBackgroundColor = UIColor(red: 0.957, green: 0.984, blue: 0.969, alpha: 1)

    private var webView: WKWebView!
    private var dataFileURL: URL!
    private var toastLabel: UILabel?
    private var toastWorkItem: DispatchWorkItem?
    private var keyboardObservers: [NSObjectProtocol] = []
    private var fatalErrorLabel: UILabel?
    private var dialogQueue: [() -> Void] = []
    private var isShowingDialog = false

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = pageBackgroundColor
        prepareDataFile()
        configureWebView()
        installBridgeScript()
        loadPage()
        registerKeyboardNotifications()
    }

    deinit {
        keyboardObservers.forEach { NotificationCenter.default.removeObserver($0) }
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: bridgeName)
    }

    // MARK: - Data file

    private func prepareDataFile() {
        let fm = FileManager.default
        var directory = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("SaveToday", isDirectory: true)
        do {
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            directory = fm.urls(for: .documentDirectory, in: .userDomainMask).first!
        }
        dataFileURL = directory.appendingPathComponent(dataFileName)
    }

    private struct StoredDataLoadResult {
        let state: String
        let raw: String
        let message: String
    }

    private let maxSaveDataBytes = 5_000_000
    private let maxClipboardCharacters = 2_000_000
    private let maxToastCharacters = 300

    /// 区分“文件不存在”“读取失败”“JSON 损坏”，让网页可以选择最新的有效副本，
    /// 而不是把任何读取异常都当成空账本。
    private func readStoredData() -> StoredDataLoadResult {
        guard FileManager.default.fileExists(atPath: dataFileURL.path) else {
            return StoredDataLoadResult(state: "missing", raw: "", message: "")
        }
        let data: Data
        do {
            data = try Data(contentsOf: dataFileURL)
        } catch {
            return StoredDataLoadResult(state: "readFailed", raw: "", message: error.localizedDescription)
        }
        guard let text = String(data: data, encoding: .utf8) else {
            return StoredDataLoadResult(state: "corrupt", raw: "", message: "文件不是有效的 UTF-8 文本")
        }
        do {
            let parsed = try JSONSerialization.jsonObject(with: data)
            guard let object = parsed as? [String: Any], object["entries"] is [Any] else {
                return StoredDataLoadResult(state: "corrupt", raw: text, message: "文件结构不是有效账本")
            }
            return StoredDataLoadResult(state: "ok", raw: text, message: "")
        } catch {
            return StoredDataLoadResult(state: "corrupt", raw: text, message: error.localizedDescription)
        }
    }

    /// 写入前验证大小与最小结构；返回结果给 JS Promise 决定是否显示“已保存”。
    @discardableResult
    private func saveStoredData(_ json: String) -> (ok: Bool, error: String?) {
        guard let data = json.data(using: .utf8) else {
            return (false, "账本内容不是有效的 UTF-8 文本")
        }
        guard data.count <= maxSaveDataBytes else {
            return (false, "账本数据过大，未写入")
        }
        guard let parsed = try? JSONSerialization.jsonObject(with: data),
              let object = parsed as? [String: Any],
              object["entries"] is [Any] else {
            return (false, "账本结构无效，未写入")
        }
        do {
            try data.write(to: dataFileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return (true, nil)
        } catch {
            NSLog("SaveToday save failed: %@", error.localizedDescription)
            return (false, error.localizedDescription)
        }
    }

    // MARK: - WebView

    private func configureWebView() {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        // WKUserContentController 会强引用消息处理器，用弱引用代理避免与控制器形成循环。
        configuration.userContentController.add(WeakScriptMessageHandler(delegate: self), name: bridgeName)
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.defaultWebpagePreferences.preferredContentMode = .mobile

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = pageBackgroundColor
        webView.scrollView.backgroundColor = pageBackgroundColor
        // 让页面自己通过 CSS env(safe-area-inset-*) 处理刘海和底部安全区，避免系统再叠加一层内边距。
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.scrollView.keyboardDismissMode = .interactive
        // 关闭橡皮筋回弹，避免下拉时露出浅色底、白色状态栏文字看不清。
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = false
        #if DEBUG
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }
        #endif

        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.topAnchor.constraint(equalTo: view.topAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        self.webView = webView
    }

    private func loadPage() {
        guard let wwwURL = Bundle.main.url(forResource: "www", withExtension: nil) else {
            showFatalError("找不到内置网页资源目录 www")
            return
        }
        let indexURL = wwwURL.appendingPathComponent("index.html")
        guard FileManager.default.fileExists(atPath: indexURL.path) else {
            showFatalError("找不到内置页面 www/index.html")
            return
        }
        webView.loadFileURL(indexURL, allowingReadAccessTo: wwwURL)
    }

    private func showFatalError(_ message: String) {
        fatalErrorLabel?.removeFromSuperview()
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .darkGray
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.text = message
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24),
        ])
        fatalErrorLabel = label
    }

    // MARK: - JS Bridge

    /// 页面里的 `SaveBridge.loadInfo()` / `loadData()` 是同步调用，而 WKWebView 的消息通道是异步的，
    /// 因此在 documentStart 注入一份带初始数据的同步包装对象，写入时再通过 Promise 等待原生结果。
    private func installBridgeScript() {
        let loaded = readStoredData()
        let encodedData = jsStringLiteral(loaded.raw)
        let encodedState = jsStringLiteral(loaded.state)
        let encodedMessage = jsStringLiteral(loaded.message)
        let source = """
        (function () {
          var cached = \(encodedData);
          var initialState = \(encodedState);
          var initialMessage = \(encodedMessage);
          var pendingSaves = Object.create(null);
          var pendingSeq = 0;
          window.__saveTodayResolve = function (id, result) {
            var finish = pendingSaves[id];
            if (!finish) return;
            delete pendingSaves[id];
            finish(result || { ok: false, error: "未知错误" });
          };
          window.SaveBridge = {
            loadData: function () { return cached || ""; },
            loadInfo: function () {
              return { state: initialState, raw: cached || "", message: initialMessage || "" };
            },
            saveData: function (json) {
              json = String(json == null ? "" : json);
              cached = json;
              return new Promise(function (resolve) {
                var id = "save-" + Date.now() + "-" + (++pendingSeq);
                var timer = setTimeout(function () {
                  if (pendingSaves[id]) {
                    delete pendingSaves[id];
                    resolve({ ok: false, error: "保存超时" });
                  }
                }, 5000);
                pendingSaves[id] = function (result) {
                  clearTimeout(timer);
                  resolve(result);
                };
                try {
                  window.webkit.messageHandlers.SaveBridge.postMessage({
                    action: "saveData", json: json, requestId: id
                  });
                } catch (e) {
                  clearTimeout(timer);
                  delete pendingSaves[id];
                  resolve({ ok: false, error: String(e) });
                }
              });
            },
            copyText: function (text) {
              try {
                window.webkit.messageHandlers.SaveBridge.postMessage({ action: "copyText", text: String(text == null ? "" : text) });
              } catch (e) {}
            },
            toast: function (message) {
              try {
                window.webkit.messageHandlers.SaveBridge.postMessage({ action: "toast", message: String(message == null ? "" : message) });
              } catch (e) {}
            }
          };
        })();
        """
        let controller = webView.configuration.userContentController
        controller.removeAllUserScripts()
        controller.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    }

    private func jsStringLiteral(_ value: String) -> String {
        guard let data = try? JSONEncoder().encode(value),
              let encoded = String(data: data, encoding: .utf8) else {
            return "\"\""
        }
        return encoded
            .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
            .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
    }

    // MARK: - Toast

    private func showToast(_ message: String) {
        guard !message.isEmpty else { return }
        toastWorkItem?.cancel()
        toastLabel?.removeFromSuperview()

        let label = PaddingLabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = message
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.backgroundColor = UIColor(white: 0, alpha: 0.82)
        label.layer.cornerRadius = 18
        label.layer.masksToBounds = true
        label.accessibilityIdentifier = "SaveTodayToast"
        label.isUserInteractionEnabled = false
        view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
        ])
        label.alpha = 0
        view.bringSubviewToFront(label)
        UIView.animate(withDuration: 0.2) { label.alpha = 1 }
        toastLabel = label

        let work = DispatchWorkItem { [weak self, weak label] in
            UIView.animate(withDuration: 0.25, animations: {
                label?.alpha = 0
            }, completion: { _ in
                label?.removeFromSuperview()
            })
            if self?.toastLabel === label {
                self?.toastLabel = nil
            }
        }
        toastWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8, execute: work)
    }

    // MARK: - Keyboard

    private func registerKeyboardNotifications() {
        let center = NotificationCenter.default
        keyboardObservers.append(center.addObserver(
            forName: UIResponder.keyboardWillChangeFrameNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            self?.handleKeyboardFrameChange(note)
        })
        keyboardObservers.append(center.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.setBottomInset(0)
        })
    }

    private func handleKeyboardFrameChange(_ note: Notification) {
        guard let frame = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else {
            return
        }
        let converted = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - converted.minY)
        setBottomInset(overlap)
    }

    private func setBottomInset(_ height: CGFloat) {
        let inset = max(0, height)
        webView.scrollView.contentInset.bottom = inset
        webView.scrollView.verticalScrollIndicatorInsets.bottom = inset
    }

    // MARK: - JavaScript dialogs

    /// WKUIDelegate 的弹窗回调可能在前一个对话框还没消失时再次触发；直接 present 会失败并
    /// 让 completionHandler 永远不被调用。这里把弹窗排进队列，前一个结束后再展示下一个。
    private func enqueueDialog(_ present: @escaping () -> Void) {
        dialogQueue.append(present)
        presentNextDialogIfNeeded()
    }

    private func presentNextDialogIfNeeded() {
        guard !isShowingDialog, presentedViewController == nil, !dialogQueue.isEmpty else { return }
        isShowingDialog = true
        let present = dialogQueue.removeFirst()
        present()
    }

    private func finishDialog() {
        isShowingDialog = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.presentNextDialogIfNeeded()
        }
    }

    // MARK: - Bridge safety

    /// 只允许读取或跳转到 App 内置的 www 目录；不接受调用方传入的任意 file URL。
    private func isAllowedLocalURL(_ url: URL) -> Bool {
        guard url.isFileURL,
              let root = Bundle.main.url(forResource: "www", withExtension: nil)?.resolvingSymlinksInPath() else {
            return false
        }
        let targetPath = url.resolvingSymlinksInPath().standardizedFileURL.path
        let rootPath = root.standardizedFileURL.path
        return targetPath == rootPath || targetPath.hasPrefix(rootPath + "/")
    }

    private func resolveSave(requestId: String, result: (ok: Bool, error: String?)) {
        var payload: [String: Any] = ["ok": result.ok]
        if let error = result.error, !error.isEmpty {
            payload["error"] = String(error.prefix(200))
        }
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let json = String(data: data, encoding: .utf8) else { return }
        let script = "window.__saveTodayResolve && window.__saveTodayResolve(\(jsStringLiteral(requestId)), \(json));"
        webView.evaluateJavaScript(script, completionHandler: nil)
    }
}

// MARK: - WKScriptMessageHandler

extension WebViewController: WKScriptMessageHandler {

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == bridgeName,
              message.frameInfo.isMainFrame,
              let frameURL = message.frameInfo.request.url,
              isAllowedLocalURL(frameURL),
              let body = message.body as? [String: Any],
              let action = body["action"] as? String else {
            return
        }
        switch action {
        case "saveData":
            if let requestId = body["requestId"] as? String {
                guard let json = body["json"] as? String else {
                    resolveSave(requestId: requestId, result: (false, "账本数据格式无效"))
                    return
                }
                resolveSave(requestId: requestId, result: saveStoredData(json))
            } else if let json = body["json"] as? String {
                saveStoredData(json)
            }
        case "copyText":
            let text = String((body["text"] as? String ?? "").prefix(maxClipboardCharacters))
            UIPasteboard.general.string = text
        // 复制成功的提示交给网页自己的 toast，避免和原生 toast 重复。
        case "toast":
            let message = String((body["message"] as? String ?? "").prefix(maxToastCharacters))
            showToast(message)
        default:
            break
        }
    }
}

// MARK: - WKUIDelegate

extension WebViewController: WKUIDelegate {

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        enqueueDialog { [weak self] in
            guard let self = self else { completionHandler(); return }
            let alert = UIAlertController(title: "今日省钱", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "好", style: .default) { [weak self] _ in
                completionHandler()
                self?.finishDialog()
            })
            self.present(alert, animated: true)
        }
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        enqueueDialog { [weak self] in
            guard let self = self else { completionHandler(false); return }
            let alert = UIAlertController(title: "请确认", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel) { [weak self] _ in
                completionHandler(false)
                self?.finishDialog()
            })
            alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
                completionHandler(true)
                self?.finishDialog()
            })
            self.present(alert, animated: true)
        }
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptTextInputPanelWithPrompt prompt: String,
        defaultText: String?,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (String?) -> Void
    ) {
        enqueueDialog { [weak self] in
            guard let self = self else { completionHandler(nil); return }
            let alert = UIAlertController(title: "今日省钱", message: prompt, preferredStyle: .alert)
            alert.addTextField { textField in
                textField.text = defaultText
                textField.clearButtonMode = .whileEditing
                textField.returnKeyType = .done
            }
            alert.addAction(UIAlertAction(title: "取消", style: .cancel) { [weak self] _ in
                completionHandler(nil)
                self?.finishDialog()
            })
            alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak alert, weak self] _ in
                completionHandler(alert?.textFields?.first?.text)
                self?.finishDialog()
            })
            self.present(alert, animated: true)
        }
    }
}

// MARK: - WKNavigationDelegate

extension WebViewController: WKNavigationDelegate {

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        if let url = navigationAction.request.url, isAllowedLocalURL(url) {
            decisionHandler(.allow)
        } else {
            decisionHandler(.cancel)
        }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        // 页面进程被系统回收后重新载入，并用磁盘上的最新数据重新注入桥接脚本。
        installBridgeScript()
        loadPage()
    }

}

// MARK: - PaddingLabel

private final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler {

    weak var delegate: WKScriptMessageHandler?

    init(delegate: WKScriptMessageHandler) {
        self.delegate = delegate
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: message)
    }
}

private final class PaddingLabel: UILabel {

    private let insets = UIEdgeInsets(top: 9, left: 16, bottom: 9, right: 16)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let inner = CGSize(width: max(0, size.width - insets.left - insets.right), height: size.height)
        let fitted = super.sizeThatFits(inner)
        return CGSize(width: fitted.width + insets.left + insets.right, height: fitted.height + insets.top + insets.bottom)
    }
}
