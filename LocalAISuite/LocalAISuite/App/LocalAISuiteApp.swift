//
//  LocalAISuiteApp.swift
//  LocalAISuite
//
//  Enterprise-grade local AI suite with document editing, email drafting, and chat
//

import SwiftUI

@main
struct LocalAISuiteApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var modelManager = ModelManager()
    @StateObject private var chatManager = ChatManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(modelManager)
                .environmentObject(chatManager)
                .preferredColorScheme(appState.appearance.colorScheme)
        }
    }
}

// MARK: - App State Management
class AppState: ObservableObject {
    @Published var currentTab: MainTab = .chat
    @Published var appearance: AppearanceSettings = AppearanceSettings()
    @Published var isOnboarding: Bool = true

    enum MainTab: String, CaseIterable {
        case chat = "Chat"
        case documents = "Documents"
        case email = "Email"
        case settings = "Settings"

        var icon: String {
            switch self {
            case .chat: return "message.fill"
            case .documents: return "doc.text.fill"
            case .email: return "envelope.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }
}

struct AppearanceSettings {
    var colorScheme: ColorScheme? = nil
    var accentColor: Color = .blue
    var useDynamicType: Bool = true
}
