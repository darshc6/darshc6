//
//  ChatView.swift
//  LocalAISuite
//
//  Beautiful chat interface with conversation management
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var chatManager: ChatManager
    @EnvironmentObject var modelManager: ModelManager
    @State private var inputText = ""
    @State private var showConversationList = false
    @State private var showModelPicker = false
    @FocusState private var isInputFocused: Bool

    var body: some View {
        NavigationView {
            conversationListView

            mainChatView
        }
        .navigationViewStyle(.columns)
    }

    // MARK: - Conversation List
    private var conversationListView: some View {
        List {
            Section {
                Button(action: { chatManager.createNewConversation() }) {
                    Label("New Chat", systemImage: "plus.message.fill")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
            }

            Section("Conversations") {
                ForEach(chatManager.conversations) { conversation in
                    ConversationRow(conversation: conversation)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            chatManager.selectConversation(conversation)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                chatManager.deleteConversation(conversation)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                chatManager.togglePin(conversation)
                            } label: {
                                Label(conversation.isPinned ? "Unpin" : "Pin",
                                      systemImage: conversation.isPinned ? "pin.slash" : "pin")
                            }
                            .tint(.orange)
                        }
                }
            }
        }
        .navigationTitle("Chats")
        .listStyle(.sidebar)
    }

    // MARK: - Main Chat View
    private var mainChatView: some View {
        VStack(spacing: 0) {
            // Header
            chatHeader

            Divider()

            // Messages
            if let conversation = chatManager.currentConversation {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(conversation.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            // Streaming message
                            if chatManager.isGenerating && !chatManager.streamingMessage.isEmpty {
                                MessageBubble(
                                    message: Message(role: .assistant, content: chatManager.streamingMessage)
                                )
                                .id("streaming")
                            }
                        }
                        .padding()
                    }
                    .onChange(of: conversation.messages.count) { _ in
                        if let lastMessage = conversation.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: chatManager.streamingMessage) { _ in
                        withAnimation {
                            proxy.scrollTo("streaming", anchor: .bottom)
                        }
                    }
                }
            } else {
                emptyStateView
            }

            Divider()

            // Input
            chatInputView
        }
        .navigationTitle(chatManager.currentConversation?.title ?? "Chat")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showModelPicker) {
            ModelPickerSheet()
        }
    }

    // MARK: - Header
    private var chatHeader: some View {
        HStack {
            if let model = modelManager.currentModel {
                Button(action: { showModelPicker = true }) {
                    HStack(spacing: 6) {
                        Image(systemName: "cpu")
                            .foregroundColor(.secondary)
                        Text(model.source.name)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        Image(systemName: "chevron.down")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.secondary.opacity(0.1))
                    .cornerRadius(8)
                }
            } else {
                Button(action: { showModelPicker = true }) {
                    Label("Select Model", systemImage: "exclamationmark.triangle.fill")
                        .font(.subheadline)
                        .foregroundColor(.orange)
                }
            }

            Spacer()

            if chatManager.isGenerating {
                Button(action: { chatManager.stopGeneration(engine: modelManager.llmEngine) }) {
                    HStack(spacing: 4) {
                        Image(systemName: "stop.circle.fill")
                        Text("Stop")
                    }
                    .font(.subheadline)
                    .foregroundColor(.red)
                }
            }

            Menu {
                Button(action: { Task { await chatManager.regenerateLastResponse(using: modelManager.llmEngine) } }) {
                    Label("Regenerate", systemImage: "arrow.clockwise")
                }
                .disabled(chatManager.currentConversation?.messages.last?.role != .assistant)

                Button(action: { shareConversation() }) {
                    Label("Export Chat", systemImage: "square.and.arrow.up")
                }

                Divider()

                Button(role: .destructive, action: { chatManager.clearAllConversations() }) {
                    Label("Clear All Chats", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
            }
        }
        .padding()
    }

    // MARK: - Input View
    private var chatInputView: some View {
        HStack(alignment: .bottom, spacing: 12) {
            TextField("Message", text: $inputText, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(1...6)
                .focused($isInputFocused)
                .onSubmit {
                    sendMessage()
                }

            Button(action: sendMessage) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundColor(inputText.isEmpty ? .gray : .blue)
            }
            .disabled(inputText.isEmpty || chatManager.isGenerating || modelManager.currentModel == nil)
        }
        .padding()
        .background(Color(uiColor: .systemBackground))
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "message.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("Start a New Conversation")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Your chats are private and run entirely on your device")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: { chatManager.createNewConversation() }) {
                Label("New Chat", systemImage: "plus.message")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }

    // MARK: - Actions
    private func sendMessage() {
        guard !inputText.isEmpty else { return }

        let message = inputText
        inputText = ""

        Task {
            await chatManager.sendMessage(message, using: modelManager.llmEngine)
        }
    }

    private func shareConversation() {
        guard let conversation = chatManager.currentConversation else { return }
        let export = chatManager.exportConversation(conversation)

        let activityVC = UIActivityViewController(activityItems: [export], applicationActivities: nil)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

// MARK: - Conversation Row
struct ConversationRow: View {
    let conversation: Conversation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(conversation.title)
                    .font(.headline)
                    .lineLimit(1)

                if conversation.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }

            if let lastMessage = conversation.messages.last {
                Text(lastMessage.content)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            Text(conversation.updatedAt.formatted(.relative(presentation: .named)))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if message.role == .assistant {
                avatar
            }

            Spacer(minLength: 0)
                .frame(maxWidth: message.role == .user ? .infinity : 0)

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 6) {
                Text(message.content)
                    .font(.body)
                    .padding(12)
                    .background(message.role == .user ? Color.blue : Color.secondary.opacity(0.2))
                    .foregroundColor(message.role == .user ? .white : .primary)
                    .cornerRadius(16)

                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Spacer(minLength: 0)
                .frame(maxWidth: message.role == .assistant ? .infinity : 0)

            if message.role == .user {
                avatar
            }
        }
    }

    private var avatar: some View {
        Image(systemName: message.role == .user ? "person.circle.fill" : "cpu.fill")
            .font(.title2)
            .foregroundColor(message.role == .user ? .blue : .purple)
            .frame(width: 36, height: 36)
    }
}

// MARK: - Model Picker Sheet
struct ModelPickerSheet: View {
    @EnvironmentObject var modelManager: ModelManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                if !modelManager.downloadedModels.isEmpty {
                    Section("Downloaded Models") {
                        ForEach(modelManager.downloadedModels) { model in
                            Button(action: {
                                Task {
                                    try? await modelManager.loadModel(model)
                                    dismiss()
                                }
                            }) {
                                ModelRow(model: model, isSelected: modelManager.currentModel?.id == model.id)
                            }
                        }
                    }
                }

                Section("Available Models") {
                    ForEach(ModelSource.recommended) { source in
                        AvailableModelRow(source: source)
                    }
                }
            }
            .navigationTitle("Models")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ModelRow: View {
    let model: DownloadedModel
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(model.source.name)
                    .font(.headline)
                Text(model.source.formattedSize)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
    }
}

struct AvailableModelRow: View {
    @EnvironmentObject var modelManager: ModelManager
    let source: ModelSource

    var isDownloaded: Bool {
        modelManager.downloadedModels.contains { $0.source.id == source.id }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(source.name)
                .font(.headline)

            Text(source.description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Label(source.formattedSize, systemImage: "arrow.down.circle")
                    .font(.caption)
                Spacer()

                if isDownloaded {
                    Text("Downloaded")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Button("Download") {
                        modelManager.downloadModel(source)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
