//
//  EmailManager.swift
//  LocalAISuite
//
//  Email drafting and template management
//

import Foundation
import Combine

// MARK: - Email Draft
struct EmailDraft: Identifiable, Codable {
    let id: String
    var subject: String
    var body: String
    var to: String
    var cc: String
    var bcc: String
    let createdAt: Date
    var updatedAt: Date
    var template: EmailTemplate?

    init(id: String = UUID().uuidString,
         subject: String = "",
         body: String = "",
         to: String = "",
         cc: String = "",
         bcc: String = "",
         createdAt: Date = Date(),
         updatedAt: Date = Date(),
         template: EmailTemplate? = nil) {
        self.id = id
        self.subject = subject
        self.body = body
        self.to = to
        self.cc = cc
        self.bcc = bcc
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.template = template
    }
}

// MARK: - Email Template
struct EmailTemplate: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let subject: String
    let body: String
    let category: TemplateCategory

    enum TemplateCategory: String, Codable, CaseIterable {
        case business = "Business"
        case personal = "Personal"
        case marketing = "Marketing"
        case support = "Support"
        case followUp = "Follow Up"
        case custom = "Custom"
    }

    static let predefined: [EmailTemplate] = [
        EmailTemplate(
            id: "meeting-request",
            name: "Meeting Request",
            description: "Request a meeting with someone",
            subject: "Meeting Request - [Topic]",
            body: """
            Hi [Name],

            I hope this email finds you well. I wanted to reach out to schedule a meeting to discuss [topic/project].

            Would you be available for a [duration] meeting sometime next week? I'm flexible with timing and happy to work around your schedule.

            Some potential agenda items:
            - [Item 1]
            - [Item 2]
            - [Item 3]

            Please let me know what works best for you.

            Best regards,
            [Your Name]
            """,
            category: .business
        ),
        EmailTemplate(
            id: "follow-up",
            name: "Follow Up",
            description: "Follow up on a previous conversation",
            subject: "Following Up - [Topic]",
            body: """
            Hi [Name],

            I wanted to follow up on our conversation about [topic] from [date/time].

            [Provide update or ask for status]

            Please let me know if you need any additional information from my side.

            Looking forward to hearing from you.

            Best regards,
            [Your Name]
            """,
            category: .followUp
        ),
        EmailTemplate(
            id: "introduction",
            name: "Introduction",
            description: "Introduce yourself or your company",
            subject: "Introduction - [Your Name/Company]",
            body: """
            Hi [Name],

            My name is [Your Name] and I'm [your role] at [your company]. I came across [your work/profile/company] and was impressed by [specific detail].

            [Explain why you're reaching out and what value you can provide]

            I'd love to connect and explore potential opportunities for collaboration.

            Would you be open to a brief call next week?

            Best regards,
            [Your Name]
            """,
            category: .business
        ),
        EmailTemplate(
            id: "thank-you",
            name: "Thank You",
            description: "Express gratitude",
            subject: "Thank You - [Reason]",
            body: """
            Hi [Name],

            I wanted to take a moment to thank you for [specific action or help].

            [Explain the impact or why it was meaningful]

            I really appreciate your [time/support/guidance], and I look forward to [future interaction].

            Thanks again!

            Best regards,
            [Your Name]
            """,
            category: .personal
        ),
        EmailTemplate(
            id: "job-application",
            name: "Job Application",
            description: "Apply for a job position",
            subject: "Application for [Position] - [Your Name]",
            body: """
            Dear Hiring Manager,

            I am writing to express my interest in the [position] role at [company]. With my background in [field] and [X] years of experience, I believe I would be a strong fit for your team.

            [Brief paragraph about relevant experience and skills]

            [Brief paragraph about why you're interested in the company]

            I have attached my resume for your review. I would welcome the opportunity to discuss how my skills and experience align with your needs.

            Thank you for your consideration.

            Best regards,
            [Your Name]
            [Phone]
            [Email]
            """,
            category: .business
        ),
        EmailTemplate(
            id: "customer-support",
            name: "Customer Support",
            description: "Respond to customer inquiry",
            subject: "Re: [Customer Issue]",
            body: """
            Hi [Customer Name],

            Thank you for reaching out to us about [issue].

            [Provide solution or next steps]

            We apologize for any inconvenience this may have caused. If you have any further questions or concerns, please don't hesitate to contact us.

            We're here to help!

            Best regards,
            [Your Name]
            [Company] Support Team
            """,
            category: .support
        )
    ]
}

// MARK: - Email Action
enum EmailAIAction: String, CaseIterable {
    case draft = "Draft from Scratch"
    case improve = "Improve"
    case shorten = "Make Shorter"
    case lengthen = "Make Longer"
    case formal = "Make Formal"
    case friendly = "Make Friendly"
    case fixGrammar = "Fix Grammar"
    case translate = "Translate"

    var icon: String {
        switch self {
        case .draft: return "square.and.pencil"
        case .improve: return "wand.and.stars"
        case .shorten: return "text.badge.minus"
        case .lengthen: return "text.badge.plus"
        case .formal: return "briefcase.fill"
        case .friendly: return "person.2.fill"
        case .fixGrammar: return "checkmark.circle"
        case .translate: return "globe"
        }
    }

