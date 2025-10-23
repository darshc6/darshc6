//
//  ChatManager.swift
//  LocalAISuite
//
//  Manages chat conversations with persistent memory
//

import Foundation
import Combine

// MARK: - Message
struct Message: Identifiable, Codable {
    let id: String
    let role: Role
    let content: String
    let timestamp: Date
    var tokens: Int?

    enum Role: String, Codable {
        case user
        case assistant
        case system
    }

    init(id: String = UUID().uuidString, role: Role, content: String, timestamp: Date = Date(), tokens: Int? = nil) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.tokens = tokens
    }
}

// MARK: - Conversation
struct Conversation: Identifiable, Codable {
    let id: String
    var title: String
    var messages: [Message]
    let createdAt: Date
    var updatedAt: Date
    var summary: String?
    var isPinned: Bool

    init(id: String = UUID().uuidString,
         title: String = "New Chat",
         messages: [Message] = [],
         createdAt: Date = Date(),
         updatedAt: Date = Date(),
         summary: String? = nil,
         isPinned: Bool = false) {
        self.id = id
        self.title = title
        self.messages = messages
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.summary = summary
        self.isPinned = isPinned
    }

    var tokenCount: Int {
        messages.compactMap { $0.tokens }.reduce(0, +)
    }

    mutating func addMessage(_ message: Message) {
        messages.append(message)
        updatedAt = Date()

        // Auto-generate title from first user message
        if title == "New Chat", message.role == .user {
            title = generateTitle(from: message.content)
        }
    }

    private func generateTitle(from content: String) -> String {
        let words = content.split(separator: " ").prefix(6)
        let title = words.joined(separator: " ")
        return title.count > 50 ? String(title.prefix(47)) + "..." : title
    }
}

// MARK: - Chat Context (Memory)
struct ChatContext {
    var systemPrompt: String
    var contextWindow: Int
    var memoryStrategy: MemoryStrategy

    enum MemoryStrategy {
        case sliding          // Keep recent messages
        case summarization    // Summarize older messages
        case semantic         // Keep semantically relevant messages
    }

    static let `default` = ChatContext(
        systemPrompt: "You are a helpful AI assistant running locally on the user's device. You are knowledgeable, precise, and respect user privacy. All conversations stay on the device.",
        contextWindow: 4096,
        memoryStrategy: .sliding
    )
}

