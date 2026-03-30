# AGENTS.md - IZANOApp Development Guide

> This file provides essential context for AI agents working on the IZANO project.

---

## 1. Project Overview

IZANO is a macOS SwiftUI application for Japanese language learning, using SwiftData for persistence. The app implements a Spaced Repetition System (SRS) for vocabulary, kanji, and grammar review.

### Directory Structure

```
IZANOApp/
├── App/                          # App entry point, commands
├── Presentation/                 # SwiftUI views (Study, Lesson, Flashcard, Kanji, etc.)
├── Domain/Models/                # SwiftData models (Lesson, Vocabulary, KanjiEntry, SRSCard)
├── Data/
│   ├── Persistence/              # IZANOStore (SwiftData container)
│   ├── Repositories/             # Data access layer
│   └── Seeding/                 # Initial data seeding
├── Navigation/                   # App navigation (Sidebar, Router)
└── Core/
    ├── Algorithms/              # SRSAlgorithm
    └── Utilities/              # Helpers

IZANOAppTests/                   # XCTest unit tests
```

---

## 2. Build, Test & Lint Commands

### Building

```bash
# Navigate to project directory
cd "/Users/izano/Documents/Método IZANO"

# Debug build (no code signing)
xcodebuild -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -configuration Debug \
  build \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO

# Release build
xcodebuild -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -configuration Release \
  build \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO
```

### Running Tests

```bash
# Run all tests
xcodebuild test -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -destination 'platform=macOS'

# Run a single test class
xcodebuild test -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -destination 'platform=macOS' \
  -only-testing:IZANOAppTests/SRSAlgorithmTests

# Run a single test method
xcodebuild test -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -destination 'platform=macOS' \
  -only-testing:IZANOAppTests/SRSAlgorithmTests/testReviewWithHighQualityAdvancesCard
```

### Code Signing (for distribution)

```bash
# Build for App Store distribution
xcodebuild -project IZANOApp.xcodeproj \
  -scheme IZANOApp \
  -configuration Release \
  -archivePath build/IZANOApp.xcarchive \
  archive \
  CODE_SIGN_IDENTITY="Apple Development" \
  CODE_SIGNING_REQUIRED=YES
```

---

## 3. Code Style Guidelines

### General Principles

- **No comments** in code (unless explicitly required)
- **Concise, direct code** - no over-engineering
- **Self-documenting** - use descriptive names
- **SwiftUI-first** - use native SwiftUI patterns

### Naming Conventions

| Element | Convention | Example |
|---------|------------|---------|
| Types | PascalCase | `struct SRSAlgorithm`, `class SRSCard` |
| Properties | camelCase | `var scheduledReview`, `var easeFactor` |
| Functions | camelCase | `func review(card:quality:)` |
| Constants | camelCase | `let defaultInterval = 1` |
| Files | PascalCase | `SRSAlgorithm.swift`, `LessonListView.swift` |
| Test Methods | `test<Description>` | `testReviewWithHighQualityAdvancesCard` |

### SwiftUI Patterns

```swift
// View structure
struct MyView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Lesson.number) private var lessons: [Lesson]
    @State private var isPresented = false
    
    var body: some View {
        List {
            ForEach(lessons) { lesson in
                LessonRowView(lesson: lesson)
            }
        }
        .sheet(isPresented: $isPresented) {
            DetailView()
        }
    }
}

// Navigation
NavigationSplitView {
    SidebarView()
} detail: {
    DetailView()
}

// Keyboard shortcuts
struct MyCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Card") { }
                .keyboardShortcut("n", modifiers: .command)
        }
    }
}
```

### SwiftData Models

```swift
import Foundation
import SwiftData

@Model
final class MyModel {
    var id: String = ""
    var title: String = ""
    
    @Relationship(deleteRule: .cascade, inverse: \ChildModel.parent)
    var children: [ChildModel]?
    
    init(id: String = "", title: String = "") {
        self.id = id.isEmpty ? UUID().uuidString : id
        self.title = title
    }
    
    var computedProperty: Bool {
        // computed properties for derived state
    }
}
```

