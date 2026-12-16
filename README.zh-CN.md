<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · [繁體中文](README.zh-TW.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — 在 Keynote 幻灯片上显示实时网页

KeynoteWebpage 是一个小巧的 macOS 菜单栏 App，可以把实时、可点按的网页放到 Keynote
幻灯片上。你只需在幻灯片上用一个标有网址的占位对象标出位置；放映幻灯片时，
KeynoteWebpage 就会在该位置显示真正的网页，离开该幻灯片时网页随即消失。

## 安装

**下载：** 打开 `Release/KeynoteWebpage.dmg`，把 KeynoteWebpage 拖到“应用程序”文件夹。

**或自行构建。** 需要 macOS 13 或更高版本，以及 Xcode 或 Command Line Tools
（`xcode-select --install`）：

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

菜单栏会出现 KeynoteWebpage 的图标（一个带有地球的屏幕）。若要在 Xcode 中编辑代码，
请打开 `Package.swift`。

**允许它控制 Keynote。** KeynoteWebpage 第一次与 Keynote 通信时，macOS 会询问是否允许
KeynoteWebpage 控制 Keynote，请点按 **好**。如果错过了，请在“系统设置”→“隐私与安全性”→
“自动化”→ KeynoteWebpage → Keynote 中打开。

## 把网页放到幻灯片上

可使用以下任一方式：

- **菜单：** 从 KeynoteWebpage 菜单选择“在当前幻灯片插入网页对象…”并输入网址。这会添加一个
  标有 `web: <网址>` 的方框，把它移动并调整到网页要显示的位置和大小。
- **形状或文本框：** 创建一个文本以 `web:` 开头的对象，例如
  `web: https://www.ece.ucr.edu`。`https://` 可以省略。
- **图像：** 用网页截图作为占位对象，这样即使没有运行 KeynoteWebpage，幻灯片看起来也正常。
  在图像的描述中填写 `web: <网址>`（“格式”→“图像”→“描述”）。
- **演讲者注释：** 写一行 `web: <网址>`，网页就会铺满**整张幻灯片**。

一张幻灯片可以放置多个网页。

### 透明背景

在网址后加上 `transparent`，例如 `web: https://example.com transparent`，
或在插入对话框中勾选“透明背景”。网页自身的背景会被清除，让幻灯片透出来。
网站自行绘制的部分（例如面板和工具栏）会保留原有颜色，因此能透出多少取决于网站本身。

从菜单插入的透明方框会被设为不可见（不透明度 0），以免透过网页显示出来。之后若要选择它，
请点按它所在的位置，或在幻灯片上按 ⌘A。若要再次看到它，请在“格式”→“样式”中提高不透明度。

## 演示

照常放映幻灯片，全屏或“播放”→“在窗口中”均可。在标记过的幻灯片上，网页会出现在占位对象的位置。

- **鼠标：** 可以直接在幻灯片上点按链接、滚动和填写表单。Keynote 在全屏放映时会隐藏指针，
  因此 KeynoteWebpage 会在网页上方绘制自己的指针。若要在每张幻灯片上都看到指针，请打开
  Keynote →“设置”→“幻灯片放映”→“使用鼠标或触控板时显示指针”。
- **翻页笔、Page Up、Page Down 和 Esc** 始终控制 Keynote，即使你已经点进网页。
- **方向键和空格键** 在你点进网页后会滚动网页。用翻页笔或 Page Down 前往下一张。
- **网页会保持载入** 直到结束，所以回到某张幻灯片时，网页会保持你离开时的状态。
  菜单中的“重新载入网页”会让它们重新开始。
- **登录状态会被记住**，在网站登录一次后就会保持登录。
- **多台显示器：** KeynoteWebpage 会判断哪块屏幕在放映幻灯片。如果选错了，
  请在菜单的“幻灯片放映屏幕”中选择正确的屏幕。

## 语言

App 会跟随 Mac 的语言：English、繁體中文、简体中文、日本語、한국어、Español、Français 和
Deutsch。若要让它使用与 Mac 不同的语言，请在“系统设置”→“通用”→“语言与地区”→“应用程序”中
为 KeynoteWebpage 选择语言。

本 README 和 App 的文字都会自动翻译。当 `main` 上的 `README.md` 或 `Localization/en.lproj`
发生变化时，GitHub Action（`.github/workflows/translate.yml`）会运行 `scripts/translate.py`，
通过 Claude API 只更新有变化的部分，并提交结果。它需要一个名为 `ANTHROPIC_API_KEY` 的
仓库密钥。你也可以自行运行：

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

若要添加语言，请把它加到 `scripts/translate.py` 的 `LANGS`，再以 `--force` 运行脚本。
`build.sh` 会把 `Localization/` 中的每个文件夹都放进 App。手动修正的 App 翻译字符串会被保留，
直到对应的英文文字改变为止。

## 疑难解答

- 菜单的第一行显示 KeynoteWebpage 检测到的状态：是否正在放映，以及当前幻灯片上有几个网页。
- “测试叠加窗口”会在屏幕中央显示一个示例网页 5 秒，用于确认 KeynoteWebpage 能显示在其他 App 上方。
- “打开日志”会打开 `~/Library/Logs/KeynoteWebpage.log`，其中记录了每个步骤：放映状态、
  找到的占位对象、放映窗口，以及每个网页的放置位置。

## 已知限制

- **编组**中的占位对象无法被检测，请先取消编组。
- **旋转**会被忽略，网页始终是正放的矩形。
- 占位对象上的**构件动画**会被忽略，幻灯片一出现网页就会显示。
- 使用“播放”→“在窗口中”时，网页位置可能因窗口标题栏而偏差几个点。
- 网页会遮住幻灯片上叠在占位对象上方的任何内容。

## 工作原理

`KeynoteBridge.swift` 每秒约三次通过 AppleScript 询问 Keynote 是否正在放映，以及当前显示
哪张幻灯片。幻灯片变化时，它会读取幻灯片尺寸，以及所有标有 `web:` 的形状、文本框、图像和
演讲者注释。`SlideLocator.swift` 会找到放映窗口，用与 Keynote 相同的方式把幻灯片放进窗口，
并把每个占位对象的位置换算成屏幕坐标。`WebPanel.swift` 是一个无边框的 WebKit 窗口，
浮在放映画面上方但不抢占焦点，因此 Keynote 仍会响应你的翻页笔。
