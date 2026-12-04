# line-linux-helper-advanced

本專案 fork 自 [Namnarak/line-linux-helper](https://github.com/Namnarak/line-linux-helper)，並加入**進階功能**：

- X11／XWayland 陰影修復及 KDE Plasma 視窗整合
- 可調整的介面縮放及高解析度啟動圖示
- 單色 Emoji 支援及更多執行環境相依套件

[English](../README.md)

這是非官方社群工具，協助透過 Wine 在 Linux 上執行 **LINE 官方 Windows 版**。

> [!IMPORTANT]
> 本專案不是官方 LINE 安裝程式，也未獲 LY Corporation 或 LINE 的關聯、背書或支援。專案不封裝 LINE 執行檔，不會解碼、反編譯、逆向工程、修補、鏡像或重新散布 LINE。安裝時會直接從 LINE 官方 CDN 下載 Windows 安裝程式，並由 LINE 自行安裝或更新。

## 用途

部分新版 LINE Desktop 會因 Wine 系統 DLL 沒有簽章而顯示安全性驗證錯誤。本工具在 LINE 專用的隔離 Wine prefix 中自動執行社群相容性處理：

1. 偵測 Linux 發行版及套件管理工具。
2. 下載固定版本的 Kron4ek Wine Proton runner，並驗證 SHA-256。
3. 建立 LINE 專用 64 位元 Wine prefix。
4. 安裝字型備援並設定字型顯示。
5. 在本機產生自簽相容性憑證，為 prefix 中的 Wine DLL 加上 Authenticode 簽章。
6. 從 LINE 官方 CDN 下載並執行 LINE 安裝程式。
7. 建立桌面啟動器，並提供修復及診斷指令。

此憑證是**自簽憑證，並非由 Microsoft 核發**。使用前請閱讀 [SECURITY.md](../SECURITY.md)。

## 快速開始

先複製或下載本 fork 並檢視原始碼，再執行：

```bash
git clone https://github.com/yzu1103309/line-linux-helper-advanced.git
cd line-linux-helper-advanced
./install.sh
```

原始專案的 bootstrap 會安裝原始專案，而非本 fork。

```bash
line-linux launch
line-linux doctor
line-linux status           # doctor 的別名
line-linux repair
line-linux repair --fonts   # 只修復字型設定
line-linux update
line-linux uninstall        # 移除工具，保留 LINE prefix 和資料
```

## 支援的發行版

自動安裝相依套件的流程涵蓋 Arch、Debian／Ubuntu、Fedora 和 openSUSE 系列；其他 x86_64 發行版可自行安裝相依套件後使用 `--no-packages`。各發行版的套件名稱及可用性可能隨版本不同。

Arch 需要啟用 multilib。Debian／Ubuntu 的自動安裝會啟用 i386 架構並安裝 32 位元執行環境、FreeType 和 Fontconfig。不可變／OSTree 系統會略過自動套件安裝，請使用發行版支援的方法安裝相依套件。NixOS、Alpine／musl 和非 x86_64 系統目前不在支援範圍內。

```bash
./install.sh --no-packages
```

## 相容性設定

```text
Runner: Kron4ek Wine Proton 11.0-1 (amd64)
SHA256: 270dcbc3fdea9a19f1b60caed99fd8040639fb4626c69d424d0efdb12eb67b9f
LINE 來源: https://desktop.line-scdn.net/win/new/LineInst.exe
```

Wine runner 固定版本並驗證雜湊。LINE 本身不由本專案託管或固定版本；官方 bootstrapper 會透過 LINE 的服務安裝當時提供的版本。

安裝程式會以英文語系啟動，以減少安裝畫面出現缺字方框的情況；部分控制項仍可能顯示異常。透過本工具啟動的 LINE 會使用使用者工作階段的原本語系；安裝程式結束前可能自行啟動 LINE。

## 指令

```text
line-linux install [--dry-run] [--no-packages] [--no-desktop] [--prefix PATH]
line-linux launch [--prefix PATH]
line-linux update [--prefix PATH]
line-linux repair [--fonts] [--no-packages] [--prefix PATH]
line-linux doctor [--prefix PATH]
line-linux status [--prefix PATH]
line-linux scale [FACTOR|PERCENT|--status|--reset]
line-linux uninstall [--yes]
line-linux disclaimer
line-linux version
```

使用 `./install.sh --dry-run` 預覽操作；使用 `./install.sh --prefix "$HOME/.line-test"` 指定 prefix。預設路徑為 `~/.local/share/line-linux-helper/prefix`。

## 進階功能

### 陰影修復

LINE 使用獨立的透明邊緣視窗繪製陰影。在 X11 和 XWayland 下，陰影可能殘留在其他視窗上方。本工具編譯事件驅動的 XCB 服務，將符合條件的陰影視窗設為透明，保留視窗邊緣縮放功能；不使用定時 polling，也不修改 LINE 執行檔。

安裝或 repair 時，若有圖形工作階段的 `DISPLAY`、systemd user manager、C 編譯器與 XCB 開發檔，就會啟用服務；條件不足時會提示或略過。可用以下指令檢查：

```bash
systemctl --user status line-linux-shadow.service
journalctl --user -u line-linux-shadow.service -b
```

此功能已在 KDE Plasma 6 的 X11 和 XWayland 測試；其他視窗管理員和 compositor 的行為可能不同。工具會辨識並停用已知的舊版獨立陰影服務，再啟用整合版；無法辨識的同名服務則會保留。

### 桌面啟動器及視窗圖示

啟動器安裝高解析度圖示，並設定 `SteamAppId=line_linux`，讓 Proton 使用 `steam_app_line_linux` 識別 LINE 視窗；desktop entry 使用相同的 `StartupWMClass`。可從應用程式選單或 `line-linux launch` 啟動 LINE。

在 KDE Plasma 上，工具會加入專用 KWin 規則，將符合條件的 LINE 視窗對應到 `line-linux-helper.desktop`，保留其他視窗規則。在 KDE X11 上，相同的事件驅動服務還會為符合條件的視窗設定 `_KDE_NET_WM_DESKTOP_FILE`，協助 Plasma 工作列匹配。如果規則或圖示未立即生效，請完全關閉並重啟 LINE；必要時重新登入。

GNOME、XFCE 和 Cinnamon 使用標準 desktop entry；其工作列及視窗圖示行為尚未驗證。KDE X11 專用屬性不會套用到其他桌面。

### 介面縮放

互動式安裝和 `line-linux scale` 提供 100%、**125%（建議）**、150%、175%、200% 及自訂倍率，可用上下方向鍵選擇並按 Enter 確認。工具在 LINE prefix 設定 Wine 的 `LogPixels`，以 `96 × 倍率` 四捨五入計算 DPI；允許範圍為 75%–300%。

```bash
line-linux scale           # 互動式選單
line-linux scale 150%      # 直接設定倍率
line-linux scale 1.25      # 相當於 125%
line-linux scale --status  # 查詢目前 DPI 與倍率
line-linux scale --reset   # 恢復 100%（96 DPI）
```

修改後請完全關閉 LINE（包含系統匣），再重新啟動。每次互動式重新安裝都會顯示選單，預設選取 125%；非互動式重新安裝及 repair 會保留既有 DPI 設定。

### Emoji 和字型顯示

工具會將隨附的 **Noto Emoji Regular 靜態字型**複製到 LINE 專用 Wine prefix。Emoji 為單色，實際顯示和覆蓋範圍取決於 Wine 和 LINE。這是固定快照，不會自動下載最新版；字型採 SIL Open Font License，見 [OFL.txt](../assets/fonts/OFL.txt)。工具不會為 Emoji 加入額外的字型替代或 FontLink 設定。

原有字型設定包括透過 Winetricks 安裝 CJK 備援、使用可用的 Noto 和 Liberation 系統字型、RGB 字型平滑（gamma 1400），以及缺少 Windows 介面字型時的備援映射。可執行 `line-linux repair --fonts` 重新套用；顯示效果可能因 Wine 版本及桌面環境而異。

### 執行環境相依套件

Debian／Ubuntu 的自動套件安裝會啟用 i386，並要求安裝 32 位元 libc、FreeType、Fontconfig 及套件管理器所需的相依項目。Arch 需要啟用 multilib。各發行版版本的套件名稱及可用性可能不同，可用 `--no-packages` 自行管理相依套件。

## 專案範圍與安全性

本專案不提供 LINE 的 Linux 原生移植，不修改 LINE 執行檔或其 DLL，也不在系統全域修改 Wine DLL。無法保證 Wine 不支援的通話、視訊或通知功能持續正常。

只有專用 prefix 中的 Wine DLL 會被簽署。私鑰在本機產生、權限為 `0600`，並儲存在 `~/.local/share/line-linux-helper/signing/`；工具不會上傳私鑰或憑證。憑證雖使用 Windows 風格的相容性中繼資料，仍是自簽憑證，僅用於繞過目前 LINE 在 Wine prefix 中的系統 DLL 簽章檢查。完整威脅模型見 [SECURITY.md](../SECURITY.md)。

## 疑難排解與開發

執行 `line-linux doctor` 進行診斷。若更新 Wine 後再次出現 `NO_SIGNATURE`，執行 `line-linux repair`；若要重新從官方 CDN 下載 LINE，執行 `line-linux update`。其他資訊見 [troubleshooting.md](troubleshooting.md)。

本機檢查：

```bash
tests/smoke.sh
shellcheck install.sh uninstall.sh bin/line-linux lib/*.sh tests/*.sh
```

ShellCheck 為選用工具。CI 禁止封裝 Windows／LINE 執行檔。

## 商標與授權

LINE 及相關名稱、標誌和商標屬於各自權利人，本專案使用名稱僅為說明相容性，不代表關聯。

本專案程式碼採 [MIT License](../LICENSE)，不適用於 LINE、Wine、Kron4ek Wine-Builds、Winetricks 或執行期間下載的軟體。隨附 Noto Emoji 字型使用其自身授權。
