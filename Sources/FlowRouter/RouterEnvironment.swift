import SwiftUI

/// Environment key for injecting a Router into the SwiftUI environment
private struct RouterEnvironmentKey<Route: FlowRouter.Route>: EnvironmentKey {
    static var defaultValue: Router<Route>? { nil }
}

/// Environment key for injecting a TabRouter into the SwiftUI environment
private struct TabRouterEnvironmentKey<Tab: Hashable, Route: FlowRouter.Route>: EnvironmentKey {
    static var defaultValue: TabRouter<Tab, Route>? { nil }
}

// MARK: - Router Environment Extensions

extension EnvironmentValues {
    /// Access the router from the environment
    public subscript<Route: FlowRouter.Route>(routerKey: KeyPath<Self, Router<Route>?>) -> Router<Route>? {
        get { self[RouterEnvironmentKey<Route>.self] }
        set { self[RouterEnvironmentKey<Route>.self] = newValue }
    }
    
    /// Access the tab router from the environment
    public subscript<Tab: Hashable, Route: FlowRouter.Route>(
        tabRouterKey: KeyPath<Self, TabRouter<Tab, Route>?>
    ) -> TabRouter<Tab, Route>? {
        get { self[TabRouterEnvironmentKey<Tab, Route>.self] }
        set { self[TabRouterEnvironmentKey<Tab, Route>.self] = newValue }
    }
}

// MARK: - View Extensions

extension View {
    /// Inject a Router into the environment
    /// - Parameter router: The router to inject
    /// - Returns: A modified view with the router in the environment
    public func environmentRouter<Route: FlowRouter.Route>(_ router: Router<Route>) -> some View {
        environment(RouterEnvironmentKey<Route>.self, router)
    }
    
    /// Inject a TabRouter into the environment
    /// - Parameters:
    ///   - router: The tab router to inject
    /// - Returns: A modified view with the tab router in the environment
    public func environmentTabRouter<Tab: Hashable, Route: FlowRouter.Route>(
        _ router: TabRouter<Tab, Route>
    ) -> some View {
        environment(TabRouterEnvironmentKey<Tab, Route>.self, router)
    }
}

// MARK: - Router Property Wrapper

/// Property wrapper for accessing the router from the environment
@propertyWrapper
public struct EnvironmentRouter<Route: FlowRouter.Route> {
    @Environment(RouterEnvironmentKey<Route>.self) var router
    
    public var wrappedValue: Router<Route> {
        router ?? Router<Route>()
    }
}

/// Property wrapper for accessing the tab router from the environment
@propertyWrapper
public struct EnvironmentTabRouter<Tab: Hashable, Route: FlowRouter.Route> {
    @Environment(TabRouterEnvironmentKey<Tab, Route>.self) var router
    
    public var wrappedValue: TabRouter<Tab, Route> {
        router ?? TabRouter<Tab, Route>(initialTab: router?.activeTab ?? .self as! Tab)
    }
}
