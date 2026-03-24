//
//  ContentView.swift
//  TRiviaWiz
//
//  Created by Sijan Shrestha on 3/24/26.
//

import SwiftUI
import Foundation
import Combine

struct ContentView: View {
    @StateObject private var viewModel = TriviaViewModel()
    @State private var options = QuizOptions()
    @State private var hasStarted = false
    @State private var showScoreAlert = false

    var body: some View {
        NavigationStack {
            Group {
                if hasStarted {
                    quizView
                } else {
                    optionsView
                }
            }
            .navigationTitle(hasStarted ? "Trivia Quiz" : "Trivia Options")
            .toolbar {
                if hasStarted {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("New Game") {
                            resetToOptions()
                        }
                    }
                }
            }
            .alert(
                viewModel.didAutoSubmit ? "Time's Up" : "Quiz Complete",
                isPresented: $showScoreAlert
            ) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("You scored \(viewModel.score) out of \(viewModel.questions.count).")
            }
            .alert("Unable to Load Questions", isPresented: errorBinding) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "Something went wrong.")
            }
            .onChange(of: viewModel.quizSubmitted) { _, newValue in
                if newValue {
                    showScoreAlert = true
                }
            }
        }
    }

    private var optionsView: some View {
        Form {
            Section("Quiz Setup") {
                Stepper(value: $options.numberOfQuestions, in: 5...25) {
                    Text("Number of Questions: \(options.numberOfQuestions)")
                }

                Picker("Category", selection: $options.category) {
                    ForEach(TriviaCategory.allCases) { category in
                        Text(category.displayName).tag(category)
                    }
                }

                Picker("Difficulty", selection: $options.difficulty) {
                    ForEach(TriviaDifficulty.allCases) { difficulty in
                        Text(difficulty.displayName).tag(difficulty)
                    }
                }

                Picker("Question Type", selection: $options.questionType) {
                    ForEach(TriviaQuestionType.allCases) { type in
                        Text(type.displayName).tag(type)
                    }
                }
            }

            Section {
                Button {
                    Task {
                        await startGame()
                    }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Start Trivia")
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(viewModel.isLoading)
            }
        }
    }

    private var quizView: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Time Left: \(viewModel.timeRemaining)s")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Submit") {
                    viewModel.submitQuiz(autoSubmitted: false)
                }
                .disabled(viewModel.quizSubmitted)
            }
            .padding([.horizontal, .top])

            List {
                ForEach(viewModel.questions) { question in
                    Section(question.prompt) {
                        ForEach(question.answers, id: \.self) { answer in
                            Button {
                                viewModel.selectAnswer(answer, for: question.id)
                            } label: {
                                HStack {
                                    Text(answer)
                                        .foregroundStyle(answerColor(for: answer, in: question))

                                    Spacer()

                                    if question.selectedAnswer == answer {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(viewModel.quizSubmitted ? answerColor(for: answer, in: question) : .blue)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.quizSubmitted)
                        }

                        if viewModel.quizSubmitted {
                            Text("Correct Answer: \(question.correctAnswer)")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { newValue in
                if !newValue {
                    viewModel.errorMessage = nil
                }
            }
        )
    }

    private func answerColor(for answer: String, in question: TriviaQuestionViewData) -> Color {
        guard viewModel.quizSubmitted else {
            return .primary
        }

        if answer == question.correctAnswer {
            return .green
        }

        if answer == question.selectedAnswer {
            return .red
        }

        return .primary
    }

    @MainActor
    private func startGame() async {
        await viewModel.loadQuestions(using: options)

        if viewModel.errorMessage == nil {
            hasStarted = true
            showScoreAlert = false
        }
    }

    private func resetToOptions() {
        viewModel.reset()
        hasStarted = false
        showScoreAlert = false
    }
}

struct QuizOptions {
    var numberOfQuestions: Int = 10
    var category: TriviaCategory = .any
    var difficulty: TriviaDifficulty = .any
    var questionType: TriviaQuestionType = .any
}

enum TriviaDifficulty: String, CaseIterable, Identifiable {
    case any
    case easy
    case medium
    case hard

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .any: return "Any"
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }

    var apiValue: String? {
        self == .any ? nil : rawValue
    }
}

enum TriviaQuestionType: String, CaseIterable, Identifiable {
    case any
    case multiple
    case boolean

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .any: return "Any"
        case .multiple: return "Multiple Choice"
        case .boolean: return "True/False"
        }
    }

    var apiValue: String? {
        self == .any ? nil : rawValue
    }
}

enum TriviaCategory: Int, CaseIterable, Identifiable {
    case any = 0
    case generalKnowledge = 9
    case books = 10
    case film = 11
    case music = 12
    case scienceNature = 17
    case computers = 18
    case mathematics = 19
    case sports = 21
    case geography = 22
    case history = 23

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .any: return "Any"
        case .generalKnowledge: return "General Knowledge"
        case .books: return "Books"
        case .film: return "Film"
        case .music: return "Music"
        case .scienceNature: return "Science & Nature"
        case .computers: return "Computers"
        case .mathematics: return "Mathematics"
        case .sports: return "Sports"
        case .geography: return "Geography"
        case .history: return "History"
        }
    }

    var apiValue: Int? {
        self == .any ? nil : rawValue
    }
}

