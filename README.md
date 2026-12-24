# KBLAutoSwitch

简体中文 · [English](README.en.md)

KBLAutoSwitch 是 Windows 上的中英文输入法切换工具。你可以为不同窗口指定输入模式，切换窗口时自动应用，也可以随时用热键手动切换。

[下载与更新](https://github.com/HaleShaw/KBLAutoSwitch/releases) · [使用文档](docs/wiki/Home.md) · [更新日志](CHANGELOG.md) · [故障排查](docs/wiki/故障排查.md) · [问题反馈](https://github.com/HaleShaw/KBLAutoSwitch/issues)

当前版本 **2.5.2**；历史版本与完整变更记录见 [CHANGELOG.md](CHANGELOG.md)。

## 主要功能

- **按窗口切换**：支持中文输入法的中文模式（中）、同一输入法的英文模式（英），以及独立的美式英语键盘布局（ENG）。
- **自定义热键**：可为左、右 Shift 分别设置动作，也可给指定应用设置热键或热字串，并按窗口屏蔽自动切换或热键。
- **显示输入状态**：通过托盘图标、鼠标指针和浮窗显示中英文及大小写状态，支持自定义样式，附带[「简洁版」指针主题](docs/wiki/高级设置与RunAny.md#简洁版指针预览)和[托盘图标](docs/wiki/高级设置与RunAny.md#简洁版托盘图标)。
- **应用兼容**：支持在 CIWORK DESK 的 WebView2 输入框和企业微信工作台的嵌入网页中切换中英文。

## 演示与界面

### 按窗口自动切换

![在不同窗口之间自动切换输入法，托盘跟随显示中、英或 ENG](docs/wiki/assets/auto-switch.gif)

<details>
<summary>热键、热字串与状态提示</summary>

以下示例在编辑器输入注释时切到中文，并在返回代码输入时切回英文。

![在编辑器中输入注释时切换中文，随后恢复英文并显示提示](docs/wiki/assets/hotkey-indicator.gif)

</details>

<details>
<summary>Total Commander：给不同操作指定输入模式</summary>

以下示例展示在 Total Commander 的新建文件夹和重命名操作中切换输入模式。

![在 Total Commander 中使用中文输入文件夹名称](docs/wiki/assets/total-commander.gif)

</details>

<details>
<summary>设置界面总览</summary>

[![基础设置、热键配置、中英窗口、高级窗口与高级配置](docs/wiki/assets/settings-overview.png)](docs/wiki/assets/settings-overview.png)

点击图片查看原图；当前版本的菜单位置可在[设置页速查](docs/wiki/Home.md#设置页速查)中找到。

</details>

动图和界面截图来自原作者 **tong**，用于说明操作。界面和示例按键不代表当前默认设置。

## 安装

建议使用 **Windows 10 或 11**，并在 Windows 语言设置中添加所用的简体中文输入法。需要独立的 ENG 模式时，再添加美式英语键盘布局。

- **发布版**：从 [GitHub Releases](https://github.com/HaleShaw/KBLAutoSwitch/releases) 下载对应的发布资产；如果是压缩包，先解压再运行 EXE。无需另装 AutoHotkey。
- **源码版**：安装 [AutoHotkey v1.1 Unicode](https://www.autohotkey.com/download/1.1/)（1.1.33 或更高的 v1.1 版本；不支持 v2 或 ANSI），运行 [`KBLAutoSwitch.ahk`](KBLAutoSwitch.ahk)。源码目录中的 `KBLAutoSwitch.exe` 不是当前版本的发布资产。

将 `Curs` 和 `Icos` 放在程序同目录，以使用随附的指针和托盘样式。该目录需要可写，程序会在其中保存 `KBLAutoSwitch.ini`。

## 快速开始

1. 运行程序，在任务栏通知区域右键点击 KBLAutoSwitch 图标，打开 **设置**。
2. **按窗口自动切换**：在 **基础设置1** 中开启 **自动切换** 并选择 **默认输入法**。再到 **中英窗口**，用目标列表的 `+` 添加应用，点 **确定** 保存。
3. **单按 Shift 切换**：在 **热键配置 → 【特殊】热键** 中，将左 Shift 或右 Shift 设为 **切换中英文(中文)**，点 **确定** 保存。如果只想手动切换，可关闭 **自动切换**。

**Shift 切换只启用一处。** 如果由 KBLAutoSwitch 负责切换，请关闭搜狗五笔等输入法自带的单按 Shift 切换。具体操作见[安装与搜狗五笔](docs/wiki/安装与搜狗五笔.md)。

![原版 Shift 设置示意：关闭搜狗输入法的中英切换键，在 KBLAutoSwitch 中设置左右 Shift](docs/wiki/assets/shift-hotkey-setup.png)

图中左、右 Shift 分别直切中文和英文；如果希望同一侧 Shift 来回切换，请选 **切换中英文(中文)**。

## 命令行

| 参数 | 用途 |
| --- | --- |
| `--start` | 确保程序运行，不重启已就绪的实例 |
| `-r` / `--restart` | 等旧实例退出，再启动并等待新实例就绪 |
| `-q` / `--quit` | 正常退出 |
| `-s` / `--status` | 查询是否有已就绪的实例 |

要在 zTasker 等工具中配置唤醒重启，请把 `-r` 作为参数传给程序，无须先结束进程。完整参数、退出码及示例见[命令行与唤醒](docs/wiki/命令行与唤醒.md)。

## 文档

| 文档 | 内容 |
| --- | --- |
| [使用指南](docs/wiki/Home.md) | 安装、窗口规则、状态显示与任务自动化的总览 |
| [安装与搜狗五笔](docs/wiki/安装与搜狗五笔.md) | 发布版与源码运行、单按 Shift 的设置、配置迁移 |
| [窗口规则与屏蔽](docs/wiki/窗口规则与屏蔽.md) | 规则优先级、窗口匹配、屏蔽列表与焦点控件 |
| [高级设置与 RunAny](docs/wiki/高级设置与RunAny.md) | 窗口组、热字串、候选文字、指针与托盘主题 |
| [命令行与唤醒](docs/wiki/命令行与唤醒.md) | 命令行参数、退出码与 zTasker 唤醒任务 |
| [更新与回退](docs/wiki/更新与回退.md) | 检查更新、安装、备份与恢复 |
| [故障排查](docs/wiki/故障排查.md) | Shift 无效、状态显示不一致、配置与重启问题 |
| [更新日志](docs/wiki/更新日志.md) | 各版本概览，完整记录见 [CHANGELOG.md](CHANGELOG.md) |

## 来源与致谢

KBLAutoSwitch 由 **tong** 创建，本仓库由 **HaleShaw** 维护。感谢原作者的实现、使用说明和演示素材。

[原项目（GitHub）](https://github.com/flyinclouds/KBLAutoSwitch) · [原项目（Gitee）](https://gitee.com/flyinclouds/KBLAutoSwitch) · [原作者帮助文档](https://docs.qq.com/doc/DWHFxVXBNbWNxcWpa)
