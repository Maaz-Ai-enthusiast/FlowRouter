import SwiftUI

/// Extensions for easier navigation using FlowRouter routes
extension View {
    /// Create a navigation link that uses the router
    /// - Parameters:
    ///   - label: The label for the navigation link
    ///   - route: The route to navigate to
    ///   - router: The router to use for navigation
    /// - Returns: A button that navigates when tapped
    public func navigationButton<Route: FlowRouter.Route>(
        _ label: String,
        to route: Route,
        in router: Router<Route>
    ) -> some View {
        Button(label) {
            router.push(route)
        }
    }
    
    /// Create a sheet presentation button using the router
    /// - Parameters:
    ///   - label: The label for the button
    ///   - route: The route to present as a sheet
    ///   - router: The router to use
    /// - Returns: A button that presents the sheet when tapped
    public func sheetButton<Route: FlowRouter.Route>(
        _ label: String,
        to route: Route,
        in router: Router<Route>
    ) -> some View {
        Button(label) {
            router.presentSheet(route)
        }
    }
}

/// Navigation history tracker for analytics and debugging
@MainActor
public class NavigationHistory<Route: FlowRouter.Route>: ObservableObject {
    @Published public private(set) var events: [NavigationEvent<Route>] = []
    
    private let maxEvents: Int
    
    /// Initialize a navigation history tracker
    /// - Parameter maxEvents: Maximum number of events to keep (default: 100)
    public init(maxEvents: Int = 100) {
        self.maxEvents = maxEvents
    }
    
    /// Record a navigation event
    /// - Parameters:
    ///   - type: The type of navigation event
    ///   - route: The route involved in the event
    public func record(_ type: NavigationEventType, route: Route) {
        let event = NavigationEvent(type: type, route: route, timestamp: Date())
        events.append(event)
        
        // Keep history size bounded
        if events.count > maxEvents {
            events.removeFirst()
        }
    }
    
    /// Clear all recorded events
    public func clear() {
        events.removeAll()
    }
}

/// Represents a single navigation event
public struct NavigationEvent<Route: FlowRouter.Route> {
    public let type: NavigationEventType
    public let route: Route
    public let timestamp: Date
}

/// Types of navigation events
public enum NavigationEventType: String {
    case push
    case pop
    case popToRoot
    case sheetPresented
    case sheetDismissed
    case fullScreenPresented
    case fullScreenDismissed
    case pathChanged
}

/// Extension to Router for history tracking
extension Router {
    /// Create a history tracker bound to this router
    /// - Returns: A NavigationHistory instance
    public func createHistoryTracker() -> NavigationHistory<Route> {
        NavigationHistory<Route>()
    }
}
