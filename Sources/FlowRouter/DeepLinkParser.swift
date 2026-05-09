import Foundation

/// Parses and manages deep links for navigation
///
/// `DeepLinkParser` handles converting URLs (from push notifications, universal links, etc.)
/// into navigable routes and vice versa.
///
/// Usage:
/// ```swift
/// let parser = DeepLinkParser<AppRoute>()
/// 
/// if let route = parser.parse(url: pushNotificationURL) {
///     router.push(route)
/// }
/// ```
@MainActor
public class DeepLinkParser<Route: DeepLinkHandling> {
    /// Scheme prefix for deep links (e.g., "myapp://")
    public let scheme: String
    
    /// Optional domain for universal links
    public let domain: String?
    
    /// Initialize a deep link parser
    /// - Parameters:
    ///   - scheme: The custom scheme (e.g., "myapp")
    ///   - domain: Optional domain for universal links
    public init(scheme: String, domain: String? = nil) {
        self.scheme = scheme
        self.domain = domain
    }
    
    // MARK: - Parsing
    
    /// Parse a URL into a route
    /// - Parameter url: The URL to parse
    /// - Returns: A route if the URL is valid, nil otherwise
    public func parse(url: URL) -> Route? {
        // Try custom scheme first
        if url.scheme == scheme {
            return Route.from(deepLink: url)
        }
        
        // Try universal link domain
        if let domain = domain,
           url.host == domain {
            return Route.from(deepLink: url)
        }
        
        return nil
    }
    
    /// Generate a URL from a route
    /// - Parameter route: The route to convert
    /// - Returns: A URL if the route supports deep linking
    public func generate(from route: Route) -> URL? {
        route.deepLink
    }
    
    // MARK: - Batch Operations
    
    /// Parse multiple URLs, filtering out invalid ones
    /// - Parameter urls: The URLs to parse
    /// - Returns: An array of valid routes
    public func parseMultiple(_ urls: [URL]) -> [Route] {
        urls.compactMap { parse(url: $0) }
    }
}

/// Handles incoming deep links and navigates the app
@MainActor
public class DeepLinkCoordinator<Route: DeepLinkHandling> {
    let parser: DeepLinkParser<Route>
    let router: Router<Route>
    
    /// Initialize a deep link coordinator
    /// - Parameters:
    ///   - router: The router to navigate with
    ///   - scheme: The custom scheme for deep links
    ///   - domain: Optional domain for universal links
    public init(
        router: Router<Route>,
        scheme: String,
        domain: String? = nil
    ) {
        self.router = router
        self.parser = DeepLinkParser(scheme: scheme, domain: domain)
    }
    
    /// Handle an incoming deep link by navigating
    /// - Parameters:
    ///   - url: The URL to handle
    ///   - shouldResetStack: If true, clear the navigation stack before navigating
    /// - Returns: true if the URL was handled successfully
    @discardableResult
    public func handle(
        url: URL,
        shouldResetStack: Bool = false
    ) -> Bool {
        guard let route = parser.parse(url: url) else {
            return false
        }
        
        if shouldResetStack {
            router.popToRoot()
        }
        
        router.push(route)
        return true
    }
    
    /// Handle a notification that contains a deep link
    /// - Parameters:
    ///   - userInfo: The notification payload
    ///   - urlKey: The key in the payload containing the URL (default: "url")
    /// - Returns: true if a deep link was found and handled
    @discardableResult
    public func handleNotification(
        userInfo: [AnyHashable: Any],
        urlKey: String = "url"
    ) -> Bool {
        guard let urlString = userInfo[urlKey] as? String,
              let url = URL(string: urlString) else {
            return false
        }
        
        return handle(url: url, shouldResetStack: true)
    }
}

/// Extension for common deep link patterns
extension DeepLinkParser {
    /// Parse a path-based deep link
    /// Example: "profile/abc123" from "myapp://profile/abc123"
    /// - Parameter url: The URL to parse
    /// - Returns: Path components
    public func pathComponents(from url: URL) -> [String] {
        let path = url.path
        return path
            .split(separator: "/")
            .map(String.init)
            .filter { !$0.isEmpty }
    }
    
    /// Parse query parameters from a deep link
    /// Example: "?tab=home&id=123" from "myapp://settings?tab=home&id=123"
    /// - Parameter url: The URL to parse
    /// - Returns: Dictionary of query parameters
    public func queryParameters(from url: URL) -> [String: String] {
        guard let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else {
            return [:]
        }
        
        var params: [String: String] = [:]
        for item in queryItems {
            params[item.name] = item.value
        }
        return params
    }
}
