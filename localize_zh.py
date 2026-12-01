# -*- coding: utf-8 -*-
"""Goggles Bridge 界面汉化脚本（可独立运行）
用法：  python localize_zh.py [程序目录]
不带参数时自动查找已安装的 Goggles Bridge。
"""
import io, os, re, sys, json, shutil, glob

HERE = os.path.dirname(os.path.abspath(__file__))

def find_ui(root=None):
    cands = []
    if root:
        cands.append(root)
    # 注册表安装位置
    try:
        import winreg
        for hive, key in ((winreg.HKEY_CURRENT_USER, r"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall"),
                          (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall"),
                          (winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall")):
            try:
                k = winreg.OpenKey(hive, key)
                for i in range(winreg.QueryInfoKey(k)[0]):
                    try:
                        sk = winreg.EnumKey(k, i)
                        with winreg.OpenKey(k, sk) as s:
                            name = winreg.QueryValueEx(s, "DisplayName")[0]
                            if "Goggles Bridge" in name:
                                loc = winreg.QueryValueEx(s, "InstallLocation")[0]
                                if loc: cands.append(loc)
                    except OSError:
                        pass
            except OSError:
                pass
    except Exception:
        pass
    cands += [r"E:\Goggles Bridge", os.path.expandvars(r"%LOCALAPPDATA%\Goggles Bridge"),
              r"C:\Program Files\Goggles Bridge"]
    for c in cands:
        ui = os.path.join(c, "_internal", "goggles_bridge", "app", "ui")
        if os.path.isfile(os.path.join(ui, "app.js")):
            return ui
    return None

def load_map():
    p = os.path.join(HERE, "map.json")
    if os.path.isfile(p):
        return json.load(io.open(p, encoding="utf-8"))
    return {}

def patch_file(path, mapping):
    src = io.open(path, encoding="utf-8").read()
    n = 0
    for en, zh in mapping.items():
        for q in ('"', "'", "`"):
            lit = q + en + q
            if lit in src:
                n += src.count(lit)
                src = src.replace(lit, q + zh + q)
        if path.endswith(".html"):
            for pat in (">" + en + "<", 'aria-label="' + en + '"', 'title="' + en + '"', 'placeholder="' + en + '"'):
                if pat in src:
                    n += src.count(pat)
                    src = src.replace(pat, pat.replace(en, zh))
    io.open(path, "w", encoding="utf-8", newline="").write(src)
    return n

def main():
    root = sys.argv[1] if len(sys.argv) > 1 else None
    ui = find_ui(root)
    if not ui:
        print("没找到 Goggles Bridge 安装目录，请把程序目录作为参数传入。")
        return 1
    print("界面目录:", ui)
    bak = os.path.join(ui, "_原始备份")
    m = load_map()
    if not m:
        print("缺少 map.json，无法汉化。")
        return 1
    total = 0
    for f in ("index.html", "app.js", "demo.js"):
        p = os.path.join(ui, f)
        if not os.path.isfile(p):
            continue
        b = os.path.join(bak, f)
        if not os.path.exists(b):
            os.makedirs(bak, exist_ok=True)
            shutil.copy2(p, b)
        c = patch_file(p, m)
        total += c
        print("  %-12s 替换 %d 处" % (f, c))
    h = os.path.join(ui, "index.html")
    s = io.open(h, encoding="utf-8").read()
    if '<html lang="en">' in s:
        io.open(h, "w", encoding="utf-8", newline="").write(s.replace('<html lang="en">', '<html lang="zh-CN">'))
        print("  index.html   语言标记改为 zh-CN")
    print("合计替换 %d 处。请重启 Goggles Bridge 生效。" % total)
    return 0

if __name__ == "__main__":
    sys.exit(main())
