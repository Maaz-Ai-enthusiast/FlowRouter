# FlowRouter

A lightweight, type-safe navigation library for SwiftUI that wraps `NavigationStack` with strong typing and adds sheet/fullScreenCover coordination.

## Overview

FlowRouter solves the navigation complexity that NavigationStack leaves behind:

- **Typed routes** instead of stringly-typed paths
- **Sheet & fullScreenCover coordination** not handled by NavigationStack
- **Tab-based navigation** with per-tab stacks
- **Deep link support** for push notifications
- **Navigation history** for analytics and debugging

## Installation

Add FlowRouter to your `Package.swift`:

```swift
.package(url: "https://github.com/yourname/FlowRouter.git", from: "0.1.0")
```

Or in Xcode: File → Add Packages → Enter repository URL

## Quick Start

### 1. Define Your Routes

```swift
enum AppRoute: Hashable {
    case home
    case profile(id: String)
    case settings
}
```

### 2. Create a Router

```swift
@StateObject var router = Router<AppRoute>()
```

### 3. Use RouterView

```swift
var body: some View {
    RouterView(router: router) {
        HomeView()
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .home:
                    HomeView()
                case .profile(let id):
                    ProfileView(id: id)
                case .settings:
                    SettingsView()
                }
            }
    } sheetDestination: { route in
        // Handle sheets
    }
}
```

### 4. Navigate

```swift
router.push(.profile(id: "123"))
router.pop()
router.popToRoot()
router.presentSheet(.settings)
```

## Advanced Usage

### Tab Navigation

For apps with multiple tabs and independent navigation stacks:

```swift
@StateObject var tabRouter = TabRouter<TabRoute, HomeRoute>(initialTab: .home)

@StateObject var homeRouter = Router<HomeRoute>()
@StateObject var profileRouter = Router<ProfileRoute>()

var body: some View {
    TabView(selection: $tabRouter.activeTab) {
        NavigationStack(path: $homeRouter.path) {
            HomeView()
        }
        .tag(TabRoute.home)
        .environmentRouter(homeRouter)
        
        NavigationStack(path: $profileRouter.path) {
            ProfileView()
        }
        .tag(TabRoute.profile)
        .environmentRouter(profileRouter)
    }
}
```

### Environment Injection

Access the router from any child view:

```swift
struct ProfileView: View {
    @EnvironmentRouter<AppRoute> var router
    
    var body: some View {
        Button("Go Home") {
            router.popToRoot()
        }
    }
}
```

### Navigation History

Track navigation events for analytics:

```swift
@StateObject var history = NavigationHistory<AppRoute>()

// Record events
history.record(.push, route: .profile(id: "123"))

// Access events
print(history.events) // [(type: .push, route: .profile(...), timestamp: ...)]
```

## API Reference

### Router

Core navigation controller for a single path.

```swift
// Navigation
router.push(_ route: Route)
router.pop()
router.pop(to depth: Int)
router.popToRoot()
router.setPath(_ path: [Route])

// Sheets
router.presentSheet(_ route: Route)
router.dismissSheet()

// Full Screen
router.presentFullScreenCover(_ route: Route)
router.dismissFullScreenCover()

// State
router.contains(_ route: Route) -> Bool
router.depth -> Int
```

### TabRouter

Manages multiple independent stacks for tab-based apps.

```swift
tabRouter.switchTab(_ tab: Tab, resetStack: Bool = false)
tabRouter.ensureRouter(for tab: Tab)
tabRouter.push(_ route: Route)
tabRouter.currentRouter -> Router<Route>

// Persistence
let state = tabRouter.getState()
tabRouter.restore(state)
```

### RouterView

SwiftUI wrapper binding Router to NavigationStack.

```swift
RouterView(router: router) {
    // content
} sheetDestination: { route in
    // sheet view
} fullScreenDestination: { route in
    // fullscreen view
}
```

## Deep Links

FlowRouter supports deep linking from push notifications, universal links, and custom URL schemes.

### 1. Conform Your Route to DeepLinkHandling

```swift
enum AppRoute: Hashable, DeepLinkHandling {
    case home
    case profile(id: String)
    case post(id: String)
    
    var deepLink: URL? {
        switch self {
        case .home:
            return URL(string: "myapp://home")
        case .profile(let id):
            return URL(string: "myapp://profile/\(id)")
        case .post(let id):
            return URL(string: "myapp://post/\(id)")
        }
    }
    
    static func from(deepLink: URL) -> AppRoute? {
        guard deepLink.scheme == "myapp" else { return nil }
        
        let host = deepLink.host ?? ""
        let pathComponents = deepLink.pathComponents
        
        switch host {
        case "home":
            return .home
        case "profile":
            if pathComponents.count > 1 {
                return .profile(id: pathComponents[1])
            }
        case "post":
            if pathComponents.count > 1 {
                return .post(id: pathComponents[1])
            }
        default:
            break
        }
        
        return nil
    }
}
```

### 2. Create a DeepLinkCoordinator

```swift
@StateObject private var deepLinkCoordinator = DeepLinkCoordinator(
    router: router,
    scheme: "myapp",
    domain: "myapp.com"
)
```

### 3. Add Deep Link Handling to Your App

```swift
var body: some View {
    NavigationStack(path: $router.path) {
        HomeView()
    }
    .handleDeepLinks(with: deepLinkCoordinator) { route in
        print("Deep link handled: \(route)")
    }
}
```

### 4. Handle Push Notifications

```swift
// In your app delegate or notification handler
let userInfo = notification.userInfo
deepLinkCoordinator.handleNotification(
    userInfo: userInfo,
    urlKey: "url" // Key in notification payload containing the URL
)
```

### Deep Link Examples

- Custom scheme: `myapp://profile/user123`
- With query params: `myapp://search?q=swift&page=2`
- Universal link: `https://myapp.com/post/abc123`

## Patterns

### Safe Navigation

Always check if routes exist before popping:

```swift
router.pop() // Safe—returns if path is empty
```

### Tab Persistence

Save/restore tab state on app lifecycle:

```swift
// Save
let state = tabRouter.getState()
UserDefaults.standard.set(state, forKey: "tabState")

// Restore
if let state = UserDefaults.standard.data(forKey: "tabState") {
    tabRouter.restore(state)
}
```

### Conditional Navigation

Use the router to conditionally show UI:

```swift
if router.depth > 2 {
    // Show back button only on deep stacks
}
```

## Requirements

- iOS 16+
- Swift 5.9+

## License

MIT

## Contributing

Contributions welcome! Please open an issue or PR on GitHub.
