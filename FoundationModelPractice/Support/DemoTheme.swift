import SwiftUI

struct DemoPalette {
    let primaryAccent: Color
    let backgroundBase: Color
    let surfacePanel: Color
    let textPrimary: Color
    let textSecondary: Color
    let backgroundSecondary: Color
}

struct DemoTheme {
    let palette: DemoPalette

    var colorPalette: DemoPalette {
        palette
    }

    static let desert = DemoTheme(
        palette: DemoPalette(
            primaryAccent: Color(hex: "FFB347"),
            backgroundBase: Color(hex: "1F1510"),
            surfacePanel: Color(hex: "3E2F26"),
            textPrimary: Color(hex: "FFECC0"),
            textSecondary: Color(hex: "D4C4A8"),
            backgroundSecondary: Color(hex: "291F1A")
        )
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
