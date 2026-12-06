# 修改日志 CHANGELOG

格式参考 Keep a Changelog，条目按日期倒序。

## 2026-12-06 · v1.0.2 编码修复

- **英文版 Windows 上一启动就崩（云端干净机实测发现）**
  GitHub Actions 的 `windows-latest`（英文系统，stdout 编码 cp1252）上，
  `server.py` 启动时打印中文「素材收割球后端 ...」直接抛
  `UnicodeEncodeError: 'charmap' codec can't encode characters`，后端进程当场死亡，
  表现为「装上后点球毫无反应」。中文 Windows 控制台是 GBK，所以本机一直测不出来——
  又是一个典型的「我自己能用、别人用不了」。
  修复：`server.py` 与 `harvest.py` 在启动时把 stdout/stderr 强制重配置为
  UTF-8 + `errors="replace"`，任何区域设置下都能正常启动。
- 安装包已用修复后的源码重新编译（同版本号，内含 12-06 修复）。

## 2026-11-29 · v1.0.1 修复版

这次改动全部来自「别人全新安装后根本用不了」的排查，核心结论：
**老版本在开发者机器上碰巧能跑，在全新机器上必挂**。

### 修复

- **全新安装抓取必崩（致命）**
  `harvest.py` 定义了工作目录 `data/harvest`，但从来没有任何代码创建它。
  后端以它为 cwd 启动抓取子进程，全新安装必然报
  `[WinError 267] 目录名称无效` → 接口 400 → 界面报错。
  现在 `harvest.py` 启动时自动 `os.makedirs(..., exist_ok=True)`，
  安装版 `launcher.py` 也会预建该目录。一行代码的 bug，坑了所有人。

- **报错被吞掉，用户看不到原因**
  PowerShell 5.1 的 `Invoke-RestMethod` 遇到 400 时响应流已被消费，
  catch 里读出来是空串，所以界面上只剩一句干巴巴的
  「远程服务器返回错误: (400) 错误的请求」。
  现在 `server.py` 把三处预期失败（没抓到链接 / 剪贴板没链接 / 链接为空）
  从 400 改为 200 + `ok:false` + 中文原因；`ball.ps1` 的面板和弹窗
  会把这个真实原因显示出来。

### 新增

- **免登录预览（视频号）**
  `engine/sph_dl.mjs` 新增 `wechatPageNoLogin()`：用浏览器 CDP 直接打开
  微信分享页 `https://weixin.qq.com/sph/<id>` 读 DOM，拿到作者、描述、封面，
  **不需要元宝 / 任何账号登录态**。`--info` 预览模式优先走这条链路，
  失败才回退原登录态链路。

- **免登录下载（视频号）**
  `harvest.py` 新增 `wx_roots()` / `clip_info()` / `local_wx_video()`：
  自动探测本机微信 `msg/video` 缓存目录（支持 `config.json` 的 `wx_root`
  和环境变量 `WX_ROOT` 覆盖），把 **30 分钟内刚看过的那条 mp4** 复制进
  素材库，按 作者 + 视频ID + 时间 命名。不联网、不碰元宝。
  `config.example.json` 相应新增 `wx_root` 配置项。
  代价（如实告知）：必须先在本机微信里播放过那条视频，否则提示
  「微信本地缓存里没找到刚看过的视频」。

- **完整安装包**
  新增 `installer/` 目录：
  - `mars-setup.iss` —— Inno Setup 6 脚本。默认安装到
    `D:\Programs\素材收割球`（不写 C 盘），桌面 + 开始菜单快捷方式，
    可选开机自启，卸载保留素材库。
  - `launcher.py` —— 安装版启动器：预建 `data/harvest`、自动探测端口
    （占用时顺延并读 `data/port.txt` 兜底）、无黑框静默拉起后端和悬浮球，
    所有日志写 `data/launcher.log`。
  - 安装版使用独立互斥体 `Global\CaishouqiuBallInstalled` /
    `Global\CaishouqiuServerInstalled`，避免和本机其他版本互踩；
    端口默认 8767 避开 8765。

### 变更

- **热键从 `Ctrl+Alt+*` 全部改为 `Ctrl+Shift+*`**
  （G 抓取 / Y 只抓抖音 / D 读剪贴板 / M 面板 / P 素材库）。
  原组合与常见全局工具冲突率高，且与新版火星工具撞车。

- **README 重写登录相关说明**：预览不再需要任何账号登录；
  下载视频号视频依赖本机微信缓存；抖音仍走浏览器 CDP。
  补回关键词行（SEO）。

### 已知限制

- 视频号「免登录下载」只覆盖最近 30 分钟内看过的视频（读本地缓存）；
  更早的视频仍需登录态链路。
- 微信分享页 DOM 不暴露视频直链，纯浏览器抓流这条路走不通，别再试了。
- 安装包未做代码签名，首次运行会弹 SmartScreen，需「更多信息 → 仍要运行」；
  杀软可能因 comtypes 调 UIA 误报。

---

## 2026-11-22 · v1.0.0 首发阉割版

- 首个公开版本：悬浮球 + 本地后端 + 抓取解析下载引擎。
- 刻意阉割：不含去字幕 / 云处理 / 打包好的登录凭证；不连第三方 SaaS。
