//
//  OnboardingView.swift
//  LocalAISuite
//
//  Beautiful onboarding experience
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var modelManager: ModelManager
    @State private var currentPage = 0
    @State private var selectedModel: ModelSource?

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.6),
                    Color.purple.opacity(0.6)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            TabView(selection: $currentPage) {
                // Page 1: Welcome
                welcomePage
                    .tag(0)

                // Page 2: Features
                featuresPage
                    .tag(1)

                // Page 3: Privacy
                privacyPage
                    .tag(2)

                // Page 4: Model Selection
                modelSelectionPage
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
        }
    }

    // MARK: - Welcome Page
    private var welcomePage: some View {
        VStack(spacing: 30) {
            Spacer()

            // App Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 120, height: 120)

                Image(systemName: "brain.head.profile")
                    .font(.system(size: 60))
                    .foregroundColor(.white)
            }

            VStack(spacing: 12) {
                Text("Welcome to")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.9))

                Text("Local AI Suite")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.white)

                Text("Enterprise-grade AI tools that run entirely on your device")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            Button(action: { withAnimation { currentPage = 1 } }) {
                Text("Get Started")
                    .font(.headline)
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 50)
        }
    }

    // MARK: - Features Page
    private var featuresPage: some View {
        VStack(spacing: 40) {
            Text("Powerful Features")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 80)

            VStack(spacing: 30) {
                FeatureCard(
                    icon: "message.fill",
                    title: "Intelligent Chat",
                    description: "Conversational AI with persistent memory"
                )

                FeatureCard(
                    icon: "doc.text.fill",
                    title: "Document Editing",
                    description: "AI-powered writing and editing tools"
                )

                FeatureCard(
                    icon: "envelope.fill",
                    title: "Email Drafting",
                    description: "Professional email templates and generation"
                )

                FeatureCard(
                    icon: "bolt.fill",
                    title: "Lightning Fast",
                    description: "Optimized for performance and efficiency"
                )
            }
            .padding(.horizontal, 30)

            Spacer()

            navigationButtons
        }
    }

    // MARK: - Privacy Page
    private var privacyPage: some View {
        VStack(spacing: 40) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
                .padding(.top, 80)

            VStack(spacing: 20) {
                Text("Privacy First")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)

                VStack(spacing: 24) {
                    PrivacyFeature(
                        icon: "internaldrive",
                        title: "100% Local",
                        description: "All AI processing happens on your device"
                    )

                    PrivacyFeature(
                        icon: "network.slash",
                        title: "No Cloud Required",
                        description: "Works completely offline"
                    )

                    PrivacyFeature(
                        icon: "lock.fill",
                        title: "Encrypted Storage",
                        description: "Your data is encrypted at rest"
                    )

                    PrivacyFeature(
                        icon: "eye.slash.fill",
                        title: "No Tracking",
                        description: "We don't collect any data"
                    )
                }
                .padding(.horizontal, 30)
            }

            Spacer()

            navigationButtons
        }
    }

    // MARK: - Model Selection Page
    private var modelSelectionPage: some View {
        VStack(spacing: 30) {
            VStack(spacing: 12) {
                Text("Choose Your Model")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)

                Text("Download a local AI model to get started")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 60)
            .padding(.horizontal)

            ScrollView {
                VStack(spacing: 16) {
                    ForEach(ModelSource.recommended.prefix(3)) { model in
                        OnboardingModelCard(
                            model: model,
                            isSelected: selectedModel?.id == model.id,
                            isDownloading: modelManager.activeDownloads.contains { $0.model.id == model.id },
                            downloadProgress: modelManager.activeDownloads.first { $0.model.id == model.id }?.progress ?? 0
                        )
                        .onTapGesture {
                            if !modelManager.downloadedModels.contains(where: { $0.source.id == model.id }) {
                                selectedModel = model
                                modelManager.downloadModel(model)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            if modelManager.downloadedModels.isEmpty {
                Button(action: { appState.isOnboarding = false }) {
                    Text("Skip for Now")
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.bottom, 40)
            } else {
                Button(action: { completeOnboarding() }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 50)
            }
        }
    }

    // MARK: - Components
    private var navigationButtons: some View {
        HStack(spacing: 20) {
            if currentPage > 0 {
                Button(action: { withAnimation { currentPage -= 1 } }) {
                    Text("Back")
                        .foregroundColor(.white)
                }
            }

            Spacer()

            Button(action: { withAnimation { currentPage += 1 } }) {
                HStack(spacing: 8) {
                    Text("Next")
                    Image(systemName: "arrow.right")
                }
                .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 50)
    }

    private func completeOnboarding() {
        appState.isOnboarding = false

        // Load the first downloaded model
        if let firstModel = modelManager.downloadedModels.first {
            Task {
                try? await modelManager.loadModel(firstModel)
            }
        }
    }
}

// MARK: - Feature Card
struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.white)
                .frame(width: 50, height: 50)
                .background(Color.white.opacity(0.2))
                .cornerRadius(12)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
    }
}

// MARK: - Privacy Feature
struct PrivacyFeature: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()
        }
    }
}

// MARK: - Onboarding Model Card
struct OnboardingModelCard: View {
    let model: ModelSource
    let isSelected: Bool
    let isDownloading: Bool
    let downloadProgress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.name)
                        .font(.headline)
                        .foregroundColor(.white)

                    HStack {
                        Label(model.formattedSize, systemImage: "internaldrive")
                        Text("•")
                        Label("\(model.recommendedRAM)GB RAM", systemImage: "memorychip")
                    }
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                }

                Spacer()

                if isDownloading {
                    VStack(spacing: 4) {
                        ProgressView(value: downloadProgress)
                            .progressViewStyle(.circular)
                            .tint(.white)
                        Text("\(Int(downloadProgress * 100))%")
                            .font(.caption2)
                            .foregroundColor(.white)
                    }
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }
            }

            Text(model.description)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
                .lineLimit(2)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(isSelected ? 0.3 : 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(isSelected ? 0.6 : 0), lineWidth: 2)
                )
        )
    }
}
