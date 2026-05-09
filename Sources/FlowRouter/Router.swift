import Foundation
import SwiftUI

/// Main router object that manages navigation state for the app.
/// 
/// `Router` is an `ObservableObject` that wraps SwiftUI's `NavigationStack` path concept
/// with strong typing, and adds sheet/fullScreenCover coordination that NavigationStack
/// doesn't natively handle.
///
/// Usage:
/// ```swift
/// @StateObject var router = Router<AppRoute>()
/// 
/// var body: some View {
///     NavigationStack(path: $router.path) {
///         // Your content
///     }
///     .sheet(item: $router.sheetRoute) { route in
///         // Handle sheet
///     }
/// }
/// ```
@MainActor
public class Router<Route: FlowRouter.Route>: ObservableObject {
    /// The navigation path for NavigationStack
    @Published public var path: [Route] = []
    
    /// The current sheet route, if one is presented
    @Published public var sheetRoute: Route? = nil
    
    /// The current fullScreenCover route, if one is presented
    @Published public var fullScreenCoverRoute: Route? = nil
    
    /// Initialize a new Router with optional initial state
    /// - Parameters:
    ///   - initialPath: Starting navigation path
    ///   - initialSheet: Starting sheet route
    ///   - initialFullScreenCover: Starting fullScreenCover route
    public init(
        initialPath: [Route] = [],
        initialSheet: Route? = nil,
        initialFullScreenCover: Route? = nil
    ) {
        self.path = initialPath
        self.sheetRoute = initialSheet
        self.fullScreenCoverRoute = initialFullScreenCover
    }
    
    // MARK: - Navigation
    
    /// Push a route onto the navigation path
    /// - Parameter route: The route to navigate to
    public func push(_ route: Route) {
        path.append(route)
    }
    
    /// Pop the last route from the navigation path
    public func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    /// Pop to a specific depth in the navigation stack
    /// - Parameter depth: Number of routes to pop
    public func pop(to depth: Int) {
        let targetCount = max(0, path.count - depth)
        path = Array(path.prefix(targetCount))
    }
    
    /// Clear the entire navigation path
    public func popToRoot() {
        path.removeAll()
    }
    
    /// Replace the current path with a new one
    /// - Parameter path: The new navigation path
    public func setPath(_ path: [Route]) {
        self.path = path
    }
    
    // MARK: - Sheet Navigation
    
    /// Present a route as a sheet
    /// - Parameter route: The route to present
    public func presentSheet(_ route: Route) {
        sheetRoute = route
    }
    
    /// Dismiss the currently presented sheet
    public func dismissSheet() {
        sheetRoute = nil
    }
    
    // MARK: - Full Screen Cover Navigation
    
    /// Present a route as a full screen cover
    /// - Parameter route: The route to present
    public func presentFullScreenCover(_ route: Route) {
        fullScreenCoverRoute = route
    }
    
    /// Dismiss the currently presented full screen cover
    public func dismissFullScreenCover() {
        fullScreenCoverRoute = nil
    }
    
    // MARK: - State Management
    
    /// Check if the navigation path contains a specific route
    /// - Parameter route: The route to check for
    /// - Returns: `true` if the route is in the path
    public func contains(_ route: Route) -> Bool {
        path.contains(route)
    }
    
    /// Get the current depth of the navigation stack
    public var depth: Int {
        path.count
    }
}
