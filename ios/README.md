# 今日省钱 iOS 原生壳工程

把现有的离线网页应用（`docs/`）装进一个原生 **WKWebView** 壳里，页面与数据和网页端保持一致：

- 完全离线，**不申请任何网络权限**，不加载远程资源；
- 页面资源打包在 App 内（`SaveToday/www/`），由 `Bundle` 本地读取；
- 数据通过 `window.SaveBridge` 写入 App 私有目录 `Application Support/SaveToday/savings_v1.json`（原子写入）；v1.1.0 在旧格式基础上增加了 `goals / snapshots`，旧记录（没有 `type` 字段）自动按「省下了」兼容；
- v1.1.1 起，原生读取会返回 `missing / ok / corrupt / readFailed` 状态，网页据此在原生文件与 `localStorage` 副本之间选择较新的一份；保存返回 Promise 回执，只有原生确认写入成功才提示「已保存」；
- 原生实现了同步读取、异步保存、剪贴板复制、Toast 提示，以及网页里用到的 `alert / confirm / prompt` 弹窗；Bridge 只接受主框架、应用内 `www` 目录发来的消息；
- 适配刘海屏/灵动岛和底部安全区（`viewport-fit=cover` + CSS `env(safe-area-inset-*)`），状态栏为绿底白字。

## 目录结构

```
ios/
├── SaveToday.xcodeproj/          # Xcode 工程（含共享 Scheme）
├── SaveToday/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── WebViewController.swift   # WKWebView + SaveBridge 桥接 + 键盘/弹窗/Toast
│   ├── Assets.xcassets/          # App 图标（已去除透明通道）、启动背景色
│   ├── Info.plist
│   └── www/                      # 来自 docs/ 的离线页面副本
├── sync-web.sh                   # 把 docs/ 同步到 www/
└── README.md
```

## 构建步骤（需要 macOS + Xcode）

> 📦 **未签名 IPA 下载**：到 [Releases](https://github.com/Monica-624/save-today-for-iOS/releases/latest) 下载 `SaveToday-for-iOS-<版本号>-unsigned.ipa`。
> 它是**未签名**的包，不能直接安装：请用 Sideloadly、爱思助手等工具配合自己的 Apple ID 自签名。免费账号签名 7 天有效。
> 也可以按下面的步骤用 Xcode 直接运行源码工程。

1. 从 Mac App Store 安装 **Xcode**（建议 15 及以上），首次启动后安装 iOS 平台组件。
2. 打开工程：
   ```bash
   open ios/SaveToday.xcodeproj
   ```
3. 在 Xcode 中选择 `SaveToday` target → **Signing & Capabilities**：
   - 勾选 **Automatically manage signing**；
   - 在 **Team** 里登录你的 Apple ID（免费个人 Team 即可）；
   - 如果 `com.guian.savetoday` 这个 Bundle Identifier 被占用，改成例如 `com.你的名字.savetoday`。
4. 连接 iPhone（需 iOS 15 及以上），选择设备后点击 **Run**。首次安装后需在手机「设置 → 通用 → VPN 与设备管理」中信任你的开发者证书。
   - 免费个人 Team 签名的 App 有效期 7 天，到期重新运行即可；
   - 付费开发者账号可导出 `.ipa`、TestFlight 或上架，签名有效期一年。
5. 也可以在模拟器中直接运行（不需要 Team）：
   ```bash
   cd ios
   xcodebuild -project SaveToday.xcodeproj -scheme SaveToday \
     -configuration Debug -sdk iphonesimulator \
     -derivedDataPath build build
   ```

### 命令行归档（可选）

```bash
cd ios
xcodebuild -project SaveToday.xcodeproj -scheme SaveToday \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath build/SaveToday.xcarchive archive \
  DEVELOPMENT_TEAM=你的TEAMID
```

归档完成后在 Xcode 的 **Organizer** 中选择 *Distribute App* 导出 IPA。

### 没有 Mac / Xcode？下载或自行构建未签名 IPA

- 直接下载：到 [Releases](https://github.com/Monica-624/save-today-for-iOS/releases/latest) 下载对应版本的 `SaveToday-for-iOS-<版本号>-unsigned.ipa`。
- 自己构建：仓库包含 `.github/workflows/ios-unsigned-ipa.yml`。在 GitHub 仓库页面进入 **Actions → Build iOS Unsigned IPA → Run workflow**，等待完成后下载 Artifact `SaveToday-for-iOS-unsigned-ipa`（内含当前版本的 IPA）。推送 `ios-v*` tag 时，工作流会自动创建 GitHub Release 并附上 IPA。
- 两种方式得到的都是**未签名**包，需要用 Sideloadly、爱思助手等工具配合你的 Apple ID 自签名后安装到 iPhone（免费账号 7 天有效期）。

## 数据备份与迁移

iOS App 与网页 PWA 使用相同的 JSON 数据格式。网页里点右上角「备份 → 复制备份」，把 JSON 粘贴到另一端的「备份 → 导入覆盖」即可迁移；两端数据默认互不影响，iOS 原生日志保存在 App 私有目录，清理 Safari 缓存不会影响它。

## 修改网页后同步

`ios/SaveToday/www/` 是 `docs/` 的副本。改完 `docs/index.html` 等文件后执行：

```bash
bash ios/sync-web.sh
```

## 说明与验证状态

- v1.1.1 的网页层通过了 22 项浏览器自动化测试（原有 13 项，另加存储版本、原生保存失败回退、金额边界、导入校验、目标排除与大额确认等）；Xcode 27.3 + iOS 27.3 模拟器（iPhone 18 Pro）上实际构建、安装、启动成功，原生保存 / 重启重载也已在模拟器冒烟验证。
- v1.1.1 的 `Release` 真机（`iphoneos`）无签名构建通过；v1.0.0 已在真机上通过 Xcode 签名运行。真机键盘、安全区、iPad 浮动键盘与 iOS 15 最低版本仍建议自行确认。
- 第一次用 Xcode 打开时如提示“需要更新到推荐的设置”，直接确认即可；不要删除 `www` 文件夹资源。
- 网页端（PWA）也同步做了 iOS 适配：`viewport-fit=cover`、安全区 padding、`apple-touch-icon`、`black-translucent` 状态栏样式、输入框字号 16px 防止聚焦自动缩放。

### 浏览器回归测试怎么跑

最省事的方式（自动启动本地服务、无头 Chrome，22 项跑完自动退出）：

```bash
python3 tests/run_tests.py
```

也可以手动打开：

```bash
python3 -m http.server 8765 --bind 127.0.0.1
# 另开终端：Chrome 打开 http://127.0.0.1:8765/tests/v11.test.html
```

测试页会逐项显示 PASS / FAIL，最终在页面顶部给出 `DONE N passed, 0 failed`。
