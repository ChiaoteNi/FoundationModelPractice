import SwiftUI

extension Font {
    static func demoTitle(size: CGFloat = 24) -> Font {
        .system(size: size, weight: .bold, design: .monospaced)
    }

    static func demoBody(size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }

    static func demoCaption(size: CGFloat = 12) -> Font {
        .system(size: size, weight: .regular, design: .monospaced)
    }
}
