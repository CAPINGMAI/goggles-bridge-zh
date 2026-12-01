# Goggles Bridge 简体中文补丁 / Simplified Chinese patch

给开源项目 [Goggles Bridge](https://github.com/Ammaar-Alam/goggles-bridge) 用的界面汉化补丁。
只替换界面文字，不改程序逻辑，不动固件，不联网。

A UI localization patch for [Goggles Bridge](https://github.com/Ammaar-Alam/goggles-bridge).
It only replaces interface text. No logic changes, no firmware changes, no network access.

---

## 原作者与致谢 / Credits

**本补丁只是翻译，程序本体全部功劳属于原作者。**

| 项目 | 信息 |
| --- | --- |
| 程序名 | **Goggles Bridge**（仓库名 `g2-bridge`） |
| 作者 | **Ammaar Alam**（美国普林斯顿大学，计算机科学专业） |
| 程序源码 | https://github.com/Ammaar-Alam/g2-bridge |
| 下载发布 | https://github.com/Ammaar-Alam/goggles-bridge/releases |
| 首次发布 | 2026 年 11 月 12 日 |
| 许可证 | **GPL-3.0-only** |
| 技术路线 | 逆向分析 DJI 官方 App 协议，让电脑顶替手机向眼镜的「Virtual Flight」模式推流 |
| 实测延迟 | 1080p100 下，显示器到镜片约 **12 ms**（Windows）/ 10 ms（macOS） |

作者同时在仓库里公开了完整的**反向工程资料与工具**（协议文档、USB 会话分析、质量与延迟测量方法），
见 `docs/PROTOCOL.md`、`docs/LATENCY.md`、`docs/research/`。

如果你觉得这个程序好用，**请去原仓库点 Star**，有问题也请向原作者反馈，而不是找本补丁。

> 本汉化补丁与原作者、DJI 均无隶属关系，属第三方社区作品。
> 因为原程序是 GPL-3.0，本补丁修改其界面文件后同样以 GPL-3.0 开源。

---

![界面预览](界面预览.png)

---

## 适用版本 / Tested with

- Goggles Bridge **0.3.2**（界面结构未变的其它版本一般也能用）
- Windows 10 / 11
- DJI Goggles 2（`E3T ZV900`）、DJI Goggles Integra（`E3T ZV901`）

## 怎么用 / How to use

1. 先装好 Goggles Bridge（[Releases](https://github.com/Ammaar-Alam/goggles-bridge/releases)）
2. 双击 **一键汉化.cmd**
3. 关闭并重新打开 Goggles Bridge

想还原英文：双击 **还原英文.cmd**。

1. Install Goggles Bridge first.
2. Double-click **一键汉化.cmd** (install Chinese).
3. Close and reopen Goggles Bridge.

To revert: double-click **还原英文.cmd**.

## 文件说明 / Files

| 文件 | 作用 |
| --- | --- |
| `一键汉化.cmd` | 双击运行，装中文 |
| `还原英文.cmd` | 双击运行，还原英文 |
| `install-zh.ps1` | 实际执行汉化的 PowerShell 脚本 |
| `restore-en.ps1` | 还原脚本 |
| `map.json` | 翻译对照表（117 条），想改词直接编辑这里 |
| `localize_zh.py` | 同等功能的 Python 版，方便 Linux / macOS 或自动化使用 |
| `LICENSE` | 本补丁的许可证 |

## 安全说明 / Safety

- 只改三个文件：`index.html`、`app.js`、`demo.js`，都在
  `<安装目录>\_internal\goggles_bridge\app\ui\` 下
- 首次运行时把原文件备份到同目录的 `_原始备份\`
- 脚本不联网、不需要管理员权限、不写注册表

- Touches only `index.html`, `app.js`, `demo.js`.
- Backs up originals to `_原始备份\` on first run.
- No network, no admin rights, no registry writes.

## 已知限制 / Limitations

- **程序更新后补丁会被覆盖**，重新运行一次「一键汉化.cmd」即可
- 只汉化了界面文字；日志、控制台输出、错误码仍是英文
- `High`、`Baseline`、`p1`、`Virtual Flight` 这类技术名词保留原文，翻译反而不易识别

- **An app update overwrites the patch.** Just run it again.
- Logs and console output stay English.
- Technical names (`High`, `Baseline`, `p1`, `Virtual Flight`) are kept as-is.

## 怎么改词 / Editing translations

打开 `map.json`，格式是 `"英文原文": "中文"`，改完保存，运行
`localize_zh.py`（或重新跑 `一键汉化.cmd`）即可。

注意：**先把「还原英文.cmd」跑一次再改**，否则英文原文已经不在文件里了。

Edit `map.json`, then restore English first and re-apply the patch.

## 许可证 / License

原程序 Goggles Bridge 采用 **GPL-3.0-only**，本补丁修改的是它的界面文件，
因此同样以 **GPL-3.0-only** 发布。详见 `LICENSE`。

The original program is GPL-3.0-only. This patch modifies its UI files and is
therefore also released under **GPL-3.0-only**. See `LICENSE`.

本项目与 DJI、Goggles Bridge 作者均无隶属关系，属第三方社区汉化。
Not affiliated with DJI or the Goggles Bridge author.