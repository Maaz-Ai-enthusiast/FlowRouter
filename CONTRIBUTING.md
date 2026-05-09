# Contributing to FlowRouter

First off, thanks for considering contributing to FlowRouter! It's people like you that make FlowRouter such a great tool.

## Code of Conduct

This project and everyone participating in it is governed by our Code of Conduct. By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, check the issue list as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

- **Use a clear and descriptive title**
- **Describe the exact steps which reproduce the problem**
- **Provide specific examples to demonstrate the steps**
- **Describe the behavior you observed after following the steps**
- **Explain which behavior you expected to see instead and why**
- **Include screenshots and animated GIFs if possible**

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, please include:

- **Use a clear and descriptive title**
- **Provide a step-by-step description of the suggested enhancement**
- **Provide specific examples to demonstrate the steps**
- **Describe the current behavior and the expected behavior**
- **Explain why this enhancement would be useful**

### Pull Requests

- Fill in the required template
- Follow the Swift style guide
- Include appropriate unit tests
- Document new public APIs with DocC
- Update README if you change functionality

## Development Setup

1. Clone the repository
2. Open in Xcode: `open Package.swift`
3. Run tests: `swift test`
4. Build: `swift build`

## Style Guide

- Follow the [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- Use `@MainActor` for thread-safe observable objects
- Document all public APIs with DocC comments
- Keep functions focused and under 30 lines when possible
- Use descriptive variable names

## Testing

- Write unit tests for all new functionality
- Maintain test coverage above 80%
- Run tests before submitting: `swift test`

## Documentation

- Update README.md if adding user-facing features
- Add DocC comments to all public APIs
- Include code examples in documentation

## License

By contributing, you agree that your contributions will be licensed under its MIT License.

---

Questions? Open an issue on GitHub.