struct TriviaResponse: Decodable {
    let responseCode: Int
    let results: [TriviaQuestionAPI]

    enum CodingKeys: String, CodingKey {
        case responseCode = "response_code"
        case results
    }
}

struct TriviaQuestionAPI: Decodable {
    let category: String
    let type: String
    let difficulty: String
    let question: String
    let correctAnswer: String
    let incorrectAnswers: [String]

    enum CodingKeys: String, CodingKey {
        case category
        case type
        case difficulty
        case question
        case correctAnswer = "correct_answer"
        case incorrectAnswers = "incorrect_answers"
    }
}

struct TriviaQuestionViewData: Identifiable {
    let id = UUID()
    let prompt: String
    let correctAnswer: String
    let answers: [String]
    var selectedAnswer: String?
}

@MainActor
final class TriviaViewModel: ObservableObject {
    @Published var questions: [TriviaQuestionViewData] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var score = 0
    @Published var quizSubmitted = false
    @Published var timeRemaining = 0
    @Published var didAutoSubmit = false

    private var countdownTask: Task<Void, Never>?

    func loadQuestions(using options: QuizOptions) async {
        isLoading = true
        errorMessage = nil
        score = 0
        quizSubmitted = false
        didAutoSubmit = false
        stopTimer()

        do {
            let response = try await TriviaAPIService.fetchQuestions(using: options)

            guard response.responseCode == 0 else {
                throw TriviaAPIError.emptyResults
            }

            questions = response.results.map { item in
                let correct = item.correctAnswer.htmlDecoded
                let incorrect = item.incorrectAnswers.map { $0.htmlDecoded }
                let allAnswers = (incorrect + [correct]).shuffled()

                return TriviaQuestionViewData(
                    prompt: item.question.htmlDecoded,
                    correctAnswer: correct,
                    answers: allAnswers,
                    selectedAnswer: nil
                )
            }

            if questions.isEmpty {
                throw TriviaAPIError.emptyResults
            }

            startTimer(seconds: 90)
        } catch {
            questions = []
            if let apiError = error as? TriviaAPIError {
                errorMessage = apiError.localizedDescription
            } else {
                errorMessage = "Could not load trivia questions. Please try different options."
            }
        }

        isLoading = false
    }

    func selectAnswer(_ answer: String, for questionID: UUID) {
        guard !quizSubmitted else {
            return
        }

        guard let index = questions.firstIndex(where: { $0.id == questionID }) else {
            return
        }

        questions[index].selectedAnswer = answer
    }

    func submitQuiz(autoSubmitted: Bool) {
        guard !quizSubmitted else {
            return
        }

        stopTimer()
        didAutoSubmit = autoSubmitted
        quizSubmitted = true

        score = questions.reduce(0) { partialResult, question in
            partialResult + (question.selectedAnswer == question.correctAnswer ? 1 : 0)
        }
    }

    func reset() {
        stopTimer()
        questions = []
        score = 0
        isLoading = false
        quizSubmitted = false
        errorMessage = nil
        didAutoSubmit = false
        timeRemaining = 0
    }

    private func startTimer(seconds: Int) {
        stopTimer()
        timeRemaining = seconds

        countdownTask = Task { [weak self] in
            guard let self else { return }

            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))

                if Task.isCancelled {
                    return
                }

                await MainActor.run {
                    if self.timeRemaining > 0 {
                        self.timeRemaining -= 1
                    } else {
                        self.submitQuiz(autoSubmitted: true)
                    }
                }
            }
        }
    }

    private func stopTimer() {
        countdownTask?.cancel()
        countdownTask = nil
    }
}

enum TriviaAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case emptyResults

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Could not build the trivia request URL."
        case .invalidResponse:
            return "Received an invalid response from the trivia service."
        case .emptyResults:
            return "No questions found for these options. Please try different settings."
        }
    }
}

enum TriviaAPIService {
    static func fetchQuestions(using options: QuizOptions) async throws -> TriviaResponse {
        var components = URLComponents(string: "https://opentdb.com/api.php")
        var queryItems = [
            URLQueryItem(name: "amount", value: String(options.numberOfQuestions))
        ]

        if let category = options.category.apiValue {
            queryItems.append(URLQueryItem(name: "category", value: String(category)))
        }

        if let difficulty = options.difficulty.apiValue {
            queryItems.append(URLQueryItem(name: "difficulty", value: difficulty))
        }

        if let questionType = options.questionType.apiValue {
            queryItems.append(URLQueryItem(name: "type", value: questionType))
        }

        components?.queryItems = queryItems

        guard let url = components?.url else {
            throw TriviaAPIError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw TriviaAPIError.invalidResponse
        }

        let decoder = JSONDecoder()
        return try decoder.decode(TriviaResponse.self, from: data)
    }
}

extension String {
    var htmlDecoded: String {
        guard let data = data(using: .utf8) else {
            return self
        }

        let options: [NSAttributedString.DocumentReadingOptionKey: Any] = [
            .documentType: NSAttributedString.DocumentType.html,
            .characterEncoding: String.Encoding.utf8.rawValue
        ]

        return (try? NSAttributedString(data: data, options: options, documentAttributes: nil).string) ?? self
    }
}

#Preview {
    ContentView()
}
