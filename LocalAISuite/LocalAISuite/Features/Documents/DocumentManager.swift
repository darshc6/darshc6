//
//  DocumentManager.swift
//  LocalAISuite
//
//  Document management with AI-powered editing
//

import Foundation
import Combine

// MARK: - Document
struct Document: Identifiable, Codable {
    let id: String
    var title: String
    var content: String
    let createdAt: Date
    var updatedAt: Date
    var tags: [String]
    var isFavorite: Bool
    var wordCount: Int {
        content.split(separator: " ").count
    }

    init(id: String = UUID().uuidString,
         title: String = "Untitled",
         content: String = "",
         createdAt: Date = Date(),
         updatedAt: Date = Date(),
         tags: [String] = [],
         isFavorite: Bool = false) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.tags = tags
        self.isFavorite = isFavorite
    }
}

// MARK: - AI Action
enum AIDocumentAction: String, CaseIterable {
    case improve = "Improve Writing"
    case expand = "Expand"
    case summarize = "Summarize"
    case simplify = "Simplify"
    case professional = "Make Professional"
    case casual = "Make Casual"
    case fixGrammar = "Fix Grammar"
    case translate = "Translate"
    case continue_ = "Continue Writing"
    case rewrite = "Rewrite"

    var icon: String {
        switch self {
        case .improve: return "wand.and.stars"
        case .expand: return "arrow.up.left.and.arrow.down.right"
        case .summarize: return "text.alignleft"
        case .simplify: return "text.badge.minus"
        case .professional: return "briefcase.fill"
        case .casual: return "message.fill"
        case .fixGrammar: return "checkmark.circle"
        case .translate: return "globe"
        case .continue_: return "arrow.right"
        case .rewrite: return "arrow.triangle.2.circlepath"
        }
    }

    func buildPrompt(for text: String, context: String = "") -> String {
        let base = context.isEmpty ? text : "\(context)\n\nFocus on: \(text)"

        switch self {
        case .improve:
            return "Improve the following text while maintaining its core message. Make it more engaging, clear, and impactful:\n\n\(base)"
        case .expand:
            return "Expand on the following text. Add more detail, examples, and context while maintaining the original tone:\n\n\(base)"
        case .summarize:
            return "Summarize the following text concisely while preserving key points:\n\n\(base)"
        case .simplify:
            return "Simplify the following text. Use clearer language and shorter sentences:\n\n\(base)"
        case .professional:
            return "Rewrite the following text in a professional, formal tone suitable for business communication:\n\n\(base)"
        case .casual:
            return "Rewrite the following text in a casual, friendly tone:\n\n\(base)"
        case .fixGrammar:
            return "Fix any grammar, spelling, and punctuation errors in the following text:\n\n\(base)"
        case .translate:
            return "Translate the following text to [target language]:\n\n\(base)"
        case .continue_:
            return "Continue writing based on the following text. Maintain the same style and tone:\n\n\(base)"
        case .rewrite:
            return "Completely rewrite the following text with the same meaning but different words and structure:\n\n\(base)"
        }
    }
}

// MARK: - Document Manager
class DocumentManager: ObservableObject {
    @Published var documents: [Document] = []
    @Published var currentDocument: Document?
    @Published var isProcessing = false

    private let fileManager = FileManager.default
    private let documentsURL: URL

    init() {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("LocalAISuite", isDirectory: true)
        documentsURL = appDirectory.appendingPathComponent("documents.json")

        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        loadDocuments()
    }

    // MARK: - Document Management
    func createNewDocument() {
        let document = Document()
        documents.insert(document, at: 0)
        currentDocument = document
        saveDocuments()
    }

    func selectDocument(_ document: Document) {
        currentDocument = document
    }

    func updateDocument(_ document: Document) {
        var updated = document
        updated.updatedAt = Date()

        if let index = documents.firstIndex(where: { $0.id == document.id }) {
            documents[index] = updated
        }

        if currentDocument?.id == document.id {
            currentDocument = updated
        }

        saveDocuments()
    }

    func deleteDocument(_ document: Document) {
        documents.removeAll { $0.id == document.id }
        if currentDocument?.id == document.id {
            currentDocument = documents.first
        }
        saveDocuments()
    }

    func toggleFavorite(_ document: Document) {
        if let index = documents.firstIndex(where: { $0.id == document.id }) {
            documents[index].isFavorite.toggle()
            saveDocuments()
        }
    }

    func duplicateDocument(_ document: Document) {
        var duplicate = document
        duplicate.id = UUID().uuidString
        duplicate.title = "\(document.title) (Copy)"
        duplicate.createdAt = Date()
        duplicate.updatedAt = Date()

        documents.insert(duplicate, at: 0)
        saveDocuments()
    }

    // MARK: - AI Actions
    func applyAIAction(_ action: AIDocumentAction,
                       to text: String,
                       context: String = "",
                       using engine: LLMEngine) async throws -> String {
        isProcessing = true
        defer { isProcessing = false }

        let prompt = action.buildPrompt(for: text, context: context)

        var result = ""
        let stream = try await engine.generate(prompt: prompt, parameters: .precise)

        for try await token in stream {
            result += token
        }

        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Export
    func exportDocument(_ document: Document, as format: ExportFormat) -> Data? {
        switch format {
        case .plainText:
            return document.content.data(using: .utf8)

        case .markdown:
            var markdown = "# \(document.title)\n\n"
            markdown += "Created: \(document.createdAt.formatted())\n"
            markdown += "Updated: \(document.updatedAt.formatted())\n\n"
            markdown += "---\n\n"
            markdown += document.content
            return markdown.data(using: .utf8)

        case .html:
            var html = """
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="utf-8">
                <title>\(document.title)</title>
                <style>
                    body { font-family: system-ui; max-width: 800px; margin: 40px auto; padding: 20px; line-height: 1.6; }
                    h1 { color: #333; }
                    .meta { color: #666; font-size: 0.9em; }
                </style>
            </head>
            <body>
                <h1>\(document.title)</h1>
                <div class="meta">
                    <p>Created: \(document.createdAt.formatted())</p>
                    <p>Updated: \(document.updatedAt.formatted())</p>
                </div>
                <hr>
                <div>\(document.content.replacingOccurrences(of: "\n", with: "<br>"))</div>
            </body>
            </html>
            """
            return html.data(using: .utf8)
        }
    }

    enum ExportFormat: String, CaseIterable {
        case plainText = "Plain Text"
        case markdown = "Markdown"
        case html = "HTML"

        var fileExtension: String {
            switch self {
            case .plainText: return "txt"
            case .markdown: return "md"
            case .html: return "html"
            }
        }
    }

    // MARK: - Search
    func searchDocuments(query: String) -> [Document] {
        guard !query.isEmpty else { return documents }

        return documents.filter { doc in
            doc.title.localizedCaseInsensitiveContains(query) ||
            doc.content.localizedCaseInsensitiveContains(query) ||
            doc.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    // MARK: - Persistence
    private func loadDocuments() {
        guard let data = try? Data(contentsOf: documentsURL),
              let loaded = try? JSONDecoder().decode([Document].self, from: data) else {
            return
        }

        documents = loaded.sorted { $0.updatedAt > $1.updatedAt }
        currentDocument = documents.first
    }

    private func saveDocuments() {
        documents.sort { $0.updatedAt > $1.updatedAt }
        let data = try? JSONEncoder().encode(documents)
        try? data?.write(to: documentsURL)
    }
}
