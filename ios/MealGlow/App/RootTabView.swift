import SwiftUI

struct RootTabView: View {
    @Environment(\.colorScheme) private var systemScheme
    @Bindable var vm: DietTrackerViewModel
    @State private var showAddMeal = false
    @State private var defaultMealType: MealType = .lunch

    var body: some View {
        let palette = MealGlowPalette.resolve(vm.themeMode, systemScheme: systemScheme)

        ZStack(alignment: .bottom) {
            TabView {
                NavigationStack {
                    TodayView(
                        dateTitle: DateKeyFormatter.displayTitle(for: vm.selectedDateKey),
                        meals: vm.mealsForSelectedDate,
                        goals: vm.goals,
                        onPrevDay: { vm.shiftDate(by: -1) },
                        onNextDay: { vm.shiftDate(by: 1) },
                        onOpenAddMeal: { mt in
                            defaultMealType = mt
                            showAddMeal = true
                        },
                        onDeleteMeal: { entry in
                            Task { await vm.deleteMeal(entry) }
                        }
                    )
                    .navigationTitle("食光記")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                defaultMealType = .lunch
                                showAddMeal = true
                            } label: {
                                Label("記一餐", systemImage: "plus.circle.fill")
                            }
                            .tint(palette.primary)
                        }
                    }
                }
                .tabItem { Label("今日", systemImage: "fork.knife") }

                NavigationStack {
                    MealPhotoFeedView(vm: vm)
                        .navigationTitle("照片牆")
                }
                .tabItem { Label("照片牆", systemImage: "photo.on.rectangle.angled") }

                NavigationStack {
                    StatsView(vm: vm)
                        .navigationTitle("統計")
                }
                .tabItem { Label("統計", systemImage: "chart.bar.fill") }

                NavigationStack {
                    SettingsView(vm: vm)
                        .navigationTitle("設定")
                }
                .tabItem { Label("設定", systemImage: "gearshape.fill") }
            }
            .tint(palette.primary)

            if let toast = vm.toastMessage {
                Text(toast)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(palette.onBackground)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(palette.surface, in: Capsule())
                    .overlay(Capsule().stroke(palette.primary, lineWidth: 1))
                    .shadow(radius: 4)
                    .padding(.bottom, 64)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .environment(\.mealGlowPalette, palette)
        .sheet(isPresented: $showAddMeal) {
            AddMealView(vm: vm, initialMealType: defaultMealType)
                .environment(\.mealGlowPalette, palette)
        }
    }
}
