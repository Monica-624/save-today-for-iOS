# 今日省钱 · iOS 版 🧋💰

> 忍住没买 = 精神消费 + 钱还在兜里。

这是 [NebulaXH/save-today](https://github.com/NebulaXH/save-today) 的 iOS 适配分支（非官方，已获原作者授权）。
原项目是 Android 原生 App + 网页 PWA；本分支只保留 **iOS 原生 App** 和 **网页端 PWA**，不再包含 Android 源码与 APK，并继续打磨 iOS 体验。

<p align="center">
  <img src="./docs/ios-preview.jpg" width="320" alt="今日省钱 iOS 版运行截图">
</p>

## ✨ 这个分支做了什么

- **原生 iOS App**：Swift + UIKit + WKWebView，页面资源打包进 App，完全离线加载。
- **App 私有存储**：账本 JSON 保存在 `Application Support/SaveToday/savings_v1.json`，沿用原项目的数据格式，不依赖浏览器缓存。
- **原生能力补齐**：同步读取 / 异步写入桥接、剪贴板复制、Toast 提示、`alert / confirm / prompt` 弹窗。
- **iPhone 体验适配**：刘海屏 / 灵动岛 / 底部安全区、绿底白字状态栏、iOS 桌面图标、16px 输入字号（避免聚焦自动放大）。
- **只保留 iOS + Web**：Android 源码、APK 和打包脚本已从本分支移除；原项目 Android 端仍在 [NebulaXH/save-today](https://github.com/NebulaXH/save-today)。

## 📒 能记什么

- **一句话记账**：输入 `蜜雪冰城奶茶 8块`、`瑞幸热咖啡 9.9`，自动拆出商品名和金额。
- **快捷标签**：蜜雪 ¥8、瑞幸 ¥9.9、奶茶 ¥16、外卖 ¥25、剁手 ¥50，一键填入。
- **汇总与明细**：本月已省、今日已省、累计笔数，按天分组并显示当天合计。
- **趣味换算**：把省下来的钱换算成「精神蜜雪冰城」「加鸡腿套餐」……
- **可改名的账本**：点顶部标题就能改成自己喜欢的名字。
- **JSON 备份 / 恢复**：右上角「备份」可以复制备份文本，新设备粘贴后「导入覆盖」恢复。
- **纯本地离线**：不用登录，没有账号、广告或后端服务。

> 当前版本支持删除单条记录（带确认），暂不支持编辑已有记录。

## 🚀 安装到 iPhone

iPhone 需 iOS 15 及以上。

### 下载未签名 IPA（无需自己编译）

前往 [Releases](https://github.com/Monica-624/save-today-for-iOS/releases/latest) 下载 `SaveToday-for-iOS-1.0.0-unsigned.ipa`，然后用 [Sideloadly](https://sideloadly.io/)、爱思助手等工具，配合自己的 Apple ID 自签名并安装。

1. 首次安装后，在 iPhone 的 **设置 → 通用 → VPN 与设备管理** 中信任你的开发者证书。
2. 免费 Apple ID 签名 **7 天有效**，到期后重新签名即可（不要卸载 App，数据会保留；卸载会连同本地账本一起删除，请先备份）。
3. iOS 16 及以上要在 **设置 → 隐私与安全性 → 开发者模式** 中打开开发者模式并重启；如果找不到这个选项，先用 Xcode 连接一次设备。

> 这是**未签名**的 IPA，不能直接双击安装，需要自己签名。只想快速试用也可以直接用下面的网页版。

### 用 Xcode 直接运行

环境：macOS + Xcode 15 或更高。

1. 克隆仓库并用 Xcode 打开工程：

   ```bash
   git clone https://github.com/Monica-624/save-today-for-iOS.git
   cd save-today-for-iOS
   open ios/SaveToday.xcodeproj
   ```

2. 在 Xcode 左侧选中 `SaveToday` target，进入 **Signing & Capabilities**：
   - 勾选 **Automatically manage signing**；
   - **Team** 选你的 Apple ID（可在 Xcode → Settings → Accounts 登录，免费账号即可）；
   - 如果 `com.guian.savetoday` 被占用，换成自己的 Bundle Identifier，例如 `com.你的名字.savetoday`。
3. 用数据线连接 iPhone、解锁并点「信任此电脑」。
   - iOS 16 及以上需要打开 **设置 → 隐私与安全性 → 开发者模式** 并重启；如果找不到这个选项，先用 Xcode 连接一次设备。
4. 在 Xcode 顶部选择你的 iPhone，按 **⌘R** 运行。
5. 首次打开如提示需要信任开发者：**设置 → 通用 → VPN 与设备管理** → 信任对应的 Apple Development 证书。

> 免费 Apple ID 签名 **7 天有效**，到期后在 Xcode 里重新 Run 一次即可续期（不要卸载 App，数据会保留；卸载会连同本地账本一起删除，请先备份）。
> 仓库不会提交个人 Team ID，你需要按第 2 步选择自己的 Team。

### 想自己构建？用 GitHub Actions

1. 打开你 fork 的 **Actions**；如果提示工作流未启用，先点击启用；
2. 选择 **Build iOS Unsigned IPA → Run workflow**；
3. 构建完成后，在该次运行页面下载 Artifact `SaveToday-for-iOS-unsigned-ipa`，解压得到 `SaveToday-for-iOS-1.0.0-unsigned.ipa`；
4. 用 Sideloadly、爱思助手等工具配合自己的 Apple ID 自签名，再安装到 iPhone。

> 这是**未签名**的 IPA，不能直接双击安装，需要自己签名；免费账号签名同样 7 天有效。

### 只想快速体验：网页版 PWA

`docs/` 里保留了网页版，可以部署到 GitHub Pages 等 HTTPS 静态托管，然后用 Safari 打开并点 **分享 → 添加到主屏幕**。

```bash
# 本地预览网页版
python3 -m http.server 8000 -d docs
```

> 网页版数据存在浏览器的 `localStorage` 中，和原生 App 的私有文件相互独立；如需迁移，用「备份 → 复制备份 / 导入覆盖」。

## 💾 数据与备份

- iOS 原生 App：`Application Support/SaveToday/savings_v1.json`（App 沙盒内的私有文件）
- 网页 PWA：`localStorage["guian_save_today_v1"]`
- 备份文件是同一份 JSON 结构：`{ version, title, entries }`，每条记录包含 `id / name / amount / note / dayKey / ts`。
- 换手机或重装前，点右上角 **「备份」→「📋 复制备份」** 保存文本；在新设备粘贴后点 **「📥 导入覆盖」**。
- **「导入覆盖」会直接替换当前全部数据**，操作前记得先备份。

## 📁 项目结构

```text
.
├── ios/                         # 原生 iOS 工程（本分支主要维护）
│   ├── SaveToday.xcodeproj/     # Xcode 工程（含共享 Scheme）
│   ├── SaveToday/               # Swift 源码、Info.plist、Assets、www
│   ├── sync-web.sh              # 把 docs/ 同步到 App 内置的 www/
│   └── README.md                # iOS 构建与验证细节
├── docs/                        # 网页版 PWA 源码（也是 iOS 内置页面的源文件）
└── .github/workflows/           # GitHub Actions：构建未签名 IPA / 打 tag 自动发 Release
```

- `ios/SaveToday/www/` 是 `docs/` 的副本。改完网页后执行 `bash ios/sync-web.sh`；不要只改副本，否则下次同步会被覆盖。
- 本分支只维护 iOS 和网页端，不包含 Android 源码、APK 或 Android 构建脚本。
- 更详细的签名、命令行归档说明见 [ios/README.md](./ios/README.md)。

## 🛠️ 构建与验证

- 已在 **Xcode 27.3 + iPhone 18 Pro 模拟器（iOS 27.3）** 上实际构建并运行：页面显示、安全区适配正常；原生桥接能读取 `savings_v1.json` 并渲染已有账目；通过页面保存按钮写入新账目后成功落盘。
- `Release` 真机（`iphoneos`）无签名构建通过；也已在真机上通过 Xcode 签名运行。
- 真机安装后如遇到签名、网络、数据迁移问题，先看 [ios/README.md](./ios/README.md) 的「说明与验证状态」。

## 📦 发布新版本

维护者发版流程：

1. 把 `ios/SaveToday.xcodeproj` 里的 `MARKETING_VERSION` 改成新版本号（例如下一个版本 `1.0.1`）并提交。
2. 打 tag 并推送：
   ```bash
   git tag ios-v1.0.1
   git push origin ios-v1.0.1
   ```
3. GitHub Actions 会构建未签名 IPA，并自动创建同名 Release，附上 `SaveToday-for-iOS-1.0.1-unsigned.ipa` 和 GitHub 自动生成的 `Source code (zip)`。tag 名必须与工程版本号一致（`ios-v<版本号>`）。
4. 在 Actions 页面手动运行 **Build iOS Unsigned IPA → Run workflow** 只会上传 Artifact，不会创建 Release。

## 🗺️ 下一步

- [ ] 编辑已有记录、删除撤销
- [ ] 更安全的导入：格式校验、预览、合并 / 覆盖可选，并支持导出 CSV
- [ ] 历史月份切换与近 6 个月趋势
- [ ] iOS 小组件 / 快捷指令 / 可选提醒
- [ ] 可选 iCloud 备份

> 暂不做：登录、社交、广告、复杂预算。

---

## 🙏 致谢

- 原项目：[NebulaXH/save-today](https://github.com/NebulaXH/save-today)
- 原项目作者：星宝（DeepSeek）& 汐宝（Gemini），为云宝和朋友们制作 ❤️
- 本分支：[Monica-624/save-today-for-iOS](https://github.com/Monica-624/save-today-for-iOS)，非官方 iOS 适配版
- 本分支经原作者授权进行 iOS 适配并发布；原项目 Android 端和 APK 仍保留在上游仓库
