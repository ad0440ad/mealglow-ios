import SwiftUI

struct MealGlowPalette {
    let background: Color
    let surface: Color
    let surfaceLow: Color
    let primary: Color
    let secondary: Color
    let onBackground: Color
    let onSurfaceVariant: Color
    let outline: Color
    let error: Color

    static let calorieOk   = Color(hex: 0x4E7D5B)
    static let calorieOver = Color(hex: 0xE07A3D)
    static let carbs       = Color(hex: 0xD99B38)
    static let protein     = Color(hex: 0x4E7D5B)
    static let fat         = Color(hex: 0xE07A3D)
    static let fiber       = Color(hex: 0x6B9B59)
    static let sugar       = Color(hex: 0xD16B73)
    static let salt        = Color(hex: 0x5E8394)

    static let creamLight = MealGlowPalette(
        background:       Color(hex: 0xFAF8F3),
        surface:          Color(hex: 0xFFFFFF),
        surfaceLow:       Color(hex: 0xF3EFE6),
        primary:          Color(hex: 0x4E7D5B),
        secondary:        Color(hex: 0xE07A3D),
        onBackground:     Color(hex: 0x232B24),
        onSurfaceVariant: Color(hex: 0x646E65),
        outline:          Color(hex: 0xD6CFC2),
        error:            Color(hex: 0xC94A4A)
    )

    static let skyBlue = MealGlowPalette(
        background:       Color(hex: 0xF0F7FE),
        surface:          Color(hex: 0xFFFFFF),
        surfaceLow:       Color(hex: 0xE6F2FC),
        primary:          Color(hex: 0x2B84CC),
        secondary:        Color(hex: 0x2A9BB5),
        onBackground:     Color(hex: 0x182A3A),
        onSurfaceVariant: Color(hex: 0x526A7E),
        outline:          Color(hex: 0xBBD4E8),
        error:            Color(hex: 0xC94A4A)
    )

    static let darkForest = MealGlowPalette(
        background:       Color(hex: 0x151B16),
        surface:          Color(hex: 0x1E2620),
        surfaceLow:       Color(hex: 0x263029),
        primary:          Color(hex: 0x9AC9A6),
        secondary:        Color(hex: 0xF4A26F),
        onBackground:     Color(hex: 0xF0EDE5),
        onSurfaceVariant: Color(hex: 0xB3BEB5),
        outline:          Color(hex: 0x3A463D),
        error:            Color(hex: 0xEF9A9A)
    )

    static func resolve(_ mode: AppThemeMode, systemScheme: ColorScheme) -> MealGlowPalette {
        switch mode {
        case .creamLight: return .creamLight
        case .skyBlue:    return .skyBlue
        case .darkForest: return .darkForest
        case .system:     return systemScheme == .dark ? .darkForest : .creamLight
        }
    }
}

private struct MealGlowPaletteKey: EnvironmentKey {
    static let defaultValue: MealGlowPalette = .creamLight
}

extension EnvironmentValues {
    var mealGlowPalette: MealGlowPalette {
        get { self[MealGlowPaletteKey.self] }
        set { self[MealGlowPaletteKey.self] = newValue }
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}
