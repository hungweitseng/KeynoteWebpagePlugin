<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · **繁體中文** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — 在 Keynote 幻燈片上顯示即時網頁

KeynoteWebpage 是一個小巧的 macOS 選單列 App，可以把即時、可點按的網頁放到 Keynote
幻燈片上。你只要在幻燈片上用一個標有網址的佔位物件標出位置；播放幻燈片秀時，
KeynoteWebpage 就會在那個位置顯示真正的網頁，離開該幻燈片時網頁便會消失。

## 安裝

**下載：** 打開 `Release/KeynoteWebpage.dmg`，把 KeynoteWebpage 拖到「應用程式」檔案夾。

**或自行建置。** 需要 macOS 13 或以上版本，以及 Xcode 或 Command Line Tools
（`xcode-select --install`）：

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

選單列會出現 KeynoteWebpage 的圖像（一個帶有地球的螢幕）。若要在 Xcode 中編輯程式碼，
請打開 `Package.swift`。

**允許它控制 Keynote。** KeynoteWebpage 第一次與 Keynote 溝通時，macOS 會詢問是否允許
KeynoteWebpage 控制 Keynote，請按 **好**。如果錯過了，請到「系統設定」→「隱私權與安全性」
→「自動化」→ KeynoteWebpage → Keynote 開啟。

## 把網頁放到幻燈片上

可用以下任一方式：

- **選單：** 從 KeynoteWebpage 選單選擇「在目前幻燈片插入網頁物件…」並輸入網址。這會加入一個
  標有 `web: <網址>` 的方框，把它移動並調整到網頁要出現的位置與大小。
- **形狀或文字框：** 建立一個文字以 `web:` 開頭的物件，例如
  `web: https://www.ece.ucr.edu`。`https://` 可以省略。
- **影像：** 用網頁的截圖當作佔位物件，這樣即使沒有執行 KeynoteWebpage，幻燈片看起來也正常。
  在影像的描述中填入 `web: <網址>`（「格式」→「影像」→「描述」）。
- **講者附註：** 寫一行 `web: <網址>`，網頁就會填滿**整張幻燈片**。

一張幻燈片可以放多個網頁。

### 透明背景

在網址後加上 `transparent` 這個字，例如 `web: https://example.com transparent`，
或在插入對話框中勾選「透明背景」。網頁本身的背景會被清除，讓幻燈片透出來。
網站自行繪製的部分（例如面板和工具列）會保留原本的顏色，因此能透出多少取決於網站本身。

從選單插入的透明方框會被設為不可見（不透明度 0），以免透過網頁顯示出來。之後若要選取它，
請點按它所在的位置，或在幻燈片上按 ⌘A。若要再次看見它，請在「格式」→「樣式」中提高不透明度。

## 簡報

照常播放幻燈片秀，全螢幕或「播放」→「在視窗中」皆可。在標記過的幻燈片上，網頁會出現在
佔位物件的位置。

- **滑鼠：** 可以直接在幻燈片上點按連結、捲動和填寫表單。Keynote 在全螢幕播放時會隱藏指標，
  所以 KeynoteWebpage 會在網頁上方繪製自己的指標。若要在每張幻燈片上都看到指標，請開啟
  Keynote →「設定」→「幻燈片秀」→「使用滑鼠或觸控式軌跡板時顯示指標」。
- **簡報器、Page Up、Page Down 和 Esc** 一律控制 Keynote，即使你已經點進網頁也一樣。
- **方向鍵和空白鍵** 在你點進網頁後會捲動網頁。用簡報器或 Page Down 前往下一張。
- **網頁會保持載入** 直到結束，所以回到某張幻燈片時，網頁會維持你離開時的狀態。
  選單中的「重新載入網頁」會讓它們重新開始。
- **登入狀態會被記住**，在網站登入一次後就會保持登入。
- **多台顯示器：** KeynoteWebpage 會判斷哪個螢幕在播放幻燈片秀。如果選錯了，
  請在選單的「幻燈片秀螢幕」中選擇正確的螢幕。

## 語言

App 會跟隨 Mac 的語言：English、繁體中文、简体中文、日本語、한국어、Español、Français 和
Deutsch。若要讓它使用與 Mac 不同的語言，請到「系統設定」→「一般」→「語言與地區」→
「應用程式」為 KeynoteWebpage 選擇語言。

本 README 與 App 的文字都會自動翻譯。當 `main` 上的 `README.md` 或 `Localization/en.lproj`
有變更時，GitHub Action（`.github/workflows/translate.yml`）會執行 `scripts/translate.py`，
透過 Claude API 只更新有變更的部分，並提交結果。它需要一個名為 `ANTHROPIC_API_KEY` 的
儲存庫密鑰。你也可以自行執行：

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

若要新增語言，請把它加到 `scripts/translate.py` 的 `LANGS`，再以 `--force` 執行腳本。
`build.sh` 會把 `Localization/` 中的每個資料夾都放進 App。手動修正的 App 翻譯字串會被保留，
直到對應的英文文字改變為止。

## 疑難排解

- 選單的第一行會顯示 KeynoteWebpage 偵測到的狀態：是否正在播放幻燈片秀，以及目前幻燈片上有幾個網頁。
- 「測試覆蓋視窗」會在螢幕中央顯示一個範例網頁 5 秒，用來確認 KeynoteWebpage 能顯示在其他 App 上方。
- 「打開記錄檔」會打開 `~/Library/Logs/KeynoteWebpage.log`，其中記錄每個步驟：幻燈片秀、
  找到的佔位物件、幻燈片秀視窗，以及每個網頁被放置的位置。

## 已知限制

- **群組**中的佔位物件無法被偵測，請先取消群組。
- **旋轉**會被忽略，網頁一律是正放的長方形。
- 佔位物件上的**組合動畫**會被忽略，幻燈片一出現網頁就會顯示。
- 使用「播放」→「在視窗中」時，網頁位置可能會因視窗標題列而偏差幾個點。
- 網頁會蓋住幻燈片上疊在佔位物件上方的任何內容。

## 運作原理

`KeynoteBridge.swift` 每秒約三次透過 AppleScript 詢問 Keynote 是否正在播放幻燈片秀，以及
目前顯示哪一張幻燈片。幻燈片改變時，它會讀取幻燈片尺寸，以及所有標有 `web:` 的形狀、
文字框、影像和講者附註。`SlideLocator.swift` 會找到幻燈片秀視窗，用與 Keynote 相同的方式
把幻燈片放進視窗，並把每個佔位物件的位置換算成螢幕座標。`WebPanel.swift` 是一個無邊框的
WebKit 視窗，浮在幻燈片秀上方但不搶走焦點，所以 Keynote 仍會回應你的簡報器。
