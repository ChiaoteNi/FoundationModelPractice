import Combine
import SwiftUI

struct DemoAppState {
    var theme: DemoTheme = .desert
}

final class DemoStore: ObservableObject {
    @Published var state: DemoAppState

    init(state: DemoAppState = DemoAppState()) {
        self.state = state
    }
}
