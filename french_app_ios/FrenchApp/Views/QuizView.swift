import SwiftUI

struct QuizView: View {
    @Environment(LearningViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm

        VStack(spacing: 0) {
            if vm.quizQuestions.isEmpty {
                VStack(spacing: 24) {
                    ContentUnavailableView(
                        "选择题测验",
                        systemImage: "pencil.and.list.clipboard",
                        description: Text("根据中文意思，选择正确的法语")
                    )

                    Button {
                        vm.startQuiz()
                    } label: {
                        Label("开始测验", systemImage: "play.fill")
                            .font(.headline)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(.green, in: Capsule())
                            .foregroundStyle(.white)
                    }
                }
            } else if vm.quizFinished {
                quizResultView
            } else {
                quizQuestionView
            }
        }
    }

    // MARK: - Quiz Question
    private var quizQuestionView: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 4) {
                HStack {
                    Text("第 \(vm.quizIndex + 1) / \(vm.quizQuestions.count) 题")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("得分: \(vm.quizScore)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.green)
                }
                .padding(.horizontal)

                // Progress bar
                GeometryReader { geo in
                    Capsule()
                        .fill(Color.gray.opacity(0.15))
                        .overlay(alignment: .leading) {
                            Capsule()
                                .fill(.green)
                                .frame(width: geo.size.width * CGFloat(vm.quizIndex) / CGFloat(max(1, vm.quizQuestions.count)))
                        }
                }
                .frame(height: 6)
                .padding(.horizontal)
            }
            .padding(.top, 16)

            Spacer()

            // Question
            Text(vm.quizQuestions[safe: vm.quizIndex]?.question ?? "")
                .font(.system(size: 32, weight: .bold))
                .padding(.bottom, 24)

            // Options
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(vm.quizQuestions[safe: vm.quizIndex]?.options ?? [], id: \.self) { option in
                    quizOptionButton(option)
                }
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    private func quizOptionButton(_ option: String) -> some View {
        let q = vm.quizQuestions[safe: vm.quizIndex]
        let isCorrectOption = option == q?.correctAnswer

        return Button {
            let correct = vm.submitQuizAnswer(option)
            let generator = UIImpactFeedbackGenerator(style: correct ? .heavy : .medium)
            generator.impactOccurred()

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                vm.advanceQuiz()
            }
        } label: {
            Text(option)
                .font(.system(.body, design: .rounded, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(optionBackground(option))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(borderColor(option), lineWidth: optionBorderWidth(option))
                }
        }
        .disabled(vm.quizAnswered)
        .scaleEffect(optionScale(option))
        .animation(.spring(response: 0.3), value: vm.quizAnswered)
    }

    private func optionBackground(_ option: String) -> some ShapeStyle {
        guard vm.quizAnswered,
              let q = vm.quizQuestions[safe: vm.quizIndex] else {
            return AnyShapeStyle(.regularMaterial)
        }
        if option == q.correctAnswer {
            return AnyShapeStyle(Color.green.opacity(0.2))
        }
        if vm.quizAnswered && option != q.correctAnswer {
            return AnyShapeStyle(Color.red.opacity(0.08))
        }
        return AnyShapeStyle(.regularMaterial)
    }

    private func borderColor(_ option: String) -> Color {
        guard vm.quizAnswered,
              let q = vm.quizQuestions[safe: vm.quizIndex] else {
            return .gray.opacity(0.2)
        }
        if option == q.correctAnswer { return .green }
        return .gray.opacity(0.1)
    }

    private func optionBorderWidth(_ option: String) -> CGFloat {
        guard vm.quizAnswered,
              let q = vm.quizQuestions[safe: vm.quizIndex] else { return 1 }
        return option == q.correctAnswer ? 2 : 1
    }

    private func optionScale(_ option: String) -> CGFloat {
        guard vm.quizAnswered,
              let q = vm.quizQuestions[safe: vm.quizIndex],
              option == q.correctAnswer else { return 1 }
        return 1.03
    }

    // MARK: - Result
    private var quizResultView: some View {
        VStack(spacing: 20) {
            Spacer()

            let pct = vm.quizQuestions.isEmpty ? 0 : Int(Double(vm.quizScore) / Double(vm.quizQuestions.count) * 100)
            let emoji = pct >= 80 ? "🎉" : pct >= 50 ? "👍" : "💪"

            Text("\(emoji) 测验完成！")
                .font(.largeTitle.weight(.bold))

            Text("\(vm.quizScore) / \(vm.quizQuestions.count)")
                .font(.system(size: 56, weight: .heavy, design: .rounded))
                .foregroundStyle(.green)

            Text("正确率 \(pct)%")
                .font(.title3)
                .foregroundStyle(.secondary)

            Text(pct >= 80 ? "太棒了！Très bien！" : pct >= 50 ? "不错！继续加油！" : "多练习就会进步！")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 4)

            Spacer()

            Button {
                vm.startQuiz()
            } label: {
                Label("再来一轮", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(.green, in: Capsule())
                    .foregroundStyle(.white)
            }
            .padding(.bottom, 40)
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
