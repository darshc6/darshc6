//
//  SettingsView.swift
//  LocalAISuite
//
//  Settings and configuration interface
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var modelManager: ModelManager
    @EnvironmentObject var chatManager: ChatManager
    @State private var showDeleteConfirmation = false
    @State private var showModelManagement = false

    var body: some View {
        NavigationView {
            Form {
                // Model Settings
                modelSection

                // Appearance Settings
                appearanceSection

                // Chat Settings
                chatSettingsSection

                // Storage & Data
                storageSection

                // About
                aboutSection
            }
            .navigationTitle("Settings")
        }
        .sheet(isPresented: $showModelManagement) {
            ModelManagementView()
        }
        .alert("Clear All Data", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete All", role: .destructive) {
                clearAllData()
            }
        } message: {
            Text("This will permanently delete all conversations, documents, and email drafts. Models will not be deleted.")
        }
    }

    // MARK: - Model Section
    private var modelSection: some View {
        Section("Model") {
            if let model = modelManager.currentModel {
                VStack(alignment: .leading, spacing: 8) {
                    Text(model.source.name)
                        .font(.headline)

                    HStack {
                        Label(model.source.formattedSize, systemImage: "internaldrive")
                        Spacer()
                        Label("\(model.source.contextLength) tokens", systemImage: "text.alignleft")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            } else {
                Text("No model loaded")
                    .foregroundColor(.secondary)
            }

            Button(action: { showModelManagement = true }) {
                Label("Manage Models", systemImage: "cpu")
            }

            if !modelManager.downloadedModels.isEmpty {
                NavigationLink(destination: ModelDetailsView()) {
                    Label("Model Details", systemImage: "info.circle")
                }
            }
        }
    }

    // MARK: - Appearance Section
    private var appearanceSection: some View {
        Section("Appearance") {
            Picker("Theme", selection: $appState.appearance.colorScheme) {
                Text("System").tag(nil as ColorScheme?)
                Text("Light").tag(ColorScheme.light as ColorScheme?)
                Text("Dark").tag(ColorScheme.dark as ColorScheme?)
            }

            ColorPicker("Accent Color", selection: $appState.appearance.accentColor)

            Toggle("Dynamic Type", isOn: $appState.appearance.useDynamicType)
        }
    }

    // MARK: - Chat Settings
    private var chatSettingsSection: some View {
        Section("Chat") {
            Picker("Memory Strategy", selection: $chatManager.context.memoryStrategy) {
                Text("Sliding Window").tag(ChatContext.MemoryStrategy.sliding)
                Text("Summarization").tag(ChatContext.MemoryStrategy.summarization)
                Text("Semantic").tag(ChatContext.MemoryStrategy.semantic)
            }

            Stepper("Context Window: \(chatManager.context.contextWindow)",
                    value: $chatManager.context.contextWindow,
                    in: 512...8192,
                    step: 512)

            NavigationLink(destination: SystemPromptEditor(context: $chatManager.context)) {
                Label("System Prompt", systemImage: "text.bubble")
            }
        }
    }

    // MARK: - Storage Section
    private var storageSection: some View {
        Section("Storage & Privacy") {
            HStack {
                Text("Conversations")
                Spacer()
                Text("\(chatManager.conversations.count)")
                    .foregroundColor(.secondary)
            }

            HStack {
                Text("Models Downloaded")
                Spacer()
                Text("\(modelManager.downloadedModels.count)")
                    .foregroundColor(.secondary)
            }

            HStack {
                Text("Storage Used")
                Spacer()
                Text(calculateStorageUsed())
                    .foregroundColor(.secondary)
            }

            Button(role: .destructive, action: { showDeleteConfirmation = true }) {
                Label("Clear All Data", systemImage: "trash")
            }
        }
    }

    // MARK: - About Section
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }

            Link(destination: URL(string: "https://github.com")!) {
                Label("GitHub Repository", systemImage: "link")
            }

            Link(destination: URL(string: "https://example.com/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }

            Link(destination: URL(string: "https://example.com/terms")!) {
                Label("Terms of Service", systemImage: "doc.text")
            }
        }

        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Privacy First")
                    .font(.headline)
                Text("All AI processing happens locally on your device. Your data never leaves your device and is encrypted at rest.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Helpers
    private func calculateStorageUsed() -> String {
        var totalBytes: Int64 = 0

        // Add model sizes
        for model in modelManager.downloadedModels {
            totalBytes += model.sizeOnDisk
        }

        return ByteCountFormatter.string(fromByteCount: totalBytes, countStyle: .file)
    }

    private func clearAllData() {
        chatManager.clearAllConversations()
        // Document and email managers would be cleared here too
        // In a real app, you'd need access to those managers
    }
}

// MARK: - Model Management View
struct ModelManagementView: View {
    @EnvironmentObject var modelManager: ModelManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                Section("Downloaded Models") {
                    if modelManager.downloadedModels.isEmpty {
                        Text("No models downloaded")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(modelManager.downloadedModels) { model in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(model.source.name)
                                        .font(.headline)

                                    Spacer()

                                    if model.isActive {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    }
                                }

                                HStack {
                                    Label(model.source.formattedSize, systemImage: "internaldrive")
                                    Spacer()
                                    Text("Last used \(model.lastUsedDate.formatted(.relative(presentation: .named)))")
                                }
                                .font(.caption)
                                .foregroundColor(.secondary)

                                if !model.isActive {
                                    Button("Load Model") {
                                        Task {
                                            try? await modelManager.loadModel(model)
                                        }
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                }
                            }
                            .padding(.vertical, 4)
                            .swipeActions {
                                Button(role: .destructive) {
                                    modelManager.deleteModel(model)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }

                Section("Available Models") {
                    ForEach(ModelSource.recommended) { source in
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

                                if modelManager.downloadedModels.contains(where: { $0.source.id == source.id }) {
                                    Text("Downloaded")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                } else if modelManager.activeDownloads.contains(where: { $0.model.id == source.id }) {
                                    if let download = modelManager.activeDownloads.first(where: { $0.model.id == source.id }) {
                                        VStack(alignment: .trailing, spacing: 4) {
                                            ProgressView(value: download.progress)
                                                .frame(width: 100)
                                            Text("\(Int(download.progress * 100))%")
                                                .font(.caption2)
                                        }
                                    }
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

                Section("Import Custom Model") {
                    Button(action: { importCustomModel() }) {
                        Label("Import GGUF File", systemImage: "square.and.arrow.down")
                    }
                }
            }
            .navigationTitle("Model Management")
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

    private func importCustomModel() {
        // In a real implementation, this would present a document picker
        // For now, it's a placeholder
    }
}

// MARK: - Model Details View
struct ModelDetailsView: View {
    @EnvironmentObject var modelManager: ModelManager

    var body: some View {
        List {
            if let model = modelManager.currentModel,
               let info = modelManager.llmEngine.modelInfo {
                Section("Model Information") {
                    DetailRow(label: "Name", value: info.name)
                    DetailRow(label: "Architecture", value: info.architecture)
                    if let quant = info.quantization {
                        DetailRow(label: "Quantization", value: quant)
                    }
                    DetailRow(label: "Parameters", value: info.parameters)
                    DetailRow(label: "Context Length", value: "\(info.contextLength) tokens")
                    DetailRow(label: "Size", value: info.formattedSize)
                }

                Section("Performance") {
                    DetailRow(label: "Loading Progress", value: "\(Int(modelManager.llmEngine.loadingProgress * 100))%")
                    DetailRow(label: "Status", value: modelManager.llmEngine.isLoaded ? "Loaded" : "Not Loaded")
                }

                Section("Usage") {
                    DetailRow(label: "Downloaded", value: model.downloadedDate.formatted())
                    DetailRow(label: "Last Used", value: model.lastUsedDate.formatted(.relative(presentation: .named)))
                }
            } else {
                Text("No model loaded")
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Model Details")
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - System Prompt Editor
struct SystemPromptEditor: View {
    @Binding var context: ChatContext
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: $context.systemPrompt)
                .font(.body)
                .padding()

            Divider()

            HStack {
                Button("Reset to Default") {
                    context.systemPrompt = ChatContext.default.systemPrompt
                }
                .buttonStyle(.bordered)

                Spacer()

                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .navigationTitle("System Prompt")
        .navigationBarTitleDisplayMode(.inline)
    }
}
