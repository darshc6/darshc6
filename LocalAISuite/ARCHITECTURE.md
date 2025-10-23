# Architecture Documentation

## System Overview

Local AI Suite is built using a modern, modular architecture following SOLID principles and SwiftUI best practices.

## Architecture Layers

### 1. Presentation Layer (SwiftUI)

**Responsibilities:**
- User interface rendering
- User interaction handling
- State observation and updates
- Navigation flow

**Key Components:**
- `ContentView`: Root navigation container
- `ChatView`: Chat interface
- `DocumentsView`: Document editor
- `EmailView`: Email composer
- `SettingsView`: Configuration UI
- `OnboardingView`: First-run experience

**Patterns Used:**
- MVVM (Model-View-ViewModel)
- Observable Objects for reactive state
- Environment Objects for dependency injection
- Compositional views for reusability

### 2. Business Logic Layer

**Responsibilities:**
- Feature-specific business logic
- Data transformation
- Validation
- Coordination between services

**Key Components:**

#### ChatManager
```swift
class ChatManager: ObservableObject {
    @Published var conversations: [Conversation]
    @Published var currentConversation: Conversation?
    @Published var isGenerating: Bool

    // Handles:
    // - Conversation lifecycle
    // - Message management
    // - Context building
    // - Memory strategies
}
```

#### DocumentManager
```swift
class DocumentManager: ObservableObject {
    @Published var documents: [Document]
    @Published var currentDocument: Document?

    // Handles:
    // - Document CRUD operations
    // - AI action application
    // - Search and filtering
    // - Export functionality
}
```

#### EmailManager
```swift
class EmailManager: ObservableObject {
    @Published var drafts: [EmailDraft]
    @Published var templates: [EmailTemplate]

    // Handles:
    // - Email draft management
    // - Template application
    // - AI-powered generation
}
```

#### ModelManager
```swift
class ModelManager: ObservableObject {
    @Published var downloadedModels: [DownloadedModel]
    @Published var activeDownloads: [ModelDownloadTask]
    @Published var currentModel: DownloadedModel?

    let llmEngine: LLMEngine

    // Handles:
    // - Model downloads from Hugging Face
    // - Model lifecycle (load/unload)
    // - Storage management
    // - Model metadata
}
```

### 3. Core Services Layer

**Responsibilities:**
- Low-level operations
- System integrations
- Shared utilities

**Key Components:**

#### LLMEngine
```swift
class LLMEngine: LLMEngineProtocol {
    // Core inference engine
    // Handles:
    // - Model loading from GGUF files
    // - Token generation (streaming)
    // - Parameter management
    // - Context window handling
    // - Metal acceleration
}
```

**Integration Points:**
- llama.cpp for LLM inference
- Metal for GPU acceleration
- CoreML for optimized models

#### SecurityManager
```swift
class SecurityManager {
    // Security and encryption services
    // Provides:
    // - Biometric authentication
    // - Data encryption (AES-GCM)
    // - Keychain management
    // - Secure file operations
}
```

### 4. Data Layer

**Responsibilities:**
- Data persistence
- File I/O
- Caching

**Storage Strategy:**

```
Application Support/
└── LocalAISuite/
    ├── Models/           # GGUF model files
    │   ├── model1.gguf
    │   └── model2.gguf
    │
    ├── Data/             # JSON-based storage
    │   ├── conversations.json
    │   ├── documents.json
    │   └── email_drafts.json
    │
    └── Cache/            # Temporary data
        └── embeddings/   # Future: cached embeddings
```

**Persistence Approach:**
- JSON encoding for structured data
- File-based storage for simplicity
- Atomic writes to prevent corruption
- Encryption layer for sensitive data

## Data Flow

### Chat Message Flow

```
User Input
    ↓
ChatView captures text
    ↓
ChatManager.sendMessage()
    ↓
Build prompt with context
    ↓
LLMEngine.generate()
    ↓
Token-by-token streaming
    ↓
ChatView updates UI
    ↓
Save conversation to disk
```

### Model Download Flow

```
User selects model
    ↓
ModelManager.downloadModel()
    ↓
URLSession download task
    ↓
Progress updates published
    ↓
File moved to Models/
    ↓
Metadata saved
    ↓
Model available for loading
```

### Document AI Action Flow

```
User selects text + action
    ↓
DocumentManager.applyAIAction()
    ↓
Build action-specific prompt
    ↓
LLMEngine.generate()
    ↓
Process result
    ↓
Present result to user
    ↓
User accepts/replaces text
    ↓
Save document
```

## State Management

### Observable Objects

All managers inherit from `ObservableObject` and use `@Published` for reactive state:

```swift
class Manager: ObservableObject {
    @Published var state: State

    func action() {
        // Mutations automatically trigger UI updates
        state.update()
    }
}
```

### Environment Objects

Shared state is injected via environment:

```swift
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
        }
    }
}
```

Views access via:
```swift
struct MyView: View {
    @EnvironmentObject var manager: Manager
}
```

## Memory Management

### Context Window Strategy

