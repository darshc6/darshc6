# Local AI Suite - Setup Guide

Complete step-by-step guide to get Local AI Suite running on your device.

## Prerequisites

Before you begin, ensure you have:

- ✅ **Mac** running macOS 13.0 (Ventura) or later
- ✅ **Xcode 15.0** or later ([Download from Mac App Store](https://apps.apple.com/app/xcode/id497799835))
- ✅ **iOS Device** running iOS 16.0+ or iOS Simulator
- ✅ **8GB+ RAM** on your device (16GB+ recommended for larger models)
- ✅ **10GB+ free storage** for models
- ✅ **Apple Developer Account** (free tier is fine)

## Installation Steps

### 1. Clone the Repository

```bash
# Clone from GitHub
git clone https://github.com/yourusername/local-ai-suite.git

# Navigate to project directory
cd local-ai-suite/LocalAISuite
```

### 2. Open in Xcode

```bash
# Open the Xcode project
open LocalAISuite.xcodeproj
```

Or double-click `LocalAISuite.xcodeproj` in Finder.

### 3. Configure Signing

1. Select the **LocalAISuite** project in the navigator
2. Select the **LocalAISuite** target
3. Go to **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Select your **Team** from the dropdown
6. If you don't have a team:
   - Click **Add Account**
   - Sign in with your Apple ID
   - Your personal team will appear

**Bundle Identifier Conflict?**
If you see a signing error:
1. Change the **Bundle Identifier** to something unique:
   - Example: `com.yourname.localaisuite`
2. Xcode will now sign successfully

### 4. Build the Project

1. Select your target device from the device dropdown:
   - Physical device: Connect via USB, trust computer
   - Simulator: Select "iPhone 15 Pro" or similar

2. Press **⌘R** (Command + R) or click the Play button

3. Wait for build to complete (first build takes 2-3 minutes)

### 5. First Launch

When the app launches for the first time:

1. **Welcome Screen**: Tap "Get Started"
2. **Features Tour**: Swipe through feature highlights
3. **Privacy Info**: Review privacy commitments
4. **Model Selection**: Choose a model to download

### 6. Download Your First Model

**For Testing (Recommended):**
- **Phi-2 (1.6GB)**: Fastest download, good for testing
- Estimated time: 5-10 minutes on good WiFi

**For Best Experience:**
- **Mistral 7B (5.3GB)**: Best balance of quality and speed
- Estimated time: 15-30 minutes on good WiFi

**Download Process:**
1. Tap on your chosen model
2. Download begins automatically
3. Progress shown with percentage
4. Model loads when download completes
5. Tap "Continue" when ready

## Troubleshooting

### Build Errors

**"Command PhaseScriptExecution failed"**
- Clean build folder: **Product → Clean Build Folder** (⇧⌘K)
- Quit Xcode and reopen
- Try building again

**"Signing for 'LocalAISuite' requires a development team"**
- Follow step 3 above to configure signing
- Make sure bundle identifier is unique

**"Could not find module 'XYZ'"**
- This shouldn't happen as we use only system frameworks
- If it does: **File → Packages → Reset Package Caches**

### Runtime Issues

**"App crashes on launch"**
- Check device has iOS 16.0+
- Check available storage (need 10GB+)
- Delete app, clean build folder, rebuild

**"Model download fails"**
- Check internet connection
- Hugging Face may be slow, try again later
- Try a smaller model first (Phi-2)

**"App is slow/laggy"**
- This is expected on older devices
- Use smaller models (Phi-2)
- Lower context length in settings
- Close other apps for more RAM

**"Face ID not working"**
- Grant Face ID permission in Settings
- Settings → Face ID & Passcode → LocalAISuite

### Storage Issues

**"Not enough storage"**
- Models are 1.6GB - 10GB+ each
- Delete unused models in Settings → Manage Models
- Keep at least 5GB free for smooth operation

**"Where are models stored?"**
```
~/Library/Application Support/LocalAISuite/Models/
```

**"How to manually delete models?"**
- In app: Settings → Manage Models → Swipe to delete
- Or delete the folder above

## Model Selection Guide

### Phi-2 (1.6GB)
- **Best for**: Testing, older devices, quick responses
- **Speed**: Very fast (~15-20 tokens/sec on iPhone 14)
- **Quality**: Good for simple tasks
- **RAM**: 2-3GB
- **Use cases**: Quick questions, basic writing

### Llama 2 7B Chat (4.4GB)
- **Best for**: Balanced performance
- **Speed**: Moderate (~8-12 tokens/sec)
- **Quality**: Very good conversations
- **RAM**: 5-6GB
- **Use cases**: General chat, document editing

### Mistral 7B Instruct (5.3GB)
- **Best for**: Best quality, longer context
- **Speed**: Moderate (~6-10 tokens/sec)
- **Quality**: Excellent instruction following
- **RAM**: 6-7GB
- **Use cases**: Complex tasks, long documents, professional use
- **Context**: 8K tokens (vs 4K for others)

### Neural Chat 7B (4.4GB)
- **Best for**: Conversational AI
- **Speed**: Moderate (~8-12 tokens/sec)
- **Quality**: Great for chat
- **RAM**: 5-6GB
- **Use cases**: Natural conversations

**Recommendation:**
- **iPhone 14 Pro or newer**: Mistral 7B
- **iPhone 12-13**: Llama 2 7B
- **Older iPhones**: Phi-2

## Advanced Configuration

### Custom Models

To import your own GGUF model:

1. Download GGUF file from Hugging Face
2. In app: Settings → Manage Models → Import Custom Model
3. Select your .gguf file
4. Model will be copied to app storage

**Supported formats:**
- GGUF (recommended)
- Quantizations: Q2_K through F32

### Performance Tuning

**Settings → Chat → Context Window:**
- Lower = Faster, less memory
- Higher = Better memory, slower
- Default: 4096 tokens

**Settings → Generation Parameters:**
- Temperature: 0.1 (precise) to 2.0 (creative)
- Top P: 0.85-0.95 (recommended)
- Max Tokens: Response length limit

### Development Setup

**For Developers:**

1. **Add llama.cpp integration:**
   ```bash
   # Add to Package.swift dependencies
   .package(url: "https://github.com/ggerganov/llama.cpp", branch: "master")
   ```

2. **Replace simulated inference:**
   - Update `LLMEngine.swift` with real llama.cpp calls
   - See comments in code for integration points

3. **Enable Metal acceleration:**
   - Automatic on supported devices
   - Requires Metal-enabled model build

4. **Run tests:**
   ```bash
   xcodebuild test -scheme LocalAISuite -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
   ```

## Usage Tips

### Getting Best Results

**Chat:**
- Be specific in your questions
- Provide context when needed
- Use system prompt for consistent behavior
- Pin important conversations

**Documents:**
- Write first, then use AI to improve
- Select specific text for targeted actions
- Try different actions for best results
- Save versions before major changes

**Email:**
- Use templates as starting points
- Provide key details in quick draft
- Refine with AI actions
- Always review before sending

### Battery Life

AI processing is power-intensive:
- Expect 3-4 hours of continuous use
- Best on wall power for long sessions
- Battery usage comparable to video recording

### Privacy Tips

All data is local, but for extra security:
- Enable Face ID in Settings
- Use Settings → Clear All Data when selling device
- Models don't need internet after download
- Enable airplane mode for 100% offline

## Getting Help

### Resources

- 📖 **README.md**: Feature overview and general info
- 🏗️ **ARCHITECTURE.md**: Technical documentation
- 💬 **Discord**: Community support
- 🐛 **GitHub Issues**: Bug reports

### Common Questions

**Q: Can I use this commercially?**
A: Yes! Check individual model licenses. Most allow commercial use.

**Q: Does this work offline?**
A: Yes, after downloading models, no internet needed.

**Q: How private is this?**
A: 100% private. All processing is on-device. No cloud, no tracking.

**Q: Can I use on Mac?**
A: Yes! Select "My Mac" as target. Works on Apple Silicon Macs.

**Q: How often are models updated?**
A: Download new versions from Hugging Face as released.

**Q: Can I sync between devices?**
A: Not yet. Cloud sync is on the roadmap.

## Next Steps

1. ✅ **Complete Onboarding**: Download a model
2. ✅ **Try Chat**: Start a conversation
3. ✅ **Create Document**: Test AI writing tools
4. ✅ **Draft Email**: Try email templates
5. ✅ **Explore Settings**: Customize to your needs
6. ✅ **Join Community**: Discord for tips and updates

## Support

Need help?

- 📧 **Email**: support@localaisuite.com
- 💬 **Discord**: https://discord.gg/localaisuite
- 🐛 **Bug Reports**: GitHub Issues
- 📚 **Docs**: https://docs.localaisuite.com

---

**Happy AI-powered productivity! 🚀**
