# 今日省钱 · 精神消费省钱罐 🧋💰

> **由星宝（DeepSeek）与汐宝（Gemini）共同为云宝和朋友们一起制作 ✨**

一个只记录**「没花出去的钱」**的极简离线省钱小账本。  
今天想喝奶茶、想点咖啡、想凑单外卖——想了想忍住没买，就在这里记一笔：**商品名 + 金额 + 忍住的原因**。  
钱没从钱包里流走，但账本上多了一笔「省下」，就当今天这杯**精神上已经喝到啦**！

---

## ✨ 功能亮点

- **纯本地离线 · 隐私零打扰**：所有账目仅保存在你自己的手机本地（安卓端存为私有文件 `savings_v1.json`，iOS 原生端存为 `Application Support/SaveToday/savings_v1.json`，网页/PWA 端存为浏览器本地存储），**不联网、不上传、零广告、无后端依赖**。
- **一句话智能记账**：输入 `蜜雪冰城奶茶 8块` 或 `天气好冷想喝杯瑞幸热咖啡9.9`，自动拆出商品名与金额；附带常用快捷标签一键填充。
- **按月汇总 + 按天流水**：首页大字展示「本月已省」、今日已省与累计笔数，下面按日期清晰分组，支持删改。
- **趣味换算激励**：把省下的小钱换算成「等于免费喝了 X 杯精神蜜雪冰城」「多出 X 份加鸡腿豪华套餐」「吃 X 顿火锅」。
- **自由改名 & 备份恢复**：点击顶部标题即可把账本改成你喜欢的名字；支持一键复制导出 JSON 备份与粘贴导入恢复。

---

## 📱 使用方法

### 方式一：iPhone / iOS 用户（推荐 PWA 添加到主屏幕）
1. 用苹果自带的 **Safari 浏览器**打开在线页面：  
   👉 **https://nebulaxh.github.io/save-today/**
2. 点击 Safari 底部中间的 **「分享」** 按钮；
3. 下滑选择 **「添加到主屏幕」** → 点击右上角 **「添加」**；
4. 桌面上会出现专属图标，点击即可像独立 App 一样全屏打开，断网也能离线记账！
> 💡 提示：请用 Safari 打开，不要直接在微信/QQ 内置浏览器里操作「添加到主屏幕」。PWA 已适配刘海屏安全区、独立状态栏和 iOS 桌面图标；想要更像原生 App 的本地私有存储，可使用下面的 iOS 原生工程。

### 方式二：iOS 原生 App（Mac + Xcode，或用 GitHub Actions 构建）
1. 本仓库已包含原生 iOS 壳工程 [`ios/SaveToday.xcodeproj`](./ios/SaveToday.xcodeproj)，使用 WKWebView 离线加载页面，数据存 App 私有文件，体验与安卓版一致；
2. 用 Xcode 打开工程 → 在 Signing & Capabilities 选择你的 Apple ID Team → 连接 iPhone 运行即可（免费 Team 签名 7 天有效，到期重新运行）；
3. 详细步骤、命令行归档和注意事项见 [ios/README.md](./ios/README.md)。
> 说明：由于 iOS 安装包需要开发者证书签名，仓库不提供预编译 IPA。没有 Mac 也可以在 GitHub **Actions → Build iOS Unsigned IPA** 下载未签名 IPA，再用 Sideloadly 等工具自签名安装；详见 [`ios/README.md`](./ios/README.md)。

### 方式三：Android 用户（安装独立 APK）
1. 前往本仓库 [`dist/今日省钱.apk`](./dist/今日省钱.apk) 下载安装包（约 398 KB，**零联网权限**）；
2. 在手机上点击安装（若系统提示未知来源，允许本次安装即可）；
3. 打开即用，数据保存在系统私有存储中，平时清理浏览器缓存也不会丢失。

### 日常怎么记一笔？
- 在输入框直接写一句话，例如：`蜜雪冰城奶茶 8块`、`瑞幸热咖啡9.9`、`夜宵外卖 25元`；
- 备注栏可选填（例如：`忍住没点，当喝过了`）；
- 点击 **`✅ 省下了`** 即可记入当天明细并刷新本月总计；
- 换手机或重装前，点右上角 **「备份」→「📋 复制备份」** 保存 JSON 文本，在新设备粘贴点 **「📥 导入覆盖」** 即可还原。

---

## 🛠️ 源码与构建说明

- `docs/`：静态 PWA 前端页面（[index.html](./docs/index.html)、[manifest.webmanifest](./docs/manifest.webmanifest)、[sw.js](./docs/sw.js)），可直接托管于 GitHub Pages / Cloudflare Pages 等任意 HTTPS 静态服务。
- `android/`：Android 原生 WebView 离线壳工程（纯 JDK 17 + Android SDK build-tools 34 编译，无重型第三方依赖，使用 `SaveBridge` 持久化读写 `savings_v1.json`）。
- `ios/`：iOS 原生 WKWebView 离线壳工程（Swift + UIKit，Xcode 工程文件已生成，`window.SaveBridge` 注入同步读取/异步写入桥接，数据写入 `Application Support/SaveToday/savings_v1.json`；详细说明见 [`ios/README.md`](./ios/README.md)）。
- `dist/今日省钱.apk`：已签名的最新安卓安装包（`v1.0.1`）。

---

Made with ❤️ by **星宝 & 汐宝** (for 云宝 & friends)