```swift
struct ChatContext {
    var systemPrompt: String
    var contextWindow: Int = 4096
    var memoryStrategy: MemoryStrategy

    enum MemoryStrategy {
        case sliding        // Keep last N messages
        case summarization  // Compress old messages
        case semantic       // Keep relevant messages
    }
}
```

**Sliding Window:**
- Simplest approach
- Keep last 20 messages
- Discard oldest when full

**Summarization:**
- Summarize old messages into shorter form
- Preserves key information
- Reduces token usage

**Semantic:**
- Use embeddings to find relevant messages
- Context-aware retrieval
- Best for long conversations

## Security Architecture

### Encryption Strategy

```
User Data
    ↓
In-Memory Processing
    ↓
Encryption (AES-256-GCM)
    ↓
Encrypted File on Disk
    ↓
iOS Data Protection
```

**Key Management:**
- Master key in Keychain
- Per-file encryption keys
- Derived using SHA-256

**Biometric Protection:**
```swift
LAContext
    ↓
Face ID / Touch ID
    ↓
Unlock Keychain
    ↓
Decrypt Master Key
    ↓
Access User Data
```

## Performance Optimizations

### 1. Lazy Loading

```swift
LazyVStack {
    ForEach(messages) { message in
        MessageBubble(message: message)
    }
}
```

Only render visible messages.

### 2. Task Cancellation

```swift
currentTask?.cancel()
currentTask = Task {
    // Cancellable work
}
```

Cancel in-progress generation when user stops.

### 3. Background Processing

```swift
Task.detached(priority: .userInitiated) {
    // Heavy work off main thread
}
```

Keep UI responsive during inference.

### 4. Streaming

```swift
AsyncThrowingStream<String, Error> { continuation in
    // Yield tokens as available
    continuation.yield(token)
}
```

Progressive response display.

## Error Handling

### Typed Errors

```swift
enum LLMError: LocalizedError {
    case modelNotFound
    case modelNotLoaded
    case loadFailed(String)
    case generationFailed(String)

    var errorDescription: String? {
        // User-friendly messages
    }
}
```

### Recovery Strategies

1. **Retry**: For network failures
2. **Fallback**: Use default/cached data
3. **Graceful Degradation**: Disable features
4. **User Notification**: Show error, allow manual retry

## Testing Strategy

### Unit Tests

```swift
class ChatManagerTests: XCTestCase {
    func testMessageAdding() {
        let manager = ChatManager()
        manager.createNewConversation()
        // Test logic
    }
}
```

### Integration Tests

Test interaction between layers:
- Manager → LLMEngine
- Manager → Persistence
- View → Manager

### UI Tests

Test complete user flows:
- Onboarding
- Model download
- Chat interaction
- Document editing

## Scalability Considerations

### Future Enhancements

1. **Core Data Migration**
   - Replace JSON with Core Data
   - Better query performance
   - Relationship management

2. **Vector Database**
   - Store embeddings for semantic search
   - RAG (Retrieval Augmented Generation)
   - Better context retrieval

3. **Plugin System**
   - Extensible architecture
   - Third-party integrations
   - Custom AI actions

4. **Multi-Model Support**
   - Run multiple models simultaneously
   - Model routing based on task
   - Ensemble predictions

5. **Cloud Sync (Optional)**
   - End-to-end encryption
   - CloudKit integration
   - Cross-device sync

## Design Patterns

### Used Patterns

1. **MVVM**: Separation of view and logic
2. **Repository**: Data access abstraction
3. **Observer**: Reactive state management
4. **Strategy**: Memory strategies, export formats
5. **Factory**: Model creation
6. **Singleton**: SecurityManager, shared services
7. **Dependency Injection**: Environment objects

### Anti-Patterns Avoided

1. ❌ **Massive View Controllers**: SwiftUI prevents this
2. ❌ **God Objects**: Each manager has focused responsibility
3. ❌ **Tight Coupling**: Protocol-based abstractions
4. ❌ **Global State**: Managed via environment

## Code Organization Principles

### SOLID

- **S**ingle Responsibility: Each class has one purpose
- **O**pen/Closed: Extensible via protocols
- **L**iskov Substitution: Protocol conformance
- **I**nterface Segregation: Focused protocols
- **D**ependency Inversion: Depend on abstractions

### File Structure

```
Feature/
├── Manager.swift       # Business logic
├── View.swift          # UI
├── Models.swift        # Data types
└── Components/         # Reusable UI
    ├── Row.swift
    └── Card.swift
```

### Naming Conventions

- **Classes**: PascalCase (ChatManager)
- **Functions**: camelCase (sendMessage)
- **Properties**: camelCase (isGenerating)
- **Constants**: camelCase (defaultTimeout)
- **Enums**: PascalCase (MemoryStrategy)

## Conclusion

This architecture prioritizes:
- ✅ Maintainability
- ✅ Testability
- ✅ Scalability
- ✅ Performance
- ✅ Security
- ✅ User Experience

The modular design allows for easy feature additions and modifications while maintaining code quality and reliability.
