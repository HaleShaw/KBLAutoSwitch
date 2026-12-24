# KBLAutoSwitch

[简体中文](README.md) · English

KBLAutoSwitch is a Windows utility for switching between Chinese and English input. Set a preferred input mode for each window and let it switch as you change windows, or switch manually with a hotkey.

[Downloads and updates](https://github.com/HaleShaw/KBLAutoSwitch/releases) · [User guide (Chinese)](docs/wiki/Home.md) · [Changelog](CHANGELOG.md) · [Troubleshooting (Chinese)](docs/wiki/故障排查.md) · [Issues](https://github.com/HaleShaw/KBLAutoSwitch/issues)

Current version: **2.5.2**. See [CHANGELOG.md](CHANGELOG.md) for earlier releases and the full change list.

## Features

- **Per-window input modes:** Choose Chinese mode in a Simplified Chinese IME (**中**), English mode in the same IME (**英**), or a separate US English keyboard layout (**ENG**).
- **Custom hotkeys:** Configure left and right Shift separately, bind hotkeys or hotstrings to specific apps, and exclude windows from automatic switching or hotkeys.
- **Input status indicators:** Show the current mode and Caps Lock state in the system tray, on the mouse pointer, or in an on-screen indicator. Customize the styles or use the bundled [minimalist pointer theme](docs/wiki/高级设置与RunAny.md#简洁版指针预览) and [tray icons](docs/wiki/高级设置与RunAny.md#简洁版托盘图标) (previews in Chinese).
- **App compatibility:** Supports Chinese/English switching in CIWORK DESK's WebView2 input fields and WeCom Workbench's embedded pages.

## Demos and interface

### Automatic switching between windows

![Input mode changing between windows, with the tray icon following Chinese, IME English, or ENG](docs/wiki/assets/auto-switch.gif)

<details>
<summary>Hotkeys, hotstrings, and input indicators</summary>

This example switches to Chinese for a comment in an editor, then back to English for code.

![Typing a comment in Chinese, then switching back to English with an on-screen indicator](docs/wiki/assets/hotkey-indicator.gif)

</details>

<details>
<summary>Total Commander: different input modes for different actions</summary>

This example shows input mode changes when creating and renaming a folder in Total Commander.

![Entering a folder name in Chinese in Total Commander](docs/wiki/assets/total-commander.gif)

</details>

<details>
<summary>Settings overview</summary>

[![The tabs for general settings, hotkeys, window rules, window groups, and advanced options](docs/wiki/assets/settings-overview.png)](docs/wiki/assets/settings-overview.png)

Select the image to open it at full size. See the [settings reference (Chinese)](docs/wiki/Home.md#设置页速查) for the current menu labels.

</details>

The demos and screenshots are by the original author, **tong**. The interface and shortcuts shown may differ from the current default settings.

## Installation

**Windows 10 or 11** is recommended. Add your Simplified Chinese IME in Windows language settings. Add a US English keyboard layout if you want to use the separate ENG mode.

- **Release build:** Download the appropriate asset from [GitHub Releases](https://github.com/HaleShaw/KBLAutoSwitch/releases), extract it if archived, and run the EXE. A compiled build does not require a separate AutoHotkey installation.
- **From source:** Install [AutoHotkey v1.1 Unicode](https://www.autohotkey.com/download/1.1/) (v1.1.33 or later in the v1.1 series, not v2 or ANSI), then run [`KBLAutoSwitch.ahk`](KBLAutoSwitch.ahk). The `KBLAutoSwitch.exe` in the source tree is not the current release build.

Keep `Curs` and `Icos` next to the program to use the bundled pointer and tray styles. The program saves `KBLAutoSwitch.ini` there, so use a writable folder.

## Quick start

1. Run the program, right-click its icon in the Windows notification area, and open **Settings** (**设置**). The menu labels below are shown as they appear in the app.
2. **Switch automatically by window:** In **基础设置1**, turn on **自动切换** (automatic switching) and select **默认输入法** (default input mode). In **中英窗口** (window rules), use `+` in the relevant list to add an app, then select **确定** to save.
3. **Switch with a Shift tap:** Go to **热键配置 → 【特殊】热键** (Hotkeys → Modifier keys) and set left or right Shift to **切换中英文(中文)** (toggle Chinese and English within the IME), then select **确定**. If you only want to switch manually, turn off **自动切换**.

**Enable Shift switching in only one place.** If KBLAutoSwitch handles it, turn off the IME's own Shift tap action, for example in Sogou Wubi. See [Installation and Sogou Wubi (Chinese)](docs/wiki/安装与搜狗五笔.md).

![Original Shift setup: disable the Sogou IME toggle and assign left and right Shift in KBLAutoSwitch](docs/wiki/assets/shift-hotkey-setup.png)

The screenshot assigns Chinese and English to separate Shift keys. To toggle both ways with one key, choose **切换中英文(中文)** instead.

## Command line

| Option | Action |
| --- | --- |
| `--start` | Ensure the program is running without restarting a ready instance |
| `-r` / `--restart` | Wait for the old instance to exit, then start a new instance and wait until it is ready |
| `-q` / `--quit` | Exit normally |
| `-s` / `--status` | Check whether an instance is ready |

For a wake task in zTasker or a similar tool, pass `-r` to the executable instead of killing the existing process first. See [Command-line options and wake tasks (Chinese)](docs/wiki/命令行与唤醒.md) for all options, exit codes, and examples.

## Documentation

| Document | Contents |
| --- | --- |
| [User guide (Chinese)](docs/wiki/Home.md) | Overview of installation, window rules, status display and task automation |
| [Installation and Sogou Wubi (Chinese)](docs/wiki/安装与搜狗五笔.md) | Release and source builds, the Shift setup and config migration |
| [Window rules and exclusions (Chinese)](docs/wiki/窗口规则与屏蔽.md) | Rule priority, window matching, exclusion lists and focus controls |
| [Advanced settings and RunAny (Chinese)](docs/wiki/高级设置与RunAny.md) | Window groups, hotstrings, candidate text, pointer and tray themes |
| [Command-line options and wake tasks (Chinese)](docs/wiki/命令行与唤醒.md) | Options, exit codes and zTasker wake tasks |
| [Updates and rollback (Chinese)](docs/wiki/更新与回退.md) | Update checks, installation, backup and restore |
| [Troubleshooting (Chinese)](docs/wiki/故障排查.md) | Shift not working, mismatched indicators, config and restart issues |
| [Release notes (Chinese)](docs/wiki/更新日志.md) | Version overview; the full list lives in [CHANGELOG.md](CHANGELOG.md) |

## Credits

KBLAutoSwitch was created by **tong**. This repository is maintained by **HaleShaw**. Thanks to the original author for the application, documentation, and demos.

[Upstream on GitHub](https://github.com/flyinclouds/KBLAutoSwitch) · [Upstream on Gitee](https://gitee.com/flyinclouds/KBLAutoSwitch) · [Original user guide (Chinese)](https://docs.qq.com/doc/DWHFxVXBNbWNxcWpa)
