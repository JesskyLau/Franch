import SwiftUI

struct FlashcardView: View {
    @Environment(LearningViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm

        VStack(spacing: 0) {
            if vm.filteredWords.isEmpty {
                ContentUnavailableView(
                    "选择分类",
                    systemImage: "menucard",
                    description: Text("请从右上角筛选器中选择级别和分类")
                )
            } else {
                // Category indicator
                if let cat = vm.currentCategory {
                    Text("\(cat.name) · \(cat.nameFr)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 12)
                }

                Spacer()

                // Card
                flashcard
                    .padding(.horizontal, 24)

                Spacer()

                // Controls
                VStack(spacing: 20) {
                    // Nav buttons + counter
                    HStack(spacing: 24) {
                        Button { vm.previousCard() } label: {
                            Image(systemName: "chevron.left")
                                .font(.title3)
                                .frame(width: 48, height: 48)
                                .background(.regularMaterial, in: Circle())
                        }

                        // Know / Don't know
                        HStack(spacing: 16) {
                            Button {
                                vm.markUnknown()
                            } label: {
                                Label("不认识", systemImage: "xmark")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.red.opacity(0.1), in: Capsule())
                                    .foregroundStyle(.red)
                            }

                            Text("\(vm.currentCardIndex + 1) / \(vm.filteredWords.count)")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()

                            Button {
                                vm.markKnown()
                            } label: {
                                Label("认识", systemImage: "checkmark")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.green.opacity(0.1), in: Capsule())
                                    .foregroundStyle(.green)
                            }
                        }

                        Button { vm.advanceCard() } label: {
                            Image(systemName: "chevron.right")
                                .font(.title3)
                                .frame(width: 48, height: 48)
                                .background(.regularMaterial, in: Circle())
                        }
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width < -60 {
                        vm.advanceCard()
                    } else if value.translation.width > 60 {
                        vm.previousCard()
                    }
                }
        )
    }

    // MARK: - Flashcard
    private var flashcard: some View {
        VStack(spacing: 16) {
            ZStack {
                // Front - French
                frontFace
                    .opacity(vm.isCardFlipped ? 0 : 1)
                    .rotation3DEffect(.degrees(vm.isCardFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))

                // Back - Chinese
                backFace
                    .opacity(vm.isCardFlipped ? 1 : 0)
                    .rotation3DEffect(.degrees(vm.isCardFlipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
            }
        }
        .frame(maxWidth: 400)
        .frame(height: 240)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.5)) {
                vm.isCardFlipped.toggle()
            }
        }
    }

    private var frontFace: some View {
        VStack(spacing: 8) {
            Text(vm.currentWord?.french ?? "")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)

            Text(vm.currentWord?.pronunciation ?? "")
                .font(.callout)
                .italic()
                .foregroundStyle(.secondary)

            Button {
                if let word = vm.currentWord {
                    vm.speech.speak(word.french)
                }
            } label: {
                Image(systemName: "speaker.wave.2")
                    .font(.title3)
                    .frame(width: 48, height: 48)
                    .background(Color.green.opacity(0.1), in: Circle())
                    .foregroundStyle(.green)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        }
    }

    private var backFace: some View {
        VStack(spacing: 8) {
            Text(vm.currentWord?.chinese ?? "")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)

            Text("点击翻转")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [.green, Color.green.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
}