### Arrays as JSON

```swift
// Store arrays as JSON strings
var grammarPointsRaw: String = "[]"

var grammarPoints: [String] {
    get {
        (try? JSONDecoder().decode([String].self, from: Data(grammarPointsRaw.utf8))) ?? []
    }
    set {
        grammarPointsRaw = (try? JSONEncoder().encode(newValue))
            .flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
    }
}
```

### Error Handling

- Use `guard` for early returns
- Use `try?` for simple error propagation
- Use `XCTAssert` family in tests
- Avoid force unwrapping (`!`) except in init with validation

---

## 4. Testing Guidelines

### Test Structure (AAA Pattern)

```swift
func test<Description>() {
    // Arrange
    let card = SRSCard(id: "c1", front: "日本語", back: "japonês", ...)
    let now = Date(timeIntervalSince1970: 10_000)
    
    // Act
    SRSAlgorithm.review(card: card, quality: 5, now: now)
    
    // Assert
    XCTAssertEqual(card.repetitions, 1)
    XCTAssertEqual(card.interval, 1)
}
```

### Test Naming

- `<MethodName>With<Condition>ResultsIn<Outcome>`
- Use descriptive, human-readable names
- Group related tests in the same test class

### Running Tests

| Command | Purpose |
|---------|---------|
| `-only-testing:IZANOAppTests/SRSAlgorithmTests` | Single test class |
| `-only-testing:IZANOAppTests/SRSAlgorithmTests/testName` | Single test method |

---

## 5. Project-Specific Conventions

### Architecture

- **Clean Architecture** with clear separation: Domain (Models) → Data (Repositories) → Presentation (Views)
- **SwiftData** for persistence - use `@Model` macro and `@Query` property wrapper
- **MVVM-like** pattern - Views consume @Query and @State

### Key Technologies

| Component | Technology |
|-----------|------------|
| UI | SwiftUI |
| Persistence | SwiftData |
| Testing | XCTest |
| Build | Xcode |

### Existing Skills & Rules

Read these before working:

1. **`.agent/skills/swiftui-macos/SKILL.md`** - SwiftUI patterns and build commands
2. **`.agent/skills/swiftdata-persistence/SKILL.md`** - Data modeling and seeding
3. **`.agent/skills/srs-algorithms/SKILL.md`** - SRS algorithm details
4. **`.agent/rules/GEMINI.md`** - Global agent rules

### Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| View not updating | Ensure model uses `@Model` macro |
| Data not persisting | Verify `modelContainer(for:)` is set up |
| Query not updating | Use `@Query` property wrapper |
| Preview crashes | Add `.modelContainer()` to preview |
| Build fails | Check project.pbxproj file references |
| Test fails | Verify `@testable import IZANOApp` |

---

## 6. Important Paths

```
/Users/izano/Documents/Método IZANO/
├── IZANOApp.xcodeproj          # Xcode project
├── IZANOApp/                   # Main app source
├── IZANOAppTests/              # Unit tests
├── AGENTS.md                   # This file
└── .agent/                     # Agent rules and skills
```

---

## 7. Quick Reference

| Task | Command/Pattern |
|------|-----------------|
| Build debug | `xcodebuild -project IZANOApp.xcodeproj -scheme IZANOApp -configuration Debug build CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO` |
| Run all tests | `xcodebuild test -project IZANOApp.xcodeproj -scheme IZANOApp -destination 'platform=macOS'` |
| Run single test | Use `-only-testing:` flag with test identifier |
| Add new model | Create in `Domain/Models/` with `@Model` macro |
| Add new view | Create in `Presentation/` following SwiftUI patterns |
| Seed data | Use `FirstLaunchSeeder` and seed JSON files |
