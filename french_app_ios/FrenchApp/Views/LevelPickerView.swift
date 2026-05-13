import SwiftUI

struct LevelPickerView: View {
    @Environment(LearningViewModel.self) private var vm
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                // Levels
                Section("级别") {
                    ForEach(vm.levels) { level in
                        Button {
                            vm.selectLevel(level.id)
                        } label: {
                            HStack {
                                Text(level.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("\(level.totalWords) 词")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 3)
                                    .background(Color.gray.opacity(0.1), in: Capsule())

                                if level.id == vm.selectedLevelId {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.green)
                                        .font(.caption.weight(.semibold))
                                }
                            }
                        }
                    }
                }

                // Categories
                if let level = vm.currentLevel {
                    Section("分类 — \(level.name)") {
                        Button {
                            vm.selectCategory(nil)
                            dismiss()
                        } label: {
                            HStack {
                                Label("全部词汇", systemImage: "books.vertical")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("\(level.totalWords)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                if vm.selectedCategoryId == nil {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.green)
                                        .font(.caption.weight(.semibold))
                                }
                            }
                        }

                        ForEach(level.categoryList) { cat in
                            Button {
                                vm.selectCategory(cat.id)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(cat.name)
                                            .foregroundStyle(.primary)
                                        Text(cat.nameFr)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(cat.words.count)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    if cat.id == vm.selectedCategoryId {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.green)
                                            .font(.caption.weight(.semibold))
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("选择级别与分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
