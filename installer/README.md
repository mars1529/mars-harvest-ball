# installer/ —— 完整安装包构建说明

这个目录放的是「素材收割球完整安装包」的构建材料，**只想用工具的人不用管这里**。

## 文件

- `mars-setup.iss` —— Inno Setup 6 脚本。路径全部相对本目录：
  - 输入：`payload\`（构建时把仓库根目录的全部文件 + `runtime\` 复制进去）
  - 输出：`dist\素材收割球_完整安装包_<版本>.exe`

## 打包步骤

1. 新建 `payload\` 目录，把仓库根目录的源码（`start.bat`、`launcher.py`、
   `ball.ps1`、`server.py`、`harvest.py`、`engine\`、`config.example.json`、
   `requirements.txt`、`mars.ico`、`mars_hud.png`、文档等）复制进去；
   **不要**带 `data\`、`library\`、任何 `*cookie*` 文件。
2. 准备 `payload\runtime\`：
   - `runtime\python\`：嵌入式 Python 3.13 + comtypes
   - `runtime\node\`：Node.js 22
3. 用 Inno Setup 编译：`ISCC.exe installer\mars-setup.iss`
4. 成品在 `installer\dist\`，直接发给别人。

## 安装包行为

- 默认装到 `D:\Programs\素材收割球`（D 盘不存在则回退系统盘）。
- 独立互斥体 `Global\CaishouqiuBallInstalled` / `Global\CaishouqiuServerInstalled`，
  默认端口 8767，避免与本机其他本地服务冲突。
- 桌面 + 开始菜单快捷方式，可选开机自启；卸载保留素材库。
- 未做代码签名：首次运行弹 SmartScreen，需「更多信息 → 仍要运行」。
