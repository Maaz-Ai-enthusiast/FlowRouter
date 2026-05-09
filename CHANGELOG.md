# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-05-09

### Added

#### Core Navigation
- `Route` protocol for type-safe route definitions
- `Router<Route>` observable object for managing navigation state
- Navigation methods: `push()`, `pop()`, `popToRoot()`, `setPath()`
- Sheet and fullScreenCover presentation management
- `RouterView` SwiftUI wrapper for NavigationStack integration

#### Tab-Based Navigation
- `TabRouter<Tab, Route>` for multi-tab apps with independent stacks
- Per-tab router management and persistence
- Tab switching with optional stack reset

#### Environment Integration
- Router environment injection with `@EnvironmentRouter` property wrapper
- `environmentRouter()` view modifier
- Easy access to router from any child view

#### Navigation History & Analytics
- `NavigationHistory<Route>` for event tracking
- Support for analytics integration
- Customizable event retention

#### Deep Link Support
- `DeepLinkHandling` protocol for URL ↔ Route conversion
- `DeepLinkParser<Route>` for parsing URLs into routes
- `DeepLinkCoordinator<Route>` for notification handling
- Support for custom schemes and universal links
- Query parameter and path component parsing
- Bidirectional route-to-URL generation

#### Documentation & Examples
- Comprehensive README with quick start and API reference
- Full working example app (`Example.swift`)
- Deep link example with multiple route types (`DeepLinkExample.swift`)

#### Testing
- 25+ unit tests for Router functionality
- 20+ unit tests for deep link handling
- Tests for TabRouter, NavigationHistory, and DeepLinkParser
- Full test coverage for core features

### Technical Details
- Targets iOS 16+
- Written in Swift 5.9
- Uses `@MainActor` for thread safety
- Full DocC documentation on public APIs
- Zero external dependencies

---

[0.1.0]: https://github.com/flowrouter/flowrouter/releases/tag/0.1.0
