# Contributing to Randomizer

We love contributions! Here's how to get started.

## Development Setup

1. Clone the repo
2. Install xcodegen: `brew install xcodegen`
3. Generate project: `xcodegen generate`
4. Open `Randomizer.xcodeproj` in Xcode 15+

## Requirements

- macOS 14 Sonoma or later
- Xcode 15 or later (Xcode 26.6 recommended, Swift 6.3)
- Swift 5.9+

## Running Tests

```bash
xcodebuild test -project Randomizer.xcodeproj -scheme Randomizer -destination 'platform=macOS'
# or in Xcode: Product → Test (⌘U)
```

## Code Style

- SwiftUI + Swift Concurrency
- 2-space indentation
- Keep `Shared/` pure and testable — no SwiftUI imports there
- Write tests for any new logic in `Shared/`

## Pull Requests

- Use conventional commits: `feat:`, `fix:`, `docs:`, `test:`
- Include screenshots for UI changes
- Ensure `xcodebuild build` succeeds for both targets

## Reporting Issues

Use GitHub Issues with the `bug` or `feature` label. Include macOS/Xcode versions.
