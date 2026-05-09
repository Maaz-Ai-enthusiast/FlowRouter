import SwiftUI

/// Helper view modifier for handling deep links
public struct DeepLinkHandler<Route: DeepLinkHandling>: ViewModifier {
    let coordinator: DeepLinkCoordinator<Route>
    let onDeepLink: ((Route) -> Void)?
    
    public init(
        coordinator: DeepLinkCoordinator<Route>,
        onDeepLink: ((Route) -> Void)? = nil
    ) {
        self.coordinator = coordinator
        self.onDeepLink = onDeepLink
    }
    
    public func body(content: Content) -> some View {
        content
            .onOpenURL { url in
                if let route = coordinator.parser.parse(url: url) {
                    coordinator.router.push(route)
                    onDeepLink?(route)
                }
            }
    }
}

extension View {
    /// Add deep link handling to a view
    /// - Parameters:
    ///   - coordinator: The deep link coordinator
    ///   - onDeepLink: Optional callback when a deep link is handled
    /// - Returns: A modified view with deep link handling
    public func handleDeepLinks<Route: DeepLinkHandling>(
        with coordinator: DeepLinkCoordinator<Route>,
        onDeepLink: ((Route) -> Void)? = nil
    ) -> some View {
        modifier(DeepLinkHandler(coordinator: coordinator, onDeepLink: onDeepLink))
    }
}
