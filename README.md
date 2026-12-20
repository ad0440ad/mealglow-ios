# 食光記 MealGlow (iOS)

[![Build iOS MealGlow IPA](https://github.com/ad0440ad/mealglow-ios/actions/workflows/ios-build.yml/badge.svg)](https://github.com/ad0440ad/mealglow-ios/actions/workflows/ios-build.yml)
![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-blue)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-orange)
![Zero Secrets](https://img.shields.io/badge/security-Zero%20Hardcoded%20Secrets-brightgreen)

**食光記（MealGlow）** 是一款專為台灣飲食習慣打造的原生 iOS SwiftUI 營養追蹤 App，結合 AI 影像／文字營養估算、7 大營養素目標追蹤、每日飲食海報與 Firebase 雲端同步，並針對 **Public GitHub 儲存庫免 Mac 雲端編譯** 進行安全設計。

---

## 核心功能

- **AI 拍照與文字營養估算**：支援透過 **Firebase AI（Gemini）** 或自備 **NVIDIA Vision API Key**，自動辨識餐點並估算熱量、碳水化合物、蛋白質、脂肪、膳食纖維、糖與鹽（鈉換算）。
- **離線台灣常見食物資料庫**：內建台灣外食與超商常見餐點營養資料，無網路或未串接任何 API 也能搜尋與紀錄。
- **今日總覽與 7 大營養素目標**：即時追蹤每日營養進度，並內建一鍵套用目標預設（均衡健康 2000 kcal、減脂高蛋白 1650 kcal、控糖低鹽 1800 kcal）。
- **照片牆與每日飲食海報**：依日期回顧餐點照片，並透過 SwiftUI `ImageRenderer` 一鍵匯出每日飲食海報儲存至相簿。
- **趨勢統計圖表**：透過 Apple 原生 `Swift Charts` 視覺化檢視多日熱量與營養素變化。
- **多主題外觀與雲端同步**：支援多套視覺主題切換，並整合原生 Google 登入與 Cloud Firestore 跨裝置同步。

---

## 快速開始：選擇你的使用方式

| 使用情境 | 是否需要自建 Firebase | AI 拍照估算 | 雲端跨裝置同步 | 取得 `.ipa` 方式 |
| --- | --- | --- | --- | --- |
| **方式 A：完整版（推薦）** | 需要（免費方案即可） | Firebase AI (Gemini) 或 NVIDIA Vision | 支援（Google 登入 + Firestore） | Fork 本專案 → 設定 3 個 Secrets → 雲端編譯正式加密版 |
| **方式 B：免 Firebase 快速體驗** | 不需要 | 支援（於 App 內貼上自己的 **NVIDIA API Key**） | 本機儲存（不同步雲端） | 直接下載 Actions 乾跑版 `.ipa`（或直接 Fork 跑 Dry-run） |

---

## 一、如何下載或雲端編譯 `.ipa`（免 Mac）

### 方式 A：Fork 並串接自己的 Firebase（完整功能）

#### 步驟 1：建立自己的 Firebase 專案
1. 前往 [Firebase Console](https://console.firebase.google.com/) 建立專案，並開啟以下服務：
   - **Authentication**：啟用 **Google** 登入方式。
   - **Cloud Firestore**：建立資料庫（可使用預設 `(default)` 或具名資料庫）。
   - **Firebase AI Logic（Gemini Developer API）**：啟用 Gemini API 供 App 呼叫 AI 營養估算。
2. 在專案設定中新增一個 **iOS App**，填入你自訂的 **Bundle ID**（例如 `com.yourname.mealglow`），並下載 **`GoogleService-Info.plist`**。
3. 將下載的 `GoogleService-Info.plist` 轉換為單行 Base64 字串：
   - **Windows PowerShell**：
     ```powershell
     [Convert]::ToBase64String([IO.File]::ReadAllBytes("GoogleService-Info.plist"))
     ```
   - **macOS / Linux**：
     ```bash
     base64 -i GoogleService-Info.plist | tr -d '\n'
     ```

#### 步驟 2：在你的 GitHub 儲存庫設定 3 個 Secrets
1. 先 **Fork** 本儲存庫到你的 GitHub 帳號。
2. 前往你 Fork 後的儲存庫 → **Settings → Secrets and variables → Actions → New repository secret**，依序新增：

| Secret 名稱 | 說明 |
| --- | --- |
| `GOOGLE_SERVICE_INFO_PLIST_BASE64` | 上一步轉換出的單行 Base64 字串（CI 會自動讀取其中的 `REVERSED_CLIENT_ID` 寫入 `Info.plist`） |
| `FIRESTORE_DATABASE_ID` | 你的 Firestore 資料庫 ID（若使用預設資料庫請填 `(default)`） |
| `IPA_ZIP_PASSWORD` | 自訂解壓密碼，編譯完成會將 `.ipa` 加密打包為 `MealGlow-unsigned-protected.zip` |

#### 步驟 3：啟動雲端編譯並下載
1. 前往儲存庫上方 **Actions** → 點選 **Build iOS MealGlow IPA** → 點擊右側 **Run workflow**。
2. 在 `bundle_id` 欄位填入與 Firebase Console **完全一致**的 Bundle ID（例如 `com.yourname.mealglow`），點選執行並等待約 3～5 分鐘。
3. 編譯成功後捲到頁面底部 **Artifacts**，下載 **`MealGlow-iOS-Build`**。
4. 使用你的 `IPA_ZIP_PASSWORD` 解壓取得 **`MealGlow-unsigned.ipa`**，並建議**立即在 GitHub 頁面手動刪除該 Artifact**。

---

### 方式 B：免設定 Firebase，直接下載乾跑版（搭配本機模式或 NVIDIA API）

1. 前往 **Actions → Build iOS MealGlow IPA**，點進最新一次成功（綠勾）的執行紀錄，在底部 **Artifacts** 下載 `MealGlow-iOS-Build`（若已超過 1 天保存期限，可 Fork 後不填任何 Secrets 直接按 `Run workflow` 重新產出）。
2. 解壓取得 **`MealGlow-unsigned-dryrun.ipa`**。
3. 安裝後可直接使用本機紀錄與台灣食物資料庫；若需 AI 拍照／文字估算，請參考下方「串接自己的 NVIDIA Vision API」。

> 若你手邊有 Mac 與 Xcode 16+，也可直接 `git clone` 本專案，安裝 XcodeGen（`brew install xcodegen`）後，於 `ios/` 目錄執行 `xcodegen generate` 開啟 `MealGlow.xcodeproj` 編譯安裝。

---

## 二、如何簽章並安裝到 iPhone

GitHub Actions 產出的是未簽章 `.ipa`，無法直接點開安裝，請在電腦本機使用以下工具搭配你的 Apple ID 簽章（**請勿**將個人 Apple ID 帳密寫入 GitHub Actions）：

### 方法 1：SideStore（長期自用最推薦）
1. 依 [SideStore 官方文件](https://sidestore.io/) 首次透過電腦（Windows / macOS）將 SideStore 裝進 iPhone。
2. 將解壓出來的 `.ipa` 傳到 iPhone（透過 AirDrop、iCloud Drive 或「檔案」App）。
3. 在 SideStore 中點選 `+` 匯入該 `.ipa` 即可自動簽章並安裝。
4. 之後每 7 天只需連上 Wi-Fi，就能直接在 iPhone 上自動續簽，不用再接電腦。

### 方法 2：Sideloadly（Windows / macOS 最快測試）
1. 在電腦安裝 [Sideloadly](https://sideloadly.io/) 並透過傳輸線連接 iPhone。
2. 將 `MealGlow-unsigned.ipa`（或乾跑版 `.ipa`）拖進 Sideloadly，輸入你的 Apple ID。
3. **重要**：若你使用「方式 A（自建 Firebase）」，請確認簽章後的 Bundle ID 與 `GoogleService-Info.plist` 一致，否則 Google 登入會失敗。
4. 點擊 **Start** 完成簽章並自動安裝到 iPhone（免費 Apple ID 有效期限為 7 天，到期前重裝一次即可保留資料）。

### 方法 3：付費 Apple Developer 帳號（免 7 天續簽）
- 具備 Apple Developer Program（$99/年）資格者，可用自己的開發者憑證簽章（效期 1 年）或透過 Xcode / TestFlight 分發給自己安裝。

### 首次安裝至 iPhone 必做設定（iOS 16+）
1. **信任開發者憑證**：前往 iPhone **設定 → 一般 → VPN 與裝置管理** → 點選你的 Apple ID 開發者 App → 點擊**信任**。
2. **開啟開發者模式**：前往 iPhone **設定 → 隱私權與安全性 → 開發者模式** → 開啟並依提示重開機。

---

## 三、如何串接自己的 AI API 與雲端同步

開啟 App 後，點擊底部導覽列的 **「設定」** 分頁，即可依需求切換 AI 引擎與同步方式：

### 1. 使用 Firebase AI / Gemini（免手動輸入 API Key）
- 適用對象：已透過「方式 A」注入自己 `GoogleService-Info.plist` 編譯的正式版。
- 設定路徑：**設定 → AI 辨識引擎 → 來源** 選擇 **`Firebase AI / Gemini（免金鑰）`**。
- 可依需求切換速度模式：
  - **極速 (`gemini-3.5-flash-lite`)**：回應最快、適合日常快速記錄。
  - **精準 (`gemini-3.8-flash`)**：辨識細緻度更高，適合複雜便當或合菜。

### 2. 串接自己的 NVIDIA Vision API Key（免建 Firebase 也能用 AI 拍照估算）
- 適用對象：任何版本皆可用（包含乾跑版，無需設定 Firebase）。
- 申請步驟：
  1. 前往 [NVIDIA NIM / build.nvidia.com](https://build.nvidia.com/) 登入帳號並免費建立一組 API Key（格式通常為 `nvapi-...`）。
  2. 開啟 App → **設定 → AI 辨識引擎 → 來源** 切換為 **`NVIDIA Vision`**。
  3. 在 **`NVIDIA API Key`** 欄位貼上你的金鑰即可立即使用拍照與文字估算（金鑰僅儲存在手機本機）。
- 預設端點與模型（定義於 `ios/MealGlow/Services/AI/NvidiaVisionAI.swift`）：
  - Endpoint：`https://integrate.api.nvidia.com/v1/chat/completions`
  - Model：`nvidia/nemotron-3.5-super-vl-120b-a12b`

### 3. 改接其他 OpenAI 相容視覺模型（進階自訂）
若你想串接自己的 OpenRouter、Groq、Together AI 或自架相容 OpenAI Chat Completions 格式的視覺 API，只需修改 `ios/MealGlow/Services/AI/NvidiaVisionAI.swift` 中的以下兩行並重新編譯：
```swift
private let endpoint = URL(string: "https://你的-openai-相容端點/v1/chat/completions")!
private let modelName = "你的視覺模型名稱"
```
安裝後同樣在 App 的 **設定 → AI 辨識引擎 → NVIDIA Vision** 貼上對應服務的 API Key 即可。

### 4. 啟用 Google 登入與 Firestore 雲端同步
- 設定路徑：**設定 → 雲端同步（Firestore 具名資料庫）→ 點擊「Google 登入並啟用雲端同步」**。
- 資料庫結構（每個使用者僅能存取自己 UID 下的資料）：
  - `users/{uid}/meal_entries/{entryId}`：餐點與照片紀錄
  - `users/{uid}/settings/goals`：每日 7 大營養素目標

---

## 四、App 日常使用指南

1. **今日**：查看當日熱量與 7 大營養素達標進度、切換日期，點選右上角新增餐點。
2. **新增餐點**：
   - **AI 拍照／文字估算**：選取餐點照片或輸入描述（例：「雞腿便當飯一半、微糖珍奶」），由 AI 自動拆解品項與營養素並產生營養師短評。
   - **台灣食物庫**：離線搜尋便當、超商、早餐店等常見食物快速加入。
   - **手動輸入**：自由輸入品名、份量與各項營養數值。
3. **照片牆**：集中瀏覽每日餐點照片，可一鍵生成並儲存「每日飲食紀錄海報」至 iPhone 相簿。
4. **統計**：透過 `Swift Charts` 檢視近期的熱量與營養素變化趨勢。
5. **設定**：切換視覺主題、一鍵套用每日目標預設（均衡健康 / 減脂高蛋白 / 控糖低鹽）、切換 AI 引擎與管理 Google 雲端同步。

---

## 技術架構與目錄結構

- **UI / 架構**：SwiftUI（iOS 17.0+）、MVVM、Swift Charts
- **專案生成**：[XcodeGen](https://github.com/yonaskolb/XcodeGen)（`ios/project.yml`）
- **套件依賴（Swift Package Manager）**：
  - `firebase-ios-sdk`（`FirebaseAuth`、`FirebaseFirestore`、`FirebaseAI`、`FirebaseAppCheck`）
  - `GoogleSignIn-iOS`（`GoogleSignIn`、`GoogleSignInSwift`）
- **CI / CD**：GitHub Actions（`macos-15` Runner）自動建置未簽章 Release `.ipa`

```text
.
├── .github/
│   └── workflows/
│       └── ios-build.yml        # GitHub Actions 雲端編譯與加密封裝流程
├── ios/
│   ├── project.yml              # XcodeGen 專案設定（不含任何真實金鑰或 ID）
│   ├── README.md                # 進階編譯筆記
│   └── MealGlow/
│       ├── App/                 # App 進入點與分頁導覽
│       ├── Models/              # 營養素與餐點資料模型
│       ├── Services/
│       │   ├── AI/              # Firebase AI 與 NVIDIA Vision 估算服務
│       │   ├── Firebase/        # Google 登入與 Firestore 同步服務
│       │   └── Local/           # 離線台灣食物資料庫
│       ├── ViewModels/          # 飲食追蹤狀態管理
│       └── Views/               # 今日、新增餐點、照片牆、統計、設定與主題
└── .gitignore
```

---

## 安全設計與建議

- **零硬編碼機密**：本儲存庫不含任何真實 API Key、專案 ID、資料庫 ID、`REVERSED_CLIENT_ID` 或 `GoogleService-Info.plist`。
- **加密產物與 1 天過期**：只要設定了真實 `GOOGLE_SERVICE_INFO_PLIST_BASE64`，CI 會強制要求 `IPA_ZIP_PASSWORD` 加密產物，且 Artifact 僅保留 1 天。
- **Google Cloud API Key 限制**：建議至 **Google Cloud Console → API 和服務 → 憑證**，為你的 iOS API Key 加上 **iOS 應用程式（Bundle ID）限制**。
- **Firebase App Check**：若使用付費開發者帳號發布，建議至 **Firebase Console** 啟用 **App Check（App Attest）** 保護 AI 與資料庫存取（免費 Apple ID 側載環境請留意 App Attest 限制）。
