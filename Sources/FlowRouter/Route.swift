import Foundation

/// A protocol that represents a navigable route in the app.
/// 
/// Conform to this protocol to define your app's navigation destinations.
/// Routes must be `Hashable` so they can be stored in NavigationStack's path.
///
/// Example:
/// ```swift
/// enum AppRoute: Hashable {
///     case home
///     case profile(id: String)
///     case settings
/// }
/// ```
public protocol Route: Hashable, Codable {
    /// Optional deep link representation for this route
    var deepLink: String? { get }
}

/// Default implementation of Route protocol with empty deep link
extension Route {
    public var deepLink: String? {
        nil
    }
}
