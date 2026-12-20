import SwiftUI

struct SettingsView: View {
    @Environment(\.mealGlowPalette) private var palette
    @Bindable var vm: DietTrackerViewModel

    var body: some View {
        Form {
            Section("外觀主題") {
                Picker("主題配色", selection: $vm.themeMode) {
                    ForEach(AppThemeMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
            }

            Section("AI 辨識引擎") {
                Picker("來源", selection: $vm.aiProvider) {
                    Text("Firebase AI / Gemini（免金鑰）").tag(AiProvider.firebaseDefault)
                    Text("NVIDIA Vision").tag(AiProvider.nvidia)
                }
                if vm.aiProvider == .firebaseDefault {
                    Picker("速度模式", selection: $vm.aiSpeedMode) {
                        Text("極速 (gemini-3.5-flash-lite)").tag(AiSpeedMode.fast)
                        Text("精準 (gemini-3.8-flash)").tag(AiSpeedMode.accurate)
                    }
                } else {
                    SecureField("NVIDIA API Key", text: $vm.nvidiaApiKey)
                }
            }

            Section("每日目標快速套用") {
                Button("均衡健康（2000 kcal）") {
                    Task { await vm.updateGoals(.balanced) }
                }
                Button("減脂高蛋白（1650 kcal）") {
                    Task { await vm.updateGoals(.fatLossHighProtein) }
                }
                Button("控糖低鹽（1800 kcal）") {
                    Task { await vm.updateGoals(.lowSugarLowSalt) }
                }
            }

            Section("雲端同步（Firestore 具名資料庫）") {
                if let email = vm.currentUserEmail, vm.storageMode == .cloud {
                    Text("已登入：\(email)")
                    Button("登出並切回本機模式", role: .destructive) {
                        vm.stopCloudSync()
                    }
                } else {
                    Text("目前為本機儲存模式")
                        .foregroundStyle(.secondary)
                    Button("Google 登入並啟用雲端同步") {
                        Task { await vm.signInWithGoogleAndSync() }
                    }
                }
            }
        }
    }
}
