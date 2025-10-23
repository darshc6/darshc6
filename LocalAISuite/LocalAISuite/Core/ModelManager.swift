//
//  ModelManager.swift
//  LocalAISuite
//
//  Manages model downloads, storage, and lifecycle
//

import Foundation
import Combine

// MARK: - Model Source
struct ModelSource: Identifiable, Codable {
    let id: String
    let name: String
    let huggingFaceRepo: String
    let filename: String
    let description: String
    let size: Int64
    let quantization: String
    let recommendedRAM: Int
    let contextLength: Int

    var downloadURL: URL {
        URL(string: "https://huggingface.co/\(huggingFaceRepo)/resolve/main/\(filename)")!
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }

    static let recommended: [ModelSource] = [
        ModelSource(
            id: "llama-2-7b-chat-q4",
            name: "Llama 2 7B Chat (Q4)",
            huggingFaceRepo: "TheBloke/Llama-2-7B-Chat-GGUF",
            filename: "llama-2-7b-chat.Q4_K_M.gguf",
            description: "Fast and efficient 7B model, great for general chat and tasks",
            size: 4_368_438_304,
            quantization: "Q4_K_M",
            recommendedRAM: 6,
            contextLength: 4096
        ),
        ModelSource(
            id: "mistral-7b-instruct-q5",
            name: "Mistral 7B Instruct (Q5)",
            huggingFaceRepo: "TheBloke/Mistral-7B-Instruct-v0.2-GGUF",
            filename: "mistral-7b-instruct-v0.2.Q5_K_M.gguf",
            description: "Excellent instruction following and reasoning capabilities",
            size: 5_336_776_768,
            quantization: "Q5_K_M",
            recommendedRAM: 8,
            contextLength: 8192
        ),
        ModelSource(
            id: "phi-2-q4",
            name: "Phi-2 (Q4)",
            huggingFaceRepo: "TheBloke/phi-2-GGUF",
            filename: "phi-2.Q4_K_M.gguf",
            description: "Compact but powerful 2.7B model, very fast",
            size: 1_604_792_384,
            quantization: "Q4_K_M",
            recommendedRAM: 4,
            contextLength: 2048
        ),
        ModelSource(
            id: "neural-chat-7b-q4",
            name: "Neural Chat 7B (Q4)",
            huggingFaceRepo: "TheBloke/neural-chat-7B-v3-1-GGUF",
            filename: "neural-chat-7b-v3-1.Q4_K_M.gguf",
            description: "Optimized for conversational AI and chat",
            size: 4_368_438_304,
            quantization: "Q4_K_M",
            recommendedRAM: 6,
            contextLength: 4096
        )
    ]
}

// MARK: - Downloaded Model
struct DownloadedModel: Identifiable, Codable {
    let id: String
    let source: ModelSource
    let localURL: URL
    let downloadedDate: Date
    var lastUsedDate: Date
    var isActive: Bool

    var sizeOnDisk: Int64 {
        (try? FileManager.default.attributesOfItem(atPath: localURL.path)[.size] as? Int64) ?? 0
    }
}

// MARK: - Download Task
class ModelDownloadTask: ObservableObject, Identifiable {
    let id = UUID()
    let model: ModelSource
    @Published var progress: Double = 0.0
    @Published var status: DownloadStatus = .waiting
    @Published var downloadedBytes: Int64 = 0
    @Published var totalBytes: Int64 = 0
    @Published var error: Error?

    var urlSessionTask: URLSessionDownloadTask?

    enum DownloadStatus {
        case waiting
        case downloading
        case paused
        case completed
        case failed
        case cancelled
    }

    init(model: ModelSource) {
        self.model = model
        self.totalBytes = model.size
    }

    var speedDescription: String {
        guard downloadedBytes > 0, progress > 0 else { return "Calculating..." }
        let bytesPerSecond = Double(downloadedBytes) / (progress * 100)
        return ByteCountFormatter.string(fromByteCount: Int64(bytesPerSecond), countStyle: .file) + "/s"
    }
}

// MARK: - Model Manager
class ModelManager: NSObject, ObservableObject {
    @Published var downloadedModels: [DownloadedModel] = []
    @Published var activeDownloads: [ModelDownloadTask] = []
    @Published var currentModel: DownloadedModel?

    let llmEngine = LLMEngine()

    private var urlSession: URLSession!
    private let fileManager = FileManager.default
    private let modelsDirectory: URL
    private let metadataURL: URL

    var hasModels: Bool {
        !downloadedModels.isEmpty
    }

    override init() {
        // Set up directories
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appDirectory = appSupport.appendingPathComponent("LocalAISuite", isDirectory: true)

        modelsDirectory = appDirectory.appendingPathComponent("Models", isDirectory: true)
        metadataURL = appDirectory.appendingPathComponent("models.json")

        super.init()

        // Create directories
        try? fileManager.createDirectory(at: modelsDirectory, withIntermediateDirectories: true)

        // Configure URLSession
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 300
        config.timeoutIntervalForResource = 86400 // 24 hours
        urlSession = URLSession(configuration: config, delegate: self, delegateQueue: nil)

        // Load metadata
        loadMetadata()
    }