// MARK: - Chat Manager
class ChatManager: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var currentConversation: Conversation?
    @Published var isGenerating = false
    @Published var streamingMessage = ""

    private let fileManager = FileManager.default
    private let conversationsURL: URL
    private var cancellables = Set<AnyCancellable>()

    var context = ChatContext.default

    init() {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("LocalAISuite", isDirectory: true)
        conversationsURL = appDirectory.appendingPathComponent("conversations.json")

        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        loadConversations()
    }

    // MARK: - Conversation Management
    func createNewConversation() {
        let conversation = Conversation()
        conversations.insert(conversation, at: 0)
        currentConversation = conversation
        saveConversations()
    }

    func selectConversation(_ conversation: Conversation) {
        currentConversation = conversation
    }

    func deleteConversation(_ conversation: Conversation) {
        conversations.removeAll { $0.id == conversation.id }
        if currentConversation?.id == conversation.id {
            currentConversation = conversations.first
        }
        saveConversations()
    }

    func togglePin(_ conversation: Conversation) {
        if let index = conversations.firstIndex(where: { $0.id == conversation.id }) {
            conversations[index].isPinned.toggle()
            sortConversations()
            saveConversations()
        }
    }

    func clearAllConversations() {
        conversations.removeAll()
        currentConversation = nil
        saveConversations()
    }

    // MARK: - Message Handling
    func sendMessage(_ content: String, using engine: LLMEngine) async {
        guard var conversation = currentConversation else {
            createNewConversation()
            guard let newConversation = currentConversation else { return }
            await sendMessage(content, using: engine)
            return
        }

        let userMessage = Message(role: .user, content: content)

        await MainActor.run {
            conversation.addMessage(userMessage)
            updateCurrentConversation(conversation)
            isGenerating = true
            streamingMessage = ""
        }

        do {
            // Build prompt with context
            let prompt = buildPrompt(for: conversation)

            // Generate response
            let stream = try await engine.generate(prompt: prompt, parameters: .default)

            var fullResponse = ""

            for try await token in stream {
                fullResponse += token
                await MainActor.run {
                    streamingMessage = fullResponse
                }
            }

            let assistantMessage = Message(role: .assistant, content: fullResponse)

            await MainActor.run {
                conversation.addMessage(assistantMessage)
                updateCurrentConversation(conversation)
                isGenerating = false
                streamingMessage = ""
                saveConversations()
            }
        } catch {
            await MainActor.run {
                let errorMessage = Message(role: .assistant, content: "Error: \(error.localizedDescription)")
                conversation.addMessage(errorMessage)
                updateCurrentConversation(conversation)
                isGenerating = false
                streamingMessage = ""
            }
        }
    }

    func stopGeneration(engine: LLMEngine) {
        engine.stopGeneration()
        isGenerating = false

        // Save partial response if exists
        if !streamingMessage.isEmpty, var conversation = currentConversation {
            let partialMessage = Message(role: .assistant, content: streamingMessage + " [interrupted]")
            conversation.addMessage(partialMessage)
            updateCurrentConversation(conversation)
            streamingMessage = ""
        }
    }

    func regenerateLastResponse(using engine: LLMEngine) async {
        guard var conversation = currentConversation,
              let lastMessage = conversation.messages.last,
              lastMessage.role == .assistant else {
            return
        }

        // Remove last assistant message
        conversation.messages.removeLast()
        updateCurrentConversation(conversation)

        // Find last user message
        guard let lastUserMessage = conversation.messages.last(where: { $0.role == .user }) else {
            return
        }

        await sendMessage(lastUserMessage.content, using: engine)
    }

    // MARK: - Context Building
    private func buildPrompt(for conversation: Conversation) -> String {
        var prompt = context.systemPrompt + "\n\n"

        // Apply memory strategy
        let relevantMessages = applyMemoryStrategy(to: conversation.messages)

        for message in relevantMessages {
            let roleLabel = message.role == .user ? "User" : "Assistant"
            prompt += "\(roleLabel): \(message.content)\n\n"
        }

        prompt += "Assistant:"
        return prompt
    }

    private func applyMemoryStrategy(to messages: [Message]) -> [Message] {
        switch context.memoryStrategy {
        case .sliding:
            // Keep last N messages that fit in context
            let maxMessages = 20
            return Array(messages.suffix(maxMessages))

        case .summarization:
            // In production, summarize older messages
            return messages

        case .semantic:
            // In production, use embeddings to find relevant messages
            return messages
        }
    }

    // MARK: - Persistence
    private func loadConversations() {
        guard let data = try? Data(contentsOf: conversationsURL),
              let loaded = try? JSONDecoder().decode([Conversation].self, from: data) else {
            return
        }

        conversations = loaded
        sortConversations()
        currentConversation = conversations.first
    }

    private func saveConversations() {
        let data = try? JSONEncoder().encode(conversations)
        try? data?.write(to: conversationsURL)
    }

    private func sortConversations() {
        conversations.sort { lhs, rhs in
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned
            }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    private func updateCurrentConversation(_ conversation: Conversation) {
        if let index = conversations.firstIndex(where: { $0.id == conversation.id }) {
            conversations[index] = conversation
        }
        currentConversation = conversation
    }

    // MARK: - Export
    func exportConversation(_ conversation: Conversation) -> String {
        var export = "# \(conversation.title)\n\n"
        export += "Created: \(conversation.createdAt.formatted())\n\n"
        export += "---\n\n"

        for message in conversation.messages {
            let role = message.role == .user ? "You" : "AI"
            export += "**\(role)** (\(message.timestamp.formatted(date: .omitted, time: .shortened))):\n\n"
            export += message.content + "\n\n"
            export += "---\n\n"
        }

        return export
    }
}
