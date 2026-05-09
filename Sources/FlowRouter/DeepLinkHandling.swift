import Foundation

/// Protocol for handling deep links from URLs (push notifications, etc.)
/// 
/// Implement this protocol to enable bidirectional conversion between URLs and routes.
/// Example:
/// ```swift
/// extension AppRoute: DeepLinkHandling {
///     var deepLink: URL? {
///         switch self {
///         case .profile(let id):
///             return URL(string: "myapp://profile/\(id)")
///         case .settings:
///             return URL(string: "myapp://settings")
///         default:
///             return nil
///         }
///     }
///     
///     static func from(deepLink: URL) -> AppRoute? {
///         // Parse URL and return route
///     }
/// }
/// ```
public protocol DeepLinkHandling: Route {
    /// Convert this route to a deep link URL
    var deepLink: URL? { get }
    
    /// Create a route from a deep link URL
    /// - Parameter deepLink: The URL to parse
    /// - Returns: A route if the URL is valid for this type, nil otherwise
    static func from(deepLink: URL) -> Self?
}

/// Default implementation of DeepLinkHandling
extension DeepLinkHandling {
    public var deepLink: URL? {
        nil
    }
    
    public static func from(deepLink: URL) -> Self? {
        nil
    }
}