    // MARK: - Model Downloads
    func downloadModel(_ source: ModelSource) {
        // Check if already downloaded
        if downloadedModels.contains(where: { $0.source.id == source.id }) {
            return
        }

        // Check if already downloading
        if activeDownloads.contains(where: { $0.model.id == source.id }) {
            return
        }

        let downloadTask = ModelDownloadTask(model: source)
        activeDownloads.append(downloadTask)

        let request = URLRequest(url: source.downloadURL)
        let urlTask = urlSession.downloadTask(with: request)
        downloadTask.urlSessionTask = urlTask
        downloadTask.status = .downloading

        urlTask.resume()
    }

    func pauseDownload(_ task: ModelDownloadTask) {
        task.urlSessionTask?.cancel()
        task.status = .paused
    }

    func cancelDownload(_ task: ModelDownloadTask) {
        task.urlSessionTask?.cancel()
        task.status = .cancelled
        activeDownloads.removeAll { $0.id == task.id }
    }

    func deleteModel(_ model: DownloadedModel) {
        try? fileManager.removeItem(at: model.localURL)
        downloadedModels.removeAll { $0.id == model.id }

        if currentModel?.id == model.id {
            currentModel = nil
        }

        saveMetadata()
    }

    // MARK: - Model Loading
    func loadModel(_ model: DownloadedModel) async throws {
        try await llmEngine.loadModel(at: model.localURL)

        await MainActor.run {
            var updatedModel = model
            updatedModel.lastUsedDate = Date()
            updatedModel.isActive = true

            // Deactivate other models
            downloadedModels = downloadedModels.map { existing in
                var m = existing
                m.isActive = (m.id == model.id)
                return m
            }

            currentModel = updatedModel
            saveMetadata()
        }
    }

    // MARK: - Custom Model Import
    func importCustomModel(from url: URL) throws {
        let filename = url.lastPathComponent
        let destination = modelsDirectory.appendingPathComponent(filename)

        // Copy file
        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        try fileManager.copyItem(at: url, to: destination)

        // Create model info
        let attributes = try fileManager.attributesOfItem(atPath: destination.path)
        let fileSize = attributes[.size] as? Int64 ?? 0

        let source = ModelSource(
            id: UUID().uuidString,
            name: filename.replacingOccurrences(of: ".gguf", with: ""),
            huggingFaceRepo: "custom/imported",
            filename: filename,
            description: "Custom imported model",
            size: fileSize,
            quantization: detectQuantization(from: filename) ?? "Unknown",
            recommendedRAM: Int(fileSize / 1_000_000_000) + 2,
            contextLength: 4096
        )

        let downloadedModel = DownloadedModel(
            id: source.id,
            source: source,
            localURL: destination,
            downloadedDate: Date(),
            lastUsedDate: Date(),
            isActive: false
        )

        downloadedModels.append(downloadedModel)
        saveMetadata()
    }

    // MARK: - Persistence
    private func loadMetadata() {
        guard let data = try? Data(contentsOf: metadataURL),
              let models = try? JSONDecoder().decode([DownloadedModel].self, from: data) else {
            return
        }

        // Verify files still exist
        downloadedModels = models.filter { fileManager.fileExists(atPath: $0.localURL.path) }
        currentModel = downloadedModels.first { $0.isActive }
    }

    private func saveMetadata() {
        let data = try? JSONEncoder().encode(downloadedModels)
        try? data?.write(to: metadataURL)
    }

    private func detectQuantization(from filename: String) -> String? {
        let quantTypes = ["Q2_K", "Q3_K", "Q4_K", "Q5_K", "Q6_K", "Q8_0", "F16", "F32"]
        return quantTypes.first { filename.contains($0) }
    }
}

// MARK: - URLSession Delegate
extension ModelManager: URLSessionDownloadDelegate {
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let task = activeDownloads.first(where: { $0.urlSessionTask == downloadTask }) else {
            return
        }

        let destination = modelsDirectory.appendingPathComponent(task.model.filename)

        do {
            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.removeItem(at: destination)
            }
            try fileManager.moveItem(at: location, to: destination)

            let downloadedModel = DownloadedModel(
                id: task.model.id,
                source: task.model,
                localURL: destination,
                downloadedDate: Date(),
                lastUsedDate: Date(),
                isActive: false
            )

            DispatchQueue.main.async {
                self.downloadedModels.append(downloadedModel)
                self.saveMetadata()
                task.status = .completed
                task.progress = 1.0

                // Remove from active downloads after a delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self.activeDownloads.removeAll { $0.id == task.id }
                }
            }
        } catch {
            DispatchQueue.main.async {
                task.status = .failed
                task.error = error
            }
        }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        guard let task = activeDownloads.first(where: { $0.urlSessionTask == downloadTask }) else {
            return
        }

        DispatchQueue.main.async {
            task.downloadedBytes = totalBytesWritten
            task.totalBytes = totalBytesExpectedToWrite
            task.progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let downloadTask = task as? URLSessionDownloadTask,
              let modelTask = activeDownloads.first(where: { $0.urlSessionTask == downloadTask }),
              let error = error else {
            return
        }

        DispatchQueue.main.async {
            modelTask.status = .failed
            modelTask.error = error
        }
    }
}
