import SwiftUI

struct ProgressView: View {
    @Environment(LearningViewModel.self) private var vm

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Stats cards
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    statCard(value: "\(vm.learnedInFilter)", label: "已学单词", color: .green)
                    statCard(value: "\(vm.filteredWords.count)", label: "总单词数", color: .blue)
                    statCard(value: "\(vm.streak)", label: "连续天数", color: .orange)
                }
                .padding(.horizontal)
                .padding(.top)

                // Overall progress
                VStack(spacing: 10) {
                    HStack {
                        Text("学习进度")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text("\(Int(vm.progressPercent * 100))%")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    GeometryReader { geo in
                        Capsule()
                            .fill(Color.gray.opacity(0.15))
                            .overlay(alignment: .leading) {
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.green, Color.green.opacity(0.7)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * vm.progressPercent)
                            }
                    }
                    .frame(height: 10)
                }
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                // Level info
                if let level = vm.currentLevel {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("当前级别: \(level.name)")
                            .font(.headline)
                        ForEach(level.categoryList) { cat in
                            let catWords = cat.words
                            let learned = catWords.filter { vm.learnedWords.contains(vm.key(for: $0)) }.count
                            HStack {
                                Text("\(cat.name) (\(cat.nameFr))")
                                    .font(.subheadline)
                                Spacer()
                                Text("\(learned)/\(catWords.count)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                GeometryReader { geo in
                                    Capsule()
                                        .fill(Color.gray.opacity(0.12))
                                        .overlay(alignment: .leading) {
                                            Capsule()
                                                .fill(catWords.isEmpty ? .clear : .green.opacity(0.6))
                                                .frame(width: geo.size.width * (catWords.isEmpty ? 0 : CGFloat(learned) / CGFloat(catWords.count)))
                                        }
                                }
                                .frame(width: 80, height: 6)
                            }
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                }

                // Quiz history
                if !vm.quizHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("测验记录")
                            .font(.headline)

                        ForEach(Array(vm.quizHistory.suffix(10).reversed())) { record in
                            HStack {
                                Text(record.date)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(record.score)/\(record.total)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(
                                        record.total > 0 && Double(record.score) / Double(record.total) >= 0.8
                                        ? .green : .primary
                                    )
                            }
                            .padding(.vertical, 4)

                            if record.id != vm.quizHistory.suffix(10).reversed().last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                }
            }
            .padding(.bottom, 30)
        }
    }

    private func statCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}
