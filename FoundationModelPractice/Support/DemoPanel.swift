import SwiftUI

struct DemoPanel<Content: View>: View {
    var borderColor: Color
    var content: Content

    init(borderColor: Color, @ViewBuilder content: () -> Content) {
        self.borderColor = borderColor
        self.content = content()
    }

    var body: some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(borderColor.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor.opacity(0.6), lineWidth: 1)
            )
    }
}
