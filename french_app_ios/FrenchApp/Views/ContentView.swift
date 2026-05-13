import SwiftUI

struct ContentView: View {
    @Environment(LearningViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm

        TabView {
            NavigationStack {
                FlashcardView()
                    .navigationTitle("学法语")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { vm.showingLevelPicker = true } label: {
                                Image(systemName: "line.3.horizontal.decrease")
                            }
                        }
                    }
            }
            .tabItem {
                Label("学习", systemImage: "menucard")
            }

            NavigationStack {
                QuizView()
                    .navigationTitle("测验")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("测验", systemImage: "pencil.and.list.clipboard")
            }

            NavigationStack {
                ProgressView()
                    .navigationTitle("进度")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tabItem {
                Label("进度", systemImage: "chart.bar")
            }
        }
        .sheet(isPresented: $vm.showingLevelPicker) {
            LevelPickerView()
                .environment(vm)
                .presentationDetents([.medium, .large])
        }
        .overlay(alignment: .bottom) {
            if let msg = vm.toastMessage {
                Text(msg)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .background(Color(uiColor: .darkGray), in: Capsule())
                    .padding(.bottom, 100)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring, value: vm.toastMessage)
            }
        }
    }
}
