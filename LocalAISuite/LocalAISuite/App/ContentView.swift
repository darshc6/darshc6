//
//  ContentView.swift
//  LocalAISuite
//
//  Main navigation and layout
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var modelManager: ModelManager

    var body: some View {
        if appState.isOnboarding && !modelManager.hasModels {
            OnboardingView()
        } else {
            MainTabView()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView(selection: $appState.currentTab) {
            ChatView()
                .tabItem {
                    Label(AppState.MainTab.chat.rawValue,
                          systemImage: AppState.MainTab.chat.icon)
                }
                .tag(AppState.MainTab.chat)

            DocumentsView()
                .tabItem {
                    Label(AppState.MainTab.documents.rawValue,
                          systemImage: AppState.MainTab.documents.icon)
                }
                .tag(AppState.MainTab.documents)

            EmailView()
                .tabItem {
                    Label(AppState.MainTab.email.rawValue,
                          systemImage: AppState.MainTab.email.icon)
                }
                .tag(AppState.MainTab.email)

            SettingsView()
                .tabItem {
                    Label(AppState.MainTab.settings.rawValue,
                          systemImage: AppState.MainTab.settings.icon)
                }
                .tag(AppState.MainTab.settings)
        }
        .tint(appState.appearance.accentColor)
    }
}
