//
//  DocumentsView.swift
//  LocalAISuite
//
//  Document editor with inline AI assistance
//

import SwiftUI

struct DocumentsView: View {
    @StateObject private var documentManager = DocumentManager()
    @EnvironmentObject var modelManager: ModelManager
    @State private var searchText = ""
    @State private var showActionMenu = false
    @State private var selectedText = ""
    @State private var selectedAction: AIDocumentAction?

    var body: some View {
        NavigationView {
            documentListView
            documentEditorView
        }
        .navigationViewStyle(.columns)
    }

    // MARK: - Document List
    private var documentListView: some View {
        List {
            Section {
                Button(action: { documentManager.createNewDocument() }) {
                    Label("New Document", systemImage: "doc.badge.plus")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)
            }

            Section("Documents") {
                ForEach(filteredDocuments) { document in
                    DocumentRow(document: document)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            documentManager.selectDocument(document)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                documentManager.deleteDocument(document)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                documentManager.toggleFavorite(document)
                            } label: {
                                Label(document.isFavorite ? "Unfavorite" : "Favorite",
                                      systemImage: document.isFavorite ? "star.slash" : "star")
                            }
                            .tint(.yellow)
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                documentManager.duplicateDocument(document)
                            } label: {
                                Label("Duplicate", systemImage: "doc.on.doc")
                            }
                            .tint(.blue)
                        }
                }
            }
        }
        .navigationTitle("Documents")
        .searchable(text: $searchText, prompt: "Search documents")
        .listStyle(.sidebar)
    }

    // MARK: - Document Editor
    private var documentEditorView: some View {
        Group {
            if let document = documentManager.currentDocument {
                VStack(spacing: 0) {
                    // Toolbar
                    editorToolbar(for: document)

                    Divider()

                    // Title
                    TextField("Title", text: binding(for: document, keyPath: \.title))
                        .font(.title2)
                        .fontWeight(.bold)
                        .padding()
                        .background(Color(uiColor: .systemBackground))

                    Divider()

                    // Editor
                    TextEditor(text: binding(for: document, keyPath: \.content))
                        .font(.body)
                        .padding()
                        .scrollContentBackground(.hidden)
                        .background(Color(uiColor: .systemGroupedBackground))

                    // Stats Bar
                    statsBar(for: document)
                }
            } else {
                emptyEditorView
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedAction) { action in
            AIActionSheet(
                action: action,
                selectedText: selectedText,
                documentManager: documentManager,
                modelManager: modelManager
            )
        }
    }

    // MARK: - Toolbar
    private func editorToolbar(for document: Document) -> some View {
        HStack {
            // AI Actions Menu
            Menu {
                ForEach(AIDocumentAction.allCases, id: \.self) { action in
                    Button(action: {
                        selectedText = getSelectedText(from: document.content)
                        selectedAction = action
                    }) {
                        Label(action.rawValue, systemImage: action.icon)
                    }
                }
            } label: {
                Label("AI Tools", systemImage: "wand.and.stars")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
            .disabled(modelManager.currentModel == nil)

            Spacer()

            // Export Menu
            Menu {
                ForEach(DocumentManager.ExportFormat.allCases, id: \.self) { format in
                    Button(action: { exportDocument(document, as: format) }) {
                        Label(format.rawValue, systemImage: "square.and.arrow.up")
                    }
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }

            // More Options
            Menu {
                Button(action: { documentManager.duplicateDocument(document) }) {
                    Label("Duplicate", systemImage: "doc.on.doc")
                }

                Button(action: { documentManager.toggleFavorite(document) }) {
                    Label(document.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                          systemImage: document.isFavorite ? "star.slash" : "star")
                }

                Divider()

                Button(role: .destructive, action: { documentManager.deleteDocument(document) }) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
        .padding()
    }

    // MARK: - Stats Bar
    private func statsBar(for document: Document) -> some View {
        HStack {
            Label("\(document.wordCount) words", systemImage: "text.word.spacing")
            Spacer()
            Text("Updated \(document.updatedAt.formatted(.relative(presentation: .named)))")
        }
        .font(.caption)
        .foregroundColor(.secondary)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(uiColor: .systemBackground))
    }

    // MARK: - Empty State
    private var emptyEditorView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Document Selected")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Select a document or create a new one to start writing")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: { documentManager.createNewDocument() }) {
                Label("New Document", systemImage: "doc.badge.plus")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }

    // MARK: - Helpers
    private var filteredDocuments: [Document] {
        if searchText.isEmpty {
            return documentManager.documents
        }
        return documentManager.searchDocuments(query: searchText)
    }

    private func binding<T>(for document: Document, keyPath: WritableKeyPath<Document, T>) -> Binding<T> {
        Binding(
            get: { document[keyPath: keyPath] },
            set: { newValue in
                var updated = document
                updated[keyPath: keyPath] = newValue
                documentManager.updateDocument(updated)
            }
        )
    }

    private func getSelectedText(from content: String) -> String {
        // In a real implementation, this would get the actual selected text
        // For now, return the whole content if selection is not available
        return content
    }

    private func exportDocument(_ document: Document, as format: DocumentManager.ExportFormat) {
        guard let data = documentManager.exportDocument(document, as: format) else { return }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(document.title).\(format.fileExtension)")

        do {
            try data.write(to: tempURL)

            let activityVC = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)

            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first,
               let rootVC = window.rootViewController {
                rootVC.present(activityVC, animated: true)
            }
        } catch {
            print("Export failed: \(error)")
        }
    }
}

