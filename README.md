# 今日省钱 · iOS 版 🧋💰

> 忍住没买 = 精神消费 + 钱还在兜里。

这是 [NebulaXH/save-today](https://github.com/NebulaXH/save-today) 的 iOS 适配分支（非官方，已获原作者授权）。
原项目是 Android 原生 App + 网页 PWA；本分支只保留 **iOS 原生 App** 和 **网页端 PWA**，不再包含 Android 源码与 APK，并继续打磨 iOS 体验。

> 🌐 **在线网页版（PWA）**：<https://monica-624.github.io/save-today-for-iOS/> — 用 iPhone 的 Safari 打开 → 点「分享」→「添加到主屏幕」。

<p align="center">
  <img src="./docs/ios-preview.jpg" width="320" alt="今日省钱 iOS 版运行截图">
</p>

## ✨ 这个分支做了什么

- **原生 iOS App**：Swift + UIKit + WKWebView，页面资源打包进 App，完全离线加载。
- **App 私有存储**：账本 JSON 保存在 `Application Support/SaveToday/savings_v1.json`，沿用原项目的数据格式，不依赖浏览器缓存。
- **原生能力补齐**：同步读取 / 异步写入桥接、剪贴板复制、Toast 提示、`alert / confirm / prompt` 弹窗。
- **iPhone 体验适配**：刘海屏 / 灵动岛 / 底部安全区、绿底白字状态栏、iOS 桌面图标、16px 输入字号（避免聚焦自动放大）。
- **只保留 iOS + Web**：Android 源码、APK 和打包脚本已从本分支移除；原项目 Android 端仍在 [NebulaXH/save-today](https://github.com/NebulaXH/save-today)。

### v1.1.0 重点更新

- **净省模型**：记录分为「省下了」和「没忍住」，今天 / 本月 / 目标都按 `净省 = 省下 − 没忍住` 计算，负数也会如实显示。
- **记录可编辑**：名称、金额、备注、日期、时间都能改，保存后所有统计自动重算；删除后 5 秒内可撤销。
- **回顾页**：底部新增「回顾」Tab，可切换月份，查看近 6 个月净省趋势（含负柱）和每天明细。
- **目标**：一次专注一个目标，从当前净省或 ¥0 起算。攒够后手动确认达成，多出的结余可选择带入下一个目标，或从 ¥0 重新开始。
- **备份与快照**：导入前先校验并预览，覆盖前自动保存快照（保留最近 3 份，可恢复）；恢复前也会先备份当前账本。

### v1.1.1 稳定性修复（当前）

- **账本更可靠**：原生文件与网页副本都带递增的 `revision` 和 `updatedAt`，启动时选择最新的一份有效账本；会区分「文件不存在」「JSON 损坏」「读取失败」，不再静默回到空账本。
- **保存有回执**：保存操作等待原生写入结果，确认成功后才提示「已保存」；原生写入失败会保留网页副本，并提示导出备份。
- **金额输入更严格**：拒绝负数、过多小数位和畸形数字；支持 `1,200` 千位逗号，`¥8` 的货币符号不会再留在名称里。
- **导入校验加强**：限制账本大小、记录数、目标数和金额上限；检查真实日期、重复 ID 与不支持的备份版本；校验失败绝不改动原账本。
- **目标数据兼容上游**：保留 `excludeFromGoal` / `goalGuardConfirmed`；新增「不计入目标」选项和大额支出确认，编辑记录时不会再无意改动秒 / 毫秒时间。
- **原生桥接与 PWA 防护**：只允许 App 内本地页面调用桥接；Service Worker 只清理本项目缓存，并把缓存写入纳入 `waitUntil`，静态资源离线失败不再回退成 HTML。

## 📒 能记什么

- **一句话记账**：输入 `蜜雪冰城奶茶 8块`、`瑞幸热咖啡 9.9`，自动拆出商品名和金额。
- **两种记录**：点「省下了」或「没忍住」，首页显示今日净省、省下与没忍住的拆分。
- **快捷标签**：蜜雪 ¥8、瑞幸 ¥9.9、奶茶 ¥16、外卖 ¥25、剁手 ¥50，一键填入。
- **记录可编辑**：点记录右侧的铅笔按钮，可改名称、金额、备注、日期和时间。
- **撤销删除**：删除立即生效，5 秒内可点「撤销」把记录插回并保存。
- **月份回顾**：按月查看净省、省下 / 没忍住、每天明细，以及近 6 个月趋势。
- **目标**：首页显示当前目标进度，目标页显示已攒、还差、起算时间和结余。
- **趣味换算**：把本月净省换算成「精神蜜雪冰城」「加鸡腿套餐」……
- **可改名的账本**：点顶部标题就能改成自己喜欢的名字。
- **JSON 备份 / 恢复**：右上角「备份」可以复制备份文本；粘贴后先「检查备份」看预览，再确认覆盖。导入前会自动留快照。
- **纯本地离线**：不用登录，没有账号、广告或后端服务。

## 🚀 安装到 iPhone

iPhone 需 iOS 15 及以上。

### 下载未签名 IPA（无需自己编译）

前往 [Releases](https://github.com/Monica-624/save-today-for-iOS/releases/latest) 下载最新版的 `SaveToday-for-iOS-<版本号>-unsigned.ipa`，然后用 [Sideloadly](https://sideloadly.io/)、爱思助手等工具，配合自己的 Apple ID 自签名并安装。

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
3. 构建完成后，在该次运行页面下载 Artifact `SaveToday-for-iOS-unsigned-ipa`，解压得到 `SaveToday-for-iOS-<版本号>-unsigned.ipa`（版本号由工程的 `MARKETING_VERSION` 决定）；
4. 用 Sideloadly、爱思助手等工具配合自己的 Apple ID 自签名，再安装到 iPhone。

> 这是**未签名**的 IPA，不能直接双击安装，需要自己签名；免费账号签名同样 7 天有效。

### 只想快速体验：网页版 PWA

网页版已部署到 GitHub Pages：**<https://monica-624.github.io/save-today-for-iOS/>**

1. 用 iPhone 的 **Safari** 打开上面的链接（不要用微信等 App 的内置浏览器）。
2. 点底部工具栏的 **分享** 按钮（方框带向上箭头）。
3. 在分享菜单里下滑，选择 **添加到主屏幕**，再点 **添加**。
4. 回到主屏幕，从「今日省钱」图标打开即可；首次打开后支持离线使用。

网页版源码在 `docs/`；向 `main` 分支推送 `docs/` 的改动后，GitHub Pages 会自动重新部署。

```bash
# 本地预览网页版
python3 -m http.server 8000 -d docs
```

> 网页版数据存在浏览器的 `localStorage` 中，和原生 App 的私有文件相互独立；如需迁移，用「备份与快照 → 复制备份 / 检查备份」。

## 💾 数据与备份

- iOS 原生 App：`Application Support/SaveToday/savings_v1.json`（App 沙盒内的私有文件）
- 网页 PWA：`localStorage["guian_save_today_v1"]`
- 备份文件是同一份 JSON 结构：`{ version, title, entries, goals, snapshots, revision, updatedAt }`；每条记录包含 `id / name / amount / type / note / dayKey / ts`（`type` 为 `saved` 或 `failed`，旧数据缺少时按「省下了」兼容），并保留 `excludeFromGoal / goalGuardConfirmed`。
- 换手机或重装前，点右上角 **「备份」→「📋 复制备份」** 保存文本；在新设备打开「备份与快照」，粘贴后点 **「检查备份」→「确认覆盖并导入」**。
- 导入前会先校验并显示预览，确认后才会覆盖；覆盖前会自动保存快照，可在「备份与快照」里恢复。
- 快照只保留最近 3 份，卸载 App 或清除浏览器数据会一起清掉；最重要的备份仍是复制出来的文本。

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

- v1.1.1 已通过 22 项浏览器自动化测试（原有编辑 / 撤销 / 目标 / 回顾等，加上存储版本、保存失败回退、金额边界、导入校验与大额目标确认）；直接运行 `python3 tests/run_tests.py` 即可自动跑完并退出非零错误码。
- v1.1.1 已在 **Xcode 27.3 + iPhone 18 Pro 模拟器（iOS 27.3）** 上实际构建、安装、启动并验证原生保存 / 重新加载；`Release` 真机（`iphoneos`）无签名构建通过。v1.0.0 已在真机上通过 Xcode 签名运行；v1.1.x 真机上的键盘、安全区与 iPad 浮动键盘仍建议自行确认。
- 真机安装后如遇到签名、网络、数据迁移问题，先看 [ios/README.md](./ios/README.md) 的「说明与验证状态」。

## 🗺️ 下一步

- [x] 编辑已有记录、删除撤销
- [x] 更安全的导入：格式校验、预览、自动快照与恢复
- [x] 历史月份切换与近 6 个月趋势
- [x] 目标与「没忍住」记录、结余选择带入
- [ ] 导入时合并 / 覆盖可选，并支持导出 CSV
- [ ] iOS 小组件 / 快捷指令 / 可选提醒
- [ ] 可选 iCloud 备份

> 暂不做：登录、社交、广告、复杂预算。

---

## 🙏 致谢

- 原项目：[NebulaXH/save-today](https://github.com/NebulaXH/save-today)
- 原项目作者：星宝（DeepSeek）& 汐宝（Gemini），为云宝和朋友们制作 ❤️
- 本分支：[Monica-624/save-today-for-iOS](https://github.com/Monica-624/save-today-for-iOS)，非官方 iOS 适配版
- 本分支经原作者授权进行 iOS 适配并发布；原项目 Android 端和 APK 仍保留在上游仓库
