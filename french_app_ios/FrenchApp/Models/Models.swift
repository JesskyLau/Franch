import Foundation

struct Level: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let categories: [String: Category]

    var categoryList: [Category] {
        categories.values.sorted(by: { $0.id < $1.id })
    }

    var totalWords: Int {
        categoryList.reduce(0) { $0 + $1.words.count }
    }
}

struct Category: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let nameFr: String
    let words: [Word]
}

struct Word: Codable, Identifiable, Hashable {
    let french: String
    let chinese: String
    let pronunciation: String

    var id: String { french }
}

struct QuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let correctAnswer: String
    let pronunciation: String
    let options: [String]
}

struct QuizRecord: Codable, Identifiable {
    var id: String { "\(date)_\(score)_\(total)" }
    let date: String
    let score: Int
    let total: Int
    let level: String
}

struct ProgressData: Codable {
    var learnedWords: [String]
    var streak: Int
    var lastStudyDate: String?
    var quizHistory: [QuizRecord]
}