    func buildPrompt(for email: EmailDraft, customInstructions: String = "") -> String {
        let context = """
        Subject: \(email.subject)
        To: \(email.to)

        Body:
        \(email.body)
        """

        switch self {
        case .draft:
            return "Draft a professional email with the following details:\n\n\(customInstructions)\n\nProvide both subject line and body."
        case .improve:
            return "Improve this email while maintaining its core message:\n\n\(context)"
        case .shorten:
            return "Make this email more concise while preserving key information:\n\n\(context)"
        case .lengthen:
            return "Expand this email with more detail and context:\n\n\(context)"
        case .formal:
            return "Rewrite this email in a formal, professional tone:\n\n\(context)"
        case .friendly:
            return "Rewrite this email in a friendly, approachable tone:\n\n\(context)"
        case .fixGrammar:
            return "Fix grammar, spelling, and punctuation errors in this email:\n\n\(context)"
        case .translate:
            return "Translate this email to [target language]:\n\n\(context)"
        }
    }
}

// MARK: - Email Manager
class EmailManager: ObservableObject {
    @Published var drafts: [EmailDraft] = []
    @Published var currentDraft: EmailDraft?
    @Published var templates: [EmailTemplate] = EmailTemplate.predefined
    @Published var isProcessing = false

    private let fileManager = FileManager.default
    private let draftsURL: URL

    init() {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("LocalAISuite", isDirectory: true)
        draftsURL = appDirectory.appendingPathComponent("email_drafts.json")

        try? fileManager.createDirectory(at: appDirectory, withIntermediateDirectories: true)
        loadDrafts()
    }

    // MARK: - Draft Management
    func createNewDraft(from template: EmailTemplate? = nil) {
        let draft = EmailDraft(
            subject: template?.subject ?? "",
            body: template?.body ?? "",
            template: template
        )
        drafts.insert(draft, at: 0)
        currentDraft = draft
        saveDrafts()
    }

    func selectDraft(_ draft: EmailDraft) {
        currentDraft = draft
    }

    func updateDraft(_ draft: EmailDraft) {
        var updated = draft
        updated.updatedAt = Date()

        if let index = drafts.firstIndex(where: { $0.id == draft.id }) {
            drafts[index] = updated
        }

        if currentDraft?.id == draft.id {
            currentDraft = updated
        }

        saveDrafts()
    }

    func deleteDraft(_ draft: EmailDraft) {
        drafts.removeAll { $0.id == draft.id }
        if currentDraft?.id == draft.id {
            currentDraft = drafts.first
        }
        saveDrafts()
    }

    func duplicateDraft(_ draft: EmailDraft) {
        var duplicate = draft
        duplicate.id = UUID().uuidString
        duplicate.createdAt = Date()
        duplicate.updatedAt = Date()

        drafts.insert(duplicate, at: 0)
        saveDrafts()
    }

    // MARK: - AI Actions
    func applyAIAction(_ action: EmailAIAction,
                       to draft: EmailDraft,
                       customInstructions: String = "",
                       using engine: LLMEngine) async throws -> EmailDraft {
        isProcessing = true
        defer { isProcessing = false }

        let prompt = action.buildPrompt(for: draft, customInstructions: customInstructions)

        var result = ""
        let stream = try await engine.generate(prompt: prompt, parameters: .precise)

        for try await token in stream {
            result += token
        }

        // Parse result to extract subject and body
        let lines = result.split(separator: "\n", omittingEmptySubsequences: false)
        var newSubject = draft.subject
        var newBody = ""

        var inBody = false
        for line in lines {
            if line.starts(with: "Subject:") {
                newSubject = String(line.dropFirst(8).trimmingCharacters(in: .whitespaces))
            } else if !line.isEmpty || inBody {
                inBody = true
                newBody += line + "\n"
            }
        }

        var updatedDraft = draft
        if !newSubject.isEmpty {
            updatedDraft.subject = newSubject
        }
        updatedDraft.body = newBody.trimmingCharacters(in: .whitespacesAndNewlines)

        return updatedDraft
    }

    func generateEmailFromPrompt(_ prompt: String, using engine: LLMEngine) async throws -> EmailDraft {
        isProcessing = true
        defer { isProcessing = false }

        let fullPrompt = """
        Generate a professional email based on the following request:

        \(prompt)

        Format your response as:
        Subject: [subject line]

        [email body]
        """

        var result = ""
        let stream = try await engine.generate(prompt: fullPrompt, parameters: .creative)

        for try await token in stream {
            result += token
        }

        // Parse result
        let lines = result.split(separator: "\n", omittingEmptySubsequences: false)
        var subject = ""
        var body = ""
        var inBody = false

        for line in lines {
            if line.starts(with: "Subject:") {
                subject = String(line.dropFirst(8).trimmingCharacters(in: .whitespaces))
            } else if !line.isEmpty || inBody {
                inBody = true
                body += line + "\n"
            }
        }

        return EmailDraft(
            subject: subject,
            body: body.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }

    // MARK: - Persistence
    private func loadDrafts() {
        guard let data = try? Data(contentsOf: draftsURL),
              let loaded = try? JSONDecoder().decode([EmailDraft].self, from: data) else {
            return
        }

        drafts = loaded.sorted { $0.updatedAt > $1.updatedAt }
        currentDraft = drafts.first
    }

    private func saveDrafts() {
        drafts.sort { $0.updatedAt > $1.updatedAt }
        let data = try? JSONEncoder().encode(drafts)
        try? data?.write(to: draftsURL)
    }
}
