# -*- coding: utf-8 -*-
"""素材收割球 · 安装版启动器
只做三件事：拉起本地后端、等它就绪、拉起悬浮球。所有路径基于自身目录，
不依赖 PATH，不联网下载任何东西。
"""
import json
import os
import subprocess
import sys
import time
import urllib.request

BASE = os.path.dirname(os.path.abspath(__file__))
RUNTIME = os.path.join(BASE, "runtime", "python")
PYW = os.path.join(RUNTIME, "pythonw.exe")
PY = os.path.join(RUNTIME, "python.exe")
SERVER = os.path.join(BASE, "server.py")
BALL = os.path.join(BASE, "ball.ps1")
LOGDIR = os.path.join(BASE, "data")
LOGFILE = os.path.join(LOGDIR, "launcher.log")
NO_WINDOW = 0x08000000


def log(msg):
    try:
        os.makedirs(LOGDIR, exist_ok=True)
        with open(LOGFILE, "a", encoding="utf-8") as f:
            f.write("[%s] %s\n" % (time.strftime("%H:%M:%S"), msg))
    except Exception:
        pass


def get_port():
    try:
        with open(os.path.join(BASE, "config.json"), encoding="utf-8-sig") as f:
            return int(json.load(f).get("port") or 8767)
    except Exception:
        return 8767


def ping(port, timeout=0.4):
    try:
        with urllib.request.urlopen(
            "http://127.0.0.1:%d/api/ping" % port, timeout=timeout
        ) as r:
            return r.status == 200
    except Exception:
        return False


def main():
    log("launch begin")
    # 抓取引擎以 data\harvest 为工作目录，全新安装必须先建好
    try:
        os.makedirs(os.path.join(LOGDIR, "harvest"), exist_ok=True)
    except Exception:
        pass
    exe = PYW if os.path.exists(PYW) else (PY if os.path.exists(PY) else sys.executable)
    if not os.path.exists(SERVER) or not os.path.exists(BALL):
        log("ERROR: server.py / ball.ps1 missing")
        return 1

    # 后端：分离进程 + 不弹控制台；日志由 server 自身写入 data/
    if not ping(get_port()):
        subprocess.Popen(
            [exe, SERVER],
            cwd=BASE,
            creationflags=NO_WINDOW,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        log("server spawned")

    # 最多等 12 秒；端口被占用时 server 会顺延，读 data/port.txt 兜底
    ready = False
    for _ in range(60):
        if ping(get_port()):
            ready = True
            break
        try:
            with open(os.path.join(LOGDIR, "port.txt"), encoding="utf-8") as f:
                p = int(f.read().strip())
            if ping(p):
                ready = True
                break
        except Exception:
            pass
        time.sleep(0.2)
    log("backend ready=%s" % ready)

    # 悬浮球：安装版使用独立互斥体，避免与本机其他版本冲突
    subprocess.Popen(
        [
            "powershell.exe",
            "-NoProfile",
            "-ExecutionPolicy",
            "Bypass",
            "-WindowStyle",
            "Hidden",
            "-File",
            BALL,
        ],
        cwd=BASE,
        creationflags=NO_WINDOW,
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    log("ball spawned")
    return 0


if __name__ == "__main__":
    sys.exit(main())