// MARK: - Document Row
struct DocumentRow: View {
    let document: Document

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(document.title)
                    .font(.headline)
                    .lineLimit(1)

                if document.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(.yellow)
                }
            }

            Text(document.content.isEmpty ? "Empty document" : document.content)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)

            HStack {
                Text("\(document.wordCount) words")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text("•")
                    .foregroundColor(.secondary)

                Text(document.updatedAt.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - AI Action Sheet
struct AIActionSheet: View {
    let action: AIDocumentAction
    let selectedText: String
    @ObservedObject var documentManager: DocumentManager
    @ObservedObject var modelManager: ModelManager

    @Environment(\.dismiss) var dismiss
    @State private var result = ""
    @State private var isProcessing = false
    @State private var error: String?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Original Text
                GroupBox("Original") {
                    ScrollView {
                        Text(selectedText)
                            .font(.body)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 150)
                }
                .padding()

                Divider()

                // Result
                GroupBox("Result") {
                    if isProcessing {
                        VStack(spacing: 16) {
                            ProgressView()
                            Text("Processing...")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let error = error {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.largeTitle)
                                .foregroundColor(.red)
                            Text(error)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if result.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: action.icon)
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            Text("Tap 'Apply' to process")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            Text(result)
                                .font(.body)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .textSelection(.enabled)
                        }
                    }
                }
                .padding()

                Divider()

                // Actions
                HStack(spacing: 16) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)

                    if !result.isEmpty {
                        Button("Copy") {
                            UIPasteboard.general.string = result
                        }
                        .buttonStyle(.bordered)

                        Button("Replace") {
                            replaceText()
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent)
                    } else {
                        Button("Apply") {
                            applyAction()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isProcessing)
                    }
                }
                .padding()
            }
            .navigationTitle(action.rawValue)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func applyAction() {
        guard let document = documentManager.currentDocument else { return }

        isProcessing = true
        error = nil

        Task {
            do {
                let processed = try await documentManager.applyAIAction(
                    action,
                    to: selectedText,
                    context: document.content,
                    using: modelManager.llmEngine
                )

                await MainActor.run {
                    result = processed
                    isProcessing = false
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    isProcessing = false
                }
            }
        }
    }

    private func replaceText() {
        guard var document = documentManager.currentDocument else { return }
        document.content = document.content.replacingOccurrences(of: selectedText, with: result)
        documentManager.updateDocument(document)
    }
}
