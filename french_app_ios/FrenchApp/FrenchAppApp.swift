import SwiftUI

@main
struct FrenchAppApp: App {
    @State private var viewModel = LearningViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(viewModel)
                .tint(.green)
        }
    }
}
