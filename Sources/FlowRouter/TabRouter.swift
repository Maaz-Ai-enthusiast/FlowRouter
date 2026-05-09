import Foundation
import SwiftUI

/// A specialized router for managing tab-based navigation with per-tab stacks.
///
/// `TabRouter` extends the core Router concept to handle apps with multiple tabs,
/// where each tab maintains its own navigation stack independently.
///
/// Usage:
/// ```swift
/// enum TabRoute: Hashable {
///     case home, profile, settings
/// }
///
/// enum HomeRoute: Hashable {
///     case feed, detail(id: String)
/// }
///
/// @StateObject var tabRouter = TabRouter<TabRoute, HomeRoute>(initialTab: .home)
/// ```
@MainActor
public class TabRouter<Tab: Hashable, Route: FlowRouter.Route>: ObservableObject {
    /// The currently active tab
    @Published public var activeTab: Tab
    
    /// Map of routers for each tab, maintaining separate stacks
    @Published public var tabRouters: [Tab: Router<Route>] = [:]
    
    /// The current router for the active tab
    public var currentRouter: Router<Route> {
        tabRouters[activeTab] ?? Router<Route>()
    }
    
    /// Initialize a TabRouter with a specific initial tab
    /// - Parameter initialTab: The tab to display on launch
    public init(initialTab: Tab) {
        self.activeTab = initialTab
    }
    
    // MARK: - Tab Management
    
    /// Register a router for a specific tab
    /// - Parameters:
    ///   - tab: The tab identifier
    ///   - router: The router managing that tab's stack
    public func registerRouter(_ router: Router<Route>, for tab: Tab) {
        tabRouters[tab] = router
    }
    
    /// Switch to a different tab
    /// - Parameters:
    ///   - tab: The tab to switch to
    ///   - resetStack: If `true`, clears the navigation stack for that tab
    public func switchTab(_ tab: Tab, resetStack: Bool = false) {
        if resetStack {
            tabRouters[tab]?.popToRoot()
        }
        activeTab = tab
    }
    
    /// Switch tab and ensure a router exists for it
    /// - Parameter tab: The tab to switch to
    public func ensureRouter(for tab: Tab) {
        if tabRouters[tab] == nil {
            tabRouters[tab] = Router<Route>()
        }
        activeTab = tab
    }
    
    // MARK: - Navigation on Current Tab
    
    /// Push a route onto the current tab's stack
    /// - Parameter route: The route to navigate to
    public func push(_ route: Route) {
        currentRouter.push(route)
    }
    
    /// Pop from the current tab's stack
    public func pop() {
        currentRouter.pop()
    }
    
    /// Pop to root on the current tab
    public func popToRoot() {
        currentRouter.popToRoot()
    }
    
    /// Present a sheet on the current tab
    /// - Parameter route: The route to present
    public func presentSheet(_ route: Route) {
        currentRouter.presentSheet(route)
    }
    
    /// Dismiss sheet on the current tab
    public func dismissSheet() {
        currentRouter.dismissSheet()
    }
    
    // MARK: - Tab Persistence
    
    /// Get the current state (tab + all stacks) for saving
    public func getState() -> TabRouterState<Tab, Route> {
        TabRouterState(
            activeTab: activeTab,
            tabRouters: tabRouters
        )
    }
    
    /// Restore a previously saved state
    /// - Parameter state: The state to restore
    public func restore(_ state: TabRouterState<Tab, Route>) {
        self.activeTab = state.activeTab
        self.tabRouters = state.tabRouters
    }
}

/// Represents the complete state of a TabRouter for persistence
public struct TabRouterState<Tab: Hashable, Route: FlowRouter.Route> {
    public let activeTab: Tab
    public let tabRouters: [Tab: Router<Route>]
    
    public init(activeTab: Tab, tabRouters: [Tab: Router<Route>]) {
        self.activeTab = activeTab
        self.tabRouters = tabRouters
    }
}
