# Foundation Model Practice

A demonstration project showcasing practical examples of Apple's FoundationModels API introduced in macOS 15.2 (Sequoia) and iOS 18.2.

## Overview

This project provides hands-on examples to help you understand and experiment with the FoundationModels framework. The demos focus on three core concepts:

1. **Instructions** - How to guide model behavior with system instructions
2. **Temperature** - Understanding sampling parameters and their impact on output variability
3. **Transcript** - Working with conversation history and context management

## Getting Started

### Prerequisites

- macOS 15.2+ (Sequoia) or iOS 18.2+
- Xcode 16.0+
- Apple Silicon Mac (for on-device model execution)

### Setup

1. Clone this repository
2. Open `FoundationModelPractice.xcodeproj` in Xcode
3. Build and run the project

## 📚 Documentation First

**Before using this project**, please read the comprehensive API guide:

👉 **[FoundationModels API Guide](docs/FoundationModels_API_Guide.md)**

This document covers:
- Core concepts (LanguageModelSession, Transcript, Tools)
- API reference and usage patterns
- Best practices and common pitfalls
- Detailed explanations of Instructions, Temperature, and Transcript

Understanding these concepts through the documentation will help you make the most of the demo applications.

## 🎮 Demo Applications

After reading the documentation, explore the following interactive demos:

### 1. Instruction Comparison

**Purpose**: Demonstrates the impact of system instructions on model behavior

- Compare outputs with and without instructions
- See how instructions guide the model's tone, style, and constraints
- Side-by-side comparison view

**Key Takeaway**: Instructions are the highest-priority context for controlling model behavior.

### 2. Temperature Comparison

**Purpose**: Visualizes how temperature affects output randomness

- Interactive temperature slider (0.0 - 2.0)
- Real-time comparison of outputs at different temperatures
- Understanding the trade-off between determinism and creativity

**Key Takeaways**:
- Temperature 0.0 = Greedy (deterministic)
- Higher temperature = More creative/random
- Adjust based on your use case (factual vs. creative tasks)

### 3. Transcript Session Inspector

**Purpose**: Shows the structure of Transcript entries in JSON format

- Interactive 3-round conversation
- Automatically displays the complete Transcript JSON after 3 turns
- Understand how Instructions, Prompts, and Responses are structured

**Key Takeaway**: Transcript is how you pass conversation history and context to the model.

### 4. AutoSpeak × Transcript

**Purpose**: Demonstrates how different Transcript entry types affect model output

- Compare baseline vs. transcript-enhanced outputs
- Three entry type demonstrations:
  - **Instructions**: Additional behavior guidance
  - **Prompt**: Inject prior conversation context
  - **StructuredSegment**: Add metadata for richer context

**Key Takeaway**: Transcript entries provide powerful ways to customize model behavior beyond simple instructions.

## 🏗️ Project Structure

```
FoundationModelPractice/
├── ContentView.swift              # Main launcher interface
├── FoundationModelPracticeApp.swift # App entry point
├── Features/
│   └── Demo/
│       ├── Technical Sharing/     # Demo view implementations
│       └── Utils/                 # Shared utilities
├── Support/                       # Theming and infrastructure
└── docs/
    └── FoundationModels_API_Guide.md # Comprehensive API documentation
```

## 💡 Learning Path

We recommend the following learning sequence:

1. **Read the Documentation** (30-45 minutes)
   - Start with [`docs/FoundationModels_API_Guide.md`](docs/FoundationModels_API_Guide.md)
   - Focus on understanding Transcript structure and entry types

2. **Try Instruction Comparison** (5 minutes)
   - Understand how instructions control behavior
   - Experiment with different instruction styles

3. **Experiment with Temperature** (5 minutes)
   - Run the same prompt at different temperatures
   - Notice the variance in outputs

4. **Explore Transcript Inspector** (10 minutes)
   - Chat 3 times and examine the JSON structure
   - Understand how entries are organized

5. **Test AutoSpeak × Transcript** (10 minutes)
   - See how different entry types affect outputs
   - Try modifying the payload values

## 🔧 Key Concepts Summary

### Instructions
- Highest priority context
- Use for: role definition, output format, boundaries
- Set once per session

### Temperature
- Controls randomness in token selection
- `0.0` = Deterministic (greedy)
- `0.7-1.0` = Balanced creativity
- `1.5+` = High randomness

### Transcript
- Container for conversation history
- Entry types: `.instructions`, `.prompt`, `.response`, `.toolCalls`, `.toolOutput`
- Used for context, few-shot learning, and conversation continuity

## 📖 Additional Resources

- [Apple FoundationModels Documentation](https://developer.apple.com/documentation/foundationmodels)
- [WWDC 2024: Meet FoundationModels](https://developer.apple.com/videos/wwdc2024)

## 🤝 Contributing

This is a practice project for learning FoundationModels. Feel free to:
- Add more demo scenarios
- Improve existing demos
- Enhance documentation

## 📝 License

This project is provided as-is for educational purposes.

---

**Note**: This project requires Apple Silicon and macOS 15.2+ or iOS 18.2+ to run. The FoundationModels framework executes models on-device and does not require network connectivity.
