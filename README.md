# 食光記 MealGlow (iOS)

[![Build iOS MealGlow IPA](https://github.com/ad0440ad/mealglow-ios/actions/workflows/ios-build.yml/badge.svg)](https://github.com/ad0440ad/mealglow-ios/actions/workflows/ios-build.yml)
![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-blue)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-orange)
![Zero Secrets](https://img.shields.io/badge/security-Zero%20Hardcoded%20Secrets-brightgreen)

**食光記（MealGlow）** 是一款專為台灣飲食習慣打造的原生 iOS SwiftUI 營養追蹤 App，結合 AI 影像／文字營養估算、7 大營養素目標追蹤、每日飲食海報與 Firebase 雲端同步，並針對 **Public GitHub 儲存庫免 Mac 雲端編譯** 進行安全設計。

---

## 核心功能

- **AI 拍照與文字營養估算**：支援透過 Firebase AI（Gemini）或自訂 NVIDIA Vision API，自動辨識餐點並估算熱量、蛋白質、碳水化合物、脂肪、膳食纖維、糖與鈉。
- **台灣常見食物資料庫**：內建台灣外食與超商常見餐點營養資料，支援離線搜尋與快速紀錄。
- **今日總覽與營養達標追蹤**：即時檢視當日 7 大營養素進度、餐別清單與個人化飲食目標預設（減脂、維持、增肌等）。
- **照片牆與每日餐點海報**：依日期回顧餐點照片，並使用 SwiftUI `ImageRenderer` 一鍵輸出每日飲食紀錄海報。
- **趨勢統計圖表**：透過 Apple 原生 `Swift Charts` 視覺化追蹤多日熱量與營養素變化。
- **多主題外觀與雲端同步**：支援多套視覺主題切換，並整合原生 Google 登入與 Cloud Firestore 跨裝置同步。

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
│   ├── README.md                # 進階編譯說明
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
