//
//  EmailView.swift
//  LocalAISuite
//
//  Email drafting interface with AI assistance
//

import SwiftUI

struct EmailView: View {
    @StateObject private var emailManager = EmailManager()
    @EnvironmentObject var modelManager: ModelManager
    @State private var showTemplates = false
    @State private var showQuickDraft = false
    @State private var selectedAction: EmailAIAction?
    @State private var customInstructions = ""

    var body: some View {
        NavigationView {
            draftsListView
            emailEditorView
        }
        .navigationViewStyle(.columns)
        .sheet(isPresented: $showTemplates) {
            TemplatePickerSheet(emailManager: emailManager)
        }
        .sheet(isPresented: $showQuickDraft) {
            QuickDraftSheet(emailManager: emailManager, modelManager: modelManager)
        }
        .sheet(item: $selectedAction) { action in
            EmailActionSheet(
                action: action,
                emailManager: emailManager,
                modelManager: modelManager
            )
        }
    }

    // MARK: - Drafts List
    private var draftsListView: some View {
        List {
            Section {
                Button(action: { emailManager.createNewDraft() }) {
                    Label("New Draft", systemImage: "envelope.badge.fill")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)

                Button(action: { showQuickDraft = true }) {
                    Label("Quick Draft with AI", systemImage: "wand.and.stars")
                        .font(.headline)
                }
                .buttonStyle(.bordered)
                .disabled(modelManager.currentModel == nil)
            }

            Section("Templates") {
                Button(action: { showTemplates = true }) {
                    Label("Browse Templates", systemImage: "doc.text.magnifyingglass")
                }

                ForEach(EmailTemplate.TemplateCategory.allCases, id: \.self) { category in
                    let templates = emailManager.templates.filter { $0.category == category }
                    if !templates.isEmpty {
                        Menu {
                            ForEach(templates) { template in
                                Button(template.name) {
                                    emailManager.createNewDraft(from: template)
                                }
                            }
                        } label: {
                            Label(category.rawValue, systemImage: "folder")
                        }
                    }
                }
            }

            if !emailManager.drafts.isEmpty {
                Section("Drafts") {
                    ForEach(emailManager.drafts) { draft in
                        DraftRow(draft: draft)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                emailManager.selectDraft(draft)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    emailManager.deleteDraft(draft)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    emailManager.duplicateDraft(draft)
                                } label: {
                                    Label("Duplicate", systemImage: "doc.on.doc")
                                }
                                .tint(.blue)
                            }
                    }
                }
            }
        }
        .navigationTitle("Email")
        .listStyle(.sidebar)
    }

    // MARK: - Email Editor
    private var emailEditorView: some View {
        Group {
            if let draft = emailManager.currentDraft {
                VStack(spacing: 0) {
                    // Toolbar
                    editorToolbar

                    Divider()

                    // Email Form
                    ScrollView {
                        VStack(spacing: 0) {
                            // To Field
                            HStack {
                                Text("To:")
                                    .foregroundColor(.secondary)
                                    .frame(width: 60, alignment: .leading)
                                TextField("Recipients", text: binding(for: draft, keyPath: \.to))
                            }
                            .padding()

                            Divider()

                            // CC Field
                            HStack {
                                Text("Cc:")
                                    .foregroundColor(.secondary)
                                    .frame(width: 60, alignment: .leading)
                                TextField("Cc", text: binding(for: draft, keyPath: \.cc))
                            }
                            .padding()

                            Divider()

                            // Subject Field
                            HStack {
                                Text("Subject:")
                                    .foregroundColor(.secondary)
                                    .frame(width: 60, alignment: .leading)
                                TextField("Subject", text: binding(for: draft, keyPath: \.subject))
                                    .fontWeight(.semibold)
                            }
                            .padding()

                            Divider()

                            // Body Editor
                            TextEditor(text: binding(for: draft, keyPath: \.body))
                                .font(.body)
                                .padding()
                                .frame(minHeight: 300)
                        }
                    }
                }
            } else {
                emptyEditorView
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Toolbar
    private var editorToolbar: some View {
        HStack {
            // AI Actions Menu
            Menu {
                ForEach(EmailAIAction.allCases, id: \.self) { action in
                    Button(action: {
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
            .disabled(modelManager.currentModel == nil || emailManager.currentDraft == nil)

            Spacer()

            // Send Button (opens mail client)
            Button(action: { sendEmail() }) {
                Label("Send", systemImage: "paperplane.fill")
                    .font(.subheadline)
            }
            .buttonStyle(.borderedProminent)
            .disabled(emailManager.currentDraft == nil)

            // More Options
            Menu {
                if let draft = emailManager.currentDraft {
                    Button(action: { emailManager.duplicateDraft(draft) }) {
                        Label("Duplicate", systemImage: "doc.on.doc")
                    }

                    Button(action: { copyToClipboard() }) {
                        Label("Copy to Clipboard", systemImage: "doc.on.clipboard")
                    }

                    Divider()

                    Button(role: .destructive, action: { emailManager.deleteDraft(draft) }) {
                        Label("Delete Draft", systemImage: "trash")
                    }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
        .padding()
    }

    // MARK: - Empty State
    private var emptyEditorView: some View {
        VStack(spacing: 20) {
            Image(systemName: "envelope")
                .font(.system(size: 60))
                .foregroundColor(.secondary)

            Text("No Draft Selected")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Create a new draft or select an existing one")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                Button(action: { emailManager.createNewDraft() }) {
                    Label("New Draft", systemImage: "envelope.badge.fill")
                        .font(.headline)
                }
                .buttonStyle(.borderedProminent)

                Button(action: { showQuickDraft = true }) {
                    Label("AI Draft", systemImage: "wand.and.stars")
                        .font(.headline)
                }
                .buttonStyle(.bordered)
                .disabled(modelManager.currentModel == nil)
            }
        }
        .padding()
    }

    // MARK: - Helpers
    private func binding<T>(for draft: EmailDraft, keyPath: WritableKeyPath<EmailDraft, T>) -> Binding<T> {
        Binding(
            get: { draft[keyPath: keyPath] },
            set: { newValue in
                var updated = draft
                updated[keyPath: keyPath] = newValue
                emailManager.updateDraft(updated)
            }
        )
    }

    private func sendEmail() {
        guard let draft = emailManager.currentDraft else { return }

        var components = URLComponents(string: "mailto:\(draft.to)")
        var queryItems: [URLQueryItem] = []

        if !draft.subject.isEmpty {
            queryItems.append(URLQueryItem(name: "subject", value: draft.subject))
        }
        if !draft.body.isEmpty {
            queryItems.append(URLQueryItem(name: "body", value: draft.body))
        }
        if !draft.cc.isEmpty {
            queryItems.append(URLQueryItem(name: "cc", value: draft.cc))
        }

        components?.queryItems = queryItems

        if let url = components?.url {
            UIApplication.shared.open(url)
        }
    }

    private func copyToClipboard() {
        guard let draft = emailManager.currentDraft else { return }

        let text = """
        To: \(draft.to)
        Subject: \(draft.subject)

        \(draft.body)
        """

        UIPasteboard.general.string = text
    }
}

// MARK: - Draft Row
struct DraftRow: View {
    let draft: EmailDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(draft.subject.isEmpty ? "No Subject" : draft.subject)
                .font(.headline)
                .lineLimit(1)

            if !draft.to.isEmpty {
                Text("To: \(draft.to)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }

            if !draft.body.isEmpty {
                Text(draft.body)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            Text(draft.updatedAt.formatted(.relative(presentation: .named)))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Template Picker Sheet
struct TemplatePickerSheet: View {
    @ObservedObject var emailManager: EmailManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(EmailTemplate.TemplateCategory.allCases, id: \.self) { category in
                    let templates = emailManager.templates.filter { $0.category == category }
                    if !templates.isEmpty {
                        Section(category.rawValue) {
                            ForEach(templates) { template in
                                Button(action: {
                                    emailManager.createNewDraft(from: template)
                                    dismiss()
                                }) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(template.name)
                                            .font(.headline)
                                        Text(template.description)
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Email Templates")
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

// MARK: - Quick Draft Sheet
struct QuickDraftSheet: View {
    @ObservedObject var emailManager: EmailManager
    @ObservedObject var modelManager: ModelManager
    @Environment(\.dismiss) var dismiss

    @State private var prompt = ""
    @State private var isGenerating = false
    @State private var error: String?

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Describe the email you want to write")
                    .font(.headline)

                TextEditor(text: $prompt)
                    .frame(height: 200)
                    .padding(8)
                    .background(Color(uiColor: .systemGray6))
                    .cornerRadius(8)

                if let error = error {
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.red)
                }

                Button(action: { generateEmail() }) {
                    if isGenerating {
                        ProgressView()
                            .progressViewStyle(.circular)
                    } else {
                        Label("Generate Email", systemImage: "wand.and.stars")
                            .font(.headline)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(prompt.isEmpty || isGenerating)

                Spacer()
            }
            .padding()
            .navigationTitle("Quick Draft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func generateEmail() {
        isGenerating = true
        error = nil

        Task {
            do {
                let draft = try await emailManager.generateEmailFromPrompt(prompt, using: modelManager.llmEngine)

                await MainActor.run {
                    emailManager.drafts.insert(draft, at: 0)
                    emailManager.currentDraft = draft
                    emailManager.saveDrafts()
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    self.error = error.localizedDescription
                    isGenerating = false
                }
            }
        }
    }
}

// MARK: - Email Action Sheet
struct EmailActionSheet: View {
    let action: EmailAIAction
    @ObservedObject var emailManager: EmailManager
    @ObservedObject var modelManager: ModelManager

    @Environment(\.dismiss) var dismiss
    @State private var result: EmailDraft?
    @State private var isProcessing = false
    @State private var error: String?
    @State private var customInstructions = ""

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if action == .draft || action == .translate {
                    GroupBox("Instructions") {
                        TextField(
                            action == .translate ? "Target language" : "Additional instructions",
                            text: $customInstructions,
                            axis: .vertical
                        )
                        .lineLimit(3...6)
                    }
                }

                if isProcessing {
                    VStack(spacing: 16) {
                        ProgressView()
                        Text("Processing...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else if let error = error {
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.red)
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else if let result = result {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            GroupBox("Subject") {
                                Text(result.subject)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }

                            GroupBox("Body") {
                                Text(result.body)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: action.icon)
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Tap 'Apply' to process")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                }

                // Actions
                HStack(spacing: 16) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)

                    if let result = result {
                        Button("Use This") {
                            emailManager.updateDraft(result)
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
            .padding()
            .navigationTitle(action.rawValue)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func applyAction() {
        guard let draft = emailManager.currentDraft else { return }

        isProcessing = true
        error = nil

        Task {
            do {
                let processed = try await emailManager.applyAIAction(
                    action,
                    to: draft,
                    customInstructions: customInstructions,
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
}
