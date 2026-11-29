# 素材收割球

**微信视频号 / 抖音视频下载工具**（Windows 桌面端，常驻悬浮球）

一个 Windows 桌面小工具：屏幕上常驻一个悬浮球，点一下就把当前正在看的**微信视频号 / 抖音**视频链接抓下来，解析出标题、作者、封面，确认后下载到本机素材库。

关键词：微信视频号下载 · 视频号视频下载器 · 抖音视频下载 · 视频号素材保存 · wechat channels video downloader

> **请先阅读 [免责声明 DISCLAIMER.md](DISCLAIMER.md)** 再使用。本工具仅供个人学习研究，涉及第三方平台内容，请务必了解其中的合规边界。

---

## 它能做什么 / 不能做什么

**能做的：**
- 悬浮球常驻，单击抓取当前窗口的视频链接（微信视频号 / 抖音）
- 复制视频链接后自动解析（可开关）
- 弹出小面板预览标题、作者、封面，确认后下载到本机素材库
- 本地素材库浏览、链接历史管理

**不能做的（已刻意阉割）：**
- 不含任何**去字幕 / 云处理 / 账号登录态**逻辑
- 不连接任何第三方 SaaS、不上传你的数据到本项目服务器
- 不含任何打包好的登录凭证、Cookie 或账号信息

---

## 两种用法，选一个

| | 源码版（本仓库） | 便携版（Release 里的 zip） |
|---|---|---|
| 适合 | 想看代码、自己改 | 不想装环境，解压就能用 |
| 需要 | 自己装 Python + Node + comtypes | 什么都不用装，`runtime/` 里全带了 |
| 体积 | 几 MB | 约 120 MB |
| 功能 | 完全一样 | 完全一样 |

**只想用、不想折腾环境**：去 Releases 下载 `素材收割球-便携版.zip`，解压后双击 `start.bat` 即可。下面"安装与运行"那套是源码版用的，便携版跳过。

---

## 运行环境（源码版）

| 依赖 | 版本 | 说明 |
|---|---|---|
| 操作系统 | Windows 10 / 11 | 用到 UIA、Win32 API、WPF，仅支持 Windows |
| Python | 3.8+ | 需加入 PATH，或在 `config.json` 指定路径 |
| Node.js | 18+ | 内置 `fetch` / `WebSocket`，解析下载用 |
| 浏览器 | Edge 或 Chrome | 抖音解析用，自动探测常见安装位置 |
| comtypes | ≥1.1.14 | `pip install comtypes` |

---

## 安装与运行（源码版）

1. **克隆 / 下载本仓库**到本地任意目录（路径不要有中文空格以外的特殊字符更稳妥）。

2. **安装依赖**
   ```bat
   pip install -r requirements.txt
   ```
   确认 `python --version`、`node --version` 都能跑通。

3. **（可选）配置** —— 复制 `config.example.json` 为 `config.json`，按需修改。
   不配置也能直接跑，所有路径默认落在程序所在目录。

4. **启动**
   ```bat
   start.bat
   ```
   首次运行会自动拉起本地后端（只监听 `127.0.0.1`）和悬浮球。
   也可分别手动启动：
   ```bat
   python server.py              :: 终端一：后端
   powershell -ExecutionPolicy Bypass -File ball.ps1   :: 终端二：悬浮球
   ```

---

## 使用方式

- **单击球**：抓取当前微信 / 抖音窗口的视频链接并解析
- **拖动球**：移动位置
- **右键球**：菜单（抓取、只看微信/抖音、读剪贴板、展开面板、打开素材文件夹等）
- **热键**：
  | 热键 | 功能 |
  |---|---|
  | `Ctrl+Shift+G` | 抓取当前视频（自动判断平台）|
  | `Ctrl+Shift+Y` | 只抓抖音 |
  | `Ctrl+Shift+D` | 读剪贴板里的链接 |
  | `Ctrl+Shift+M` | 展开 / 收起面板 |
  | `Ctrl+Shift+P` | 打开素材文件夹 |

**不需要任何账号登录**：预览标题、作者、封面直接从分享页读取；下载视频号视频时，工具从本机微信缓存 `msg/video` 里复制你刚看过的那条 mp4，不联网、不上传。可在 `config.json` 的 `wx_root` 指定微信数据目录（留空自动探测）。

首次安装后如果解析失败：先在浏览器打开 `https://yuanbao.tencent.com` 登录一次，再点悬浮球重试；或删除 `data/harvest/yb-cookie.json` 让它重新取 Cookie。

---

## 目录结构

```
.
├── start.bat              # 一键启动（源码版）
├── launcher.py            # 安装版启动器（装好后双击桌面图标跑的就是它）
├── ball.ps1               # 悬浮球 UI（WPF）
├── server.py              # 本地后端（仅 127.0.0.1）
├── harvest.py             # 抓链接 / 解析 / 下载调度
├── config.example.json    # 配置模板
├── requirements.txt       # Python 依赖
├── engine/
│   ├── sph_dl.mjs         # 视频解析 + 下载（Node.js）
│   ├── wechat_grab.py     # 微信视频号 UIA 抓链接
│   └── douyin_grab.py     # 抖音 UIA 抓链接
├── installer/             # Inno Setup 安装包脚本（可选，想自己打包才用）
├── 安装版说明.txt          # 随安装包分发的注意事项（SmartScreen/客户端要求等）
├── mars.ico / mars_hud.png# 界面资源
├── data/                  # 运行时数据（.gitignore 已排除）
├── library/               # 下载素材（.gitignore 已排除）
└── DISCLAIMER.md / LICENSE / CHANGELOG.md
```

## 常见问题

**Q: 提示找不到 Python / Node？**
安装后确保加入 PATH，或在 `config.json` 里写绝对路径。

**Q: 抓不到链接？**
先确认视频号/抖音窗口在前台、正在播放一条具体视频；手动复制一次分享链接再试通常更稳。

**Q: 解析失败 / 登录过期？**
在本机浏览器重新登录对应平台，删除 `data/harvest/yb-cookie.json` 后重试。

**Q: 会被提交上去我的账号信息吗？**
不会。`.gitignore` 排除了所有 `data/`、`*cookie*`、`*token*`、`library/` 等。提交前仍建议 `git status` 自查一遍。

---

## 交流群

- **QQ 群**：1131567079（QQ 里搜群号加入）
- **微信群**：暂未开放，有需要可进 QQ 群说一声

群规只有一条：只聊工具使用和技术交流。别在群里分享批量采集、去水印搬运、商用接单——这些跟 [免责声明](DISCLAIMER.md) 冲突，也容易给所有人惹麻烦。平台改版导致抓不到链接，欢迎来群里通报。

---

## 许可证

见 [LICENSE](LICENSE)。**使用本工具即表示你已阅读并同意 [免责声明](DISCLAIMER.md)。**
