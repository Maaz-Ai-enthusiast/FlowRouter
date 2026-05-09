import SwiftUI

/// A wrapper view that integrates Router with SwiftUI's NavigationStack and sheet/fullScreenCover modifiers.
///
/// `RouterView` binds the Router's published properties to NavigationStack and presentation modifiers,
/// providing a cohesive navigation experience.
///
/// Usage:
/// ```swift
/// RouterView(router: router) {
///     HomeView()
///         .navigationDestination(for: AppRoute.self) { route in
///             destinationView(for: route)
///         }
/// } sheetDestination: { route in
///     sheetView(for: route)
/// }
/// ```
public struct RouterView<Route: FlowRouter.Route, Content: View, SheetContent: View, FullScreenContent: View>: View {
    @ObservedObject var router: Router<Route>
    
    let content: () -> Content
    let sheetDestination: ((Route) -> SheetContent)?
    let fullScreenDestination: ((Route) -> FullScreenContent)?
    
    /// Initialize RouterView with custom sheet and full screen cover destinations
    public init(
        router: Router<Route>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder sheetDestination: @escaping (Route) -> SheetContent,
        @ViewBuilder fullScreenDestination: @escaping (Route) -> FullScreenContent
    ) {
        self.router = router
        self.content = content
        self.sheetDestination = sheetDestination
        self.fullScreenDestination = fullScreenDestination
    }
    
    public var body: some View {
        NavigationStack(path: $router.path) {
            content()
                .sheet(item: $router.sheetRoute) { route in
                    sheetDestination?(route)
                }
                .fullScreenCover(item: $router.fullScreenCoverRoute) { route in
                    fullScreenDestination?(route)
                }
        }
    }
}

// MARK: - Convenience Initializers

extension RouterView where SheetContent == EmptyView, FullScreenContent == EmptyView {
    /// Initialize RouterView without custom sheet or full screen destinations
    public init(
        router: Router<Route>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.router = router
        self.content = content
        self.sheetDestination = nil
        self.fullScreenDestination = nil
    }
}

extension RouterView where FullScreenContent == EmptyView {
    /// Initialize RouterView with only sheet destination
    public init(
        router: Router<Route>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder sheetDestination: @escaping (Route) -> SheetContent
    ) {
        self.router = router
        self.content = content
        self.sheetDestination = sheetDestination
        self.fullScreenDestination = nil
    }
}

extension RouterView where SheetContent == EmptyView {
    /// Initialize RouterView with only full screen cover destination
    public init(
        router: Router<Route>,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder fullScreenDestination: @escaping (Route) -> FullScreenContent
    ) {
        self.router = router
        self.content = content
        self.sheetDestination = nil
        self.fullScreenDestination = fullScreenDestination
    }
}
