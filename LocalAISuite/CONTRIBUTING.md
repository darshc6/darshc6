# Contributing to Local AI Suite

Thank you for your interest in contributing to Local AI Suite! We welcome contributions from the community.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [Making Changes](#making-changes)
- [Submitting Changes](#submitting-changes)
- [Style Guidelines](#style-guidelines)
- [Testing](#testing)

## Code of Conduct

This project and everyone participating in it is governed by our commitment to:

- **Be respectful**: Treat everyone with respect and kindness
- **Be collaborative**: Work together towards common goals
- **Be patient**: Help others learn and grow
- **Be open**: Welcome diverse perspectives and ideas

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/yourusername/local-ai-suite.git
   cd local-ai-suite
   ```
3. **Create a branch** for your changes:
   ```bash
   git checkout -b feature/amazing-feature
   ```

## Development Setup

### Requirements

- macOS 13.0+ with Xcode 15.0+
- iOS 16.0+ device or simulator
- Swift 5.9+

### Setup Steps

1. Open the project in Xcode:
   ```bash
   cd LocalAISuite
   open LocalAISuite.xcodeproj
   ```

2. Configure your development team in project settings

3. Build and run the project (⌘R)

## Making Changes

### What to Contribute

We welcome contributions in these areas:

- 🐛 **Bug fixes**: Fix issues or crashes
- ✨ **Features**: Implement new functionality
- 📚 **Documentation**: Improve or add documentation
- 🎨 **UI/UX**: Enhance the user interface
- 🧪 **Tests**: Add or improve test coverage
- ♿ **Accessibility**: Make the app more accessible
- 🌍 **Localization**: Add language translations
- ⚡ **Performance**: Optimize speed or memory usage

### Before You Start

1. **Check existing issues**: Look for related issues or PRs
2. **Create an issue**: Discuss major changes before implementing
3. **Get feedback**: Ask questions if you're unsure

## Submitting Changes

### Pull Request Process

1. **Update your branch** with the latest changes:
   ```bash
   git fetch origin
   git rebase origin/main
   ```

2. **Test your changes** thoroughly:
   - Build succeeds without warnings
   - All tests pass
   - Manual testing completed
   - No crashes or performance issues

3. **Commit your changes** with clear messages:
   ```bash
   git add .
   git commit -m "Add feature: brief description"
   ```

4. **Push to your fork**:
   ```bash
   git push origin feature/amazing-feature
   ```

5. **Create a Pull Request** on GitHub:
   - Use a clear, descriptive title
   - Reference related issues (#123)
   - Describe what changed and why
   - Add screenshots for UI changes
   - List any breaking changes

### PR Requirements

- ✅ Code builds without errors or warnings
- ✅ All existing tests pass
- ✅ New tests added for new functionality
- ✅ Code follows project style guidelines
- ✅ Documentation updated if needed
- ✅ No merge conflicts with main branch

## Style Guidelines

### Swift Code Style

Follow Apple's Swift style guide with these specifics:

**Naming:**
```swift
// Classes, Structs, Enums: PascalCase
class ChatManager { }
struct ModelInfo { }
enum MemoryStrategy { }

// Functions, Variables: camelCase
func sendMessage() { }
var isGenerating = false

// Constants: camelCase
let maxTokens = 2048
```

**Organization:**
```swift
// MARK: - Section Name
class Example {
    // MARK: - Properties
    private var state: State

    // MARK: - Initialization
    init() { }

    // MARK: - Public Methods
    func publicMethod() { }

    // MARK: - Private Methods
    private func privateMethod() { }
}
```

**Documentation:**
```swift
/// Brief description of what this does
///
/// More detailed explanation if needed
///
/// - Parameter name: Description
/// - Returns: Description
/// - Throws: Description of errors
func example(name: String) throws -> Result { }
```

**SwiftUI Views:**
```swift
struct MyView: View {
    // MARK: - Properties
    @State private var text = ""

    // MARK: - Body
    var body: some View {
        content
    }

    // MARK: - View Components
    private var content: some View {
        // View code
    }
}
```

### Code Quality

- ✅ Clear, descriptive names
- ✅ Functions under 50 lines
- ✅ Files under 500 lines
- ✅ Avoid force unwrapping (!)
- ✅ Handle errors properly
- ✅ Add comments for complex logic
- ✅ Use MARK: for organization

### UI/UX Guidelines

- Follow Apple's Human Interface Guidelines
- Support both light and dark mode
- Ensure accessibility (VoiceOver, Dynamic Type)
- Use system fonts and colors when possible
- Provide loading states and error messages
- Test on multiple device sizes

## Testing

### Running Tests

```bash
# Run all tests
⌘U in Xcode

# Run specific test
Right-click test → Run
```

### Writing Tests

```swift
import XCTest
@testable import LocalAISuite

class FeatureTests: XCTestCase {
    var sut: SystemUnderTest!

    override func setUp() {
        super.setUp()
        sut = SystemUnderTest()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func testFeature() {
        // Given
        let input = "test"

        // When
        let result = sut.process(input)

        // Then
        XCTAssertEqual(result, "expected")
    }
}
```

### Test Coverage Goals

- Unit tests for business logic
- Integration tests for workflows
- UI tests for critical paths
- Aim for 70%+ code coverage

## Documentation

### Code Documentation

Add documentation for:
- Public APIs
- Complex algorithms
- Non-obvious decisions
- Performance considerations

### README Updates

Update README.md when you:
- Add new features
- Change setup process
- Modify architecture
- Add dependencies

## Questions?

- 📧 Email: dev@localaisuite.com
- 💬 Discord: [Developer Channel](https://discord.gg/localaisuite-dev)
- 🐛 Issues: Use GitHub Issues for questions

## Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for contributing to Local AI Suite! 🎉
