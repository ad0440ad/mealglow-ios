# 食光記 MealGlow — Public GitHub 儲存庫 iOS 雲端編譯指南

本資料夾已針對 **Public（公開）GitHub 儲存庫** 安全編譯最佳化：程式碼中不包含任何真實專案 ID、資料庫 ID、`REVERSED_CLIENT_ID` 或 `GoogleService-Info.plist`，所有敏感設定皆於 GitHub Actions 編譯當下由 Secrets 注入，且產出的 `.ipa` 會以密碼加密壓縮並於 **1 天後自動過期**。

## 步驟一：建立公開儲存庫的注意事項
- 若要建立專門用於免費編譯 iOS 的 **Public** 儲存庫，建議**不要**上傳根目錄的 `firebase-applet-config.json`（只保留 `ios/` 與 `.github/workflows/ios-build.yml` 即可獨立編譯）。

## 步驟二：在 GitHub 設定 3 個 Actions Secrets
前往你的 GitHub Repository → **Settings → Secrets and variables → Actions → New repository secret**，依序新增：

1. **`GOOGLE_SERVICE_INFO_PLIST_BASE64`**
   - 從 Firebase Console 下載 iOS 的 `GoogleService-Info.plist` 後轉成 Base64：
     - macOS / Linux：`base64 -i GoogleService-Info.plist | tr -d '\n'`
     - Windows PowerShell：`[Convert]::ToBase64String([IO.File]::ReadAllBytes("GoogleService-Info.plist"))`
   - 編譯時會自動從這份 plist 讀取 `REVERSED_CLIENT_ID` 寫入 `Info.plist`，不需手動寫進程式碼。
2. **`FIRESTORE_DATABASE_ID`**
   - 填入你的具名 Firestore 資料庫 ID（例如 `ai-studio-android-...`）。
3. **`IPA_ZIP_PASSWORD`**
   - 設定一組只有你知道的解壓密碼；編譯完成後會將 `.ipa` 打包成加密的 `MealGlow-unsigned-protected.zip`，防止公開庫的訪客直接取得你的安裝檔。

> 若上述 3 個 Secret 皆尚未設定，流程仍會自動以佔位檔案進行乾跑（Dry-run）編譯測試，方便先驗證編譯環境正常。

## 步驟三：啟動雲端編譯與下載安裝
1. 打開 GitHub 上方 **Actions** 分頁 → 選擇 **Build iOS MealGlow IPA** → 點擊 **Run workflow**（可選填自訂的 `bundle_id`）。
2. 等待約 3～5 分鐘完成後，於頁面底部 **Artifacts** 下載 `MealGlow-iOS-Build`。
3. 使用你的 `IPA_ZIP_PASSWORD` 解壓取得 `MealGlow-unsigned.ipa`，並建議**立即在 GitHub 頁面手動刪除該 Artifact**。
4. 使用 **AltStore / Sideloadly / SideStore** 或自己的 Apple 開發者憑證簽章安裝至 iPhone。

## 額外安全建議
- 至 Google Cloud Console → **API 和服務 → 憑證**，為 iOS API Key 設定 **iOS Bundle ID 限制**。
- 至 Firebase Console 啟用 **App Check（App Attest）** 強制驗證，確保僅經簽章的真機 App 可存取 AI 服務。
