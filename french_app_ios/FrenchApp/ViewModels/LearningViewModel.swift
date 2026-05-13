import SwiftUI

@MainActor
@Observable
final class LearningViewModel {
    // MARK: - Data
    var levels: [Level] = []
    var selectedLevelId = "beginner"
    var selectedCategoryId: String? = nil
    var filteredWords: [Word] = []

    // MARK: - Flashcard
    var currentCardIndex = 0
    var learnedWords = Set<String>()
    var isCardFlipped = false

    // MARK: - Progress
    var streak = 0
    var lastStudyDate: String?
    var quizHistory: [QuizRecord] = []

    // MARK: - Quiz
    var quizQuestions: [QuizQuestion] = []
    var quizIndex = 0
    var quizScore = 0
    var quizAnswered = false
    var quizFinished = false

    // MARK: - UI State
    var showingLevelPicker = false
    var toastMessage: String?
    var toastWorkItem: DispatchWorkItem?

    let speech = SpeechService()

    // MARK: - Computed
    var currentLevel: Level? { levels.first { $0.id == selectedLevelId } }
    var currentCategory: Category? {
        guard let id = selectedCategoryId else { return nil }
        return currentLevel?.categories[id]
    }

    var currentWord: Word? {
        guard !filteredWords.isEmpty, filteredWords.indices.contains(currentCardIndex) else { return nil }
        return filteredWords[currentCardIndex]
    }

    var progressPercent: Double {
        guard !filteredWords.isEmpty else { return 0 }
        let count = filteredWords.filter { learnedWords.contains(key(for: $0)) }.count
        return Double(count) / Double(filteredWords.count)
    }

    var learnedInFilter: Int {
        filteredWords.filter { learnedWords.contains(key(for: $0)) }.count
    }

    // MARK: - Init
    init() { loadData() }

    func loadData() {
        guard let url = Bundle.main.url(forResource: "vocabulary", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        if let dict = try? decoder.decode([String: Level].self, from: data) {
            levels = dict.values.sorted(by: { $0.id < $1.id })
        }
        refreshWords()
        loadProgress()
    }

    // MARK: - Navigation
    func selectLevel(_ id: String) {
        selectedLevelId = id
        selectedCategoryId = nil
        refreshWords()
        loadProgress()
        isCardFlipped = false
    }

    func selectCategory(_ id: String?) {
        selectedCategoryId = id
        refreshWords()
        isCardFlipped = false
    }

    func refreshWords() {
        guard let level = currentLevel else { filteredWords = []; return }
        if let catId = selectedCategoryId, let cat = level.categories[catId] {
            filteredWords = cat.words
        } else {
            filteredWords = level.categoryList.flatMap { cat in
                cat.words.map { w in
                    var word = w
                    return word
                }
            }
        }
        currentCardIndex = 0
    }

    // MARK: - Progress Key
    func key(for word: Word) -> String {
        "\(selectedLevelId)::\(word.french)"
    }

    func loadProgress() {
        let storageKey = "progress_\(selectedLevelId)"
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let progress = try? JSONDecoder().decode(ProgressData.self, from: data) else {
            learnedWords = []
            streak = 0
            lastStudyDate = nil
            quizHistory = []
            return
        }
        learnedWords = Set(progress.learnedWords)
        streak = progress.streak
        lastStudyDate = progress.lastStudyDate
        quizHistory = progress.quizHistory
    }

    func saveProgress() {
        let storageKey = "progress_\(selectedLevelId)"
        let progress = ProgressData(
            learnedWords: Array(learnedWords),
            streak: streak,
            lastStudyDate: lastStudyDate,
            quizHistory: quizHistory
        )
        if let data = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    func markKnown() {
        guard let word = currentWord else { return }
        learnedWords.insert(key(for: word))
        updateStreak()
        saveProgress()
        showToast("已标记为认识: \(word.french)")
        advanceCard()
    }

    func markUnknown() {
        guard let word = currentWord else { return }
        updateStreak()
        showToast("已加入复习: \(word.french)")
        advanceCard()
    }

    func advanceCard() {
        guard !filteredWords.isEmpty else { return }
        isCardFlipped = false
        currentCardIndex = (currentCardIndex + 1) % filteredWords.count
    }

    func previousCard() {
        guard !filteredWords.isEmpty else { return }
        isCardFlipped = false
        currentCardIndex = (currentCardIndex - 1 + filteredWords.count) % filteredWords.count
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    func updateStreak() {
        let today = Self.dateFormatter.string(from: Date())
        if lastStudyDate == today { return }

        let yesterday = Self.dateFormatter.string(
            from: Date().addingTimeInterval(-86400)
        )

        streak = (lastStudyDate == yesterday) ? streak + 1 : 1
        lastStudyDate = today
        saveProgress()
    }

    // MARK: - Quiz
    func startQuiz() {
        let pool = filteredWords.isEmpty
            ? (currentLevel?.categoryList.flatMap(\.words) ?? [])
            : filteredWords

        guard pool.count >= 4 else {
            showToast("词汇不足，至少需要4个单词")
            return
        }

        let selected = pool.shuffled().prefix(10)
        quizQuestions = selected.map { word in
            let distractors = pool
                .filter { $0.french != word.french }
                .shuffled()
                .prefix(3)
                .map(\.french)
            return QuizQuestion(
                question: word.chinese,
                correctAnswer: word.french,
                pronunciation: word.pronunciation,
                options: (distractors + [word.french]).shuffled()
            )
        }

        quizIndex = 0
        quizScore = 0
        quizAnswered = false
        quizFinished = false
    }

    func submitQuizAnswer(_ answer: String) -> Bool {
        guard !quizAnswered, quizIndex < quizQuestions.count else { return false }
        quizAnswered = true

        let correct = quizQuestions[quizIndex].correctAnswer
        let isCorrect = answer == correct

        if isCorrect {
            quizScore += 1
            speech.speak(correct)
        }

        updateStreak()
        return isCorrect
    }

    func advanceQuiz() {
        quizIndex += 1
        if quizIndex >= quizQuestions.count {
            quizFinished = true
            let record = QuizRecord(
                date: Self.dateFormatter.string(from: Date()),
                score: quizScore,
                total: quizQuestions.count,
                level: selectedLevelId
            )
            quizHistory.append(record)
            if quizHistory.count > 50 { quizHistory.removeFirst() }
            saveProgress()
        } else {
            quizAnswered = false
        }
    }

    // MARK: - Toast
    func showToast(_ message: String) {
        toastWorkItem?.cancel()
        toastMessage = message
        let work = DispatchWorkItem { [weak self] in
            self?.toastMessage = nil
        }
        toastWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
    }
}
