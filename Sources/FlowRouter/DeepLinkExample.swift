import SwiftUI

// MARK: - Deep Link Example Routes

enum DeepLinkExampleRoute: Hashable, DeepLinkHandling {
    case home
    case profile(id: String)
    case post(id: String)
    case search(query: String)
    case settings
    
    // MARK: - DeepLinkHandling
    
    var deepLink: URL? {
        switch self {
        case .home:
            return URL(string: "flowrouter://home")
        case .profile(let id):
            return URL(string: "flowrouter://profile/\(id)")
        case .post(let id):
            return URL(string: "flowrouter://post/\(id)")
        case .search(let query):
            let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            return URL(string: "flowrouter://search?q=\(encoded)")
        case .settings:
            return URL(string: "flowrouter://settings")
        }
    }
    
    static func from(deepLink: URL) -> DeepLinkExampleRoute? {
        guard deepLink.scheme == "flowrouter" else { return nil }
        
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
        case "search":
            let components = URLComponents(url: deepLink, resolvingAgainstBaseURL: false)
            if let query = components?.queryItems?.first(where: { $0.name == "q" })?.value {
                return .search(query: query)
            }
        case "settings":
            return .settings
        default:
            break
        }
        
        return nil
    }
}

// MARK: - Deep Link Example App

public struct DeepLinkExampleApp: App {
    @StateObject private var router = Router<DeepLinkExampleRoute>()
    @StateObject private var deepLinkCoordinator: DeepLinkCoordinator<DeepLinkExampleRoute>
    
    public init() {
        let router = Router<DeepLinkExampleRoute>()
        _router = StateObject(wrappedValue: router)
        
        let coordinator = DeepLinkCoordinator(
            router: router,
            scheme: "flowrouter",
            domain: "deeplink.flowrouter.app"
        )
        _deepLinkCoordinator = StateObject(wrappedValue: coordinator)
    }
    
    public var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                DeepLinkExampleHomeView()
                    .navigationDestination(for: DeepLinkExampleRoute.self) { route in
                        destinationView(for: route)
                    }
                    .sheet(item: $router.sheetRoute) { route in
                        sheetView(for: route)
                    }
            }
            .handleDeepLinks(with: deepLinkCoordinator) { route in
                print("Deep link handled: \(route)")
            }
            .environmentRouter(router)
        }
    }
    
    @ViewBuilder
    func destinationView(for route: DeepLinkExampleRoute) -> some View {
        switch route {
        case .home:
            DeepLinkExampleHomeView()
        case .profile(let id):
            DeepLinkExampleProfileView(userId: id)
        case .post(let id):
            DeepLinkExamplePostView(postId: id)
        case .search(let query):
            DeepLinkExampleSearchView(query: query)
        case .settings:
            DeepLinkExampleSettingsView()
        }
    }
    
    @ViewBuilder
    func sheetView(for route: DeepLinkExampleRoute) -> some View {
        switch route {
        case .post(let id):
            VStack {
                HStack {
                    Text("Post \(id)")
                        .font(.headline)
                    Spacer()
                    Button("Done") {
                        router.dismissSheet()
                    }
                }
                .padding()
                Divider()
                Text("This post was opened via deep link")
                    .padding()
                Spacer()
            }
        default:
            EmptyView()
        }
    }
}

// MARK: - Example Views

struct DeepLinkExampleHomeView: View {
    @EnvironmentRouter<DeepLinkExampleRoute> var router
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Deep Link Examples")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 12) {
                Text("Tap a button to navigate via deep link")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Button(action: { router.push(.profile(id: "user123")) }) {
                    Label("Go to Profile", systemImage: "person.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                Button(action: { router.push(.post(id: "post456")) }) {
                    Label("View Post", systemImage: "doc.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                Button(action: { router.push(.search(query: "swift")) }) {
                    Label("Search Swift", systemImage: "magnifyingglass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                Button(action: { router.push(.settings) }) {
                    Label("Open Settings", systemImage: "gear")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            VStack(spacing: 12) {
                Text("Try these deep links:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                VStack(alignment: .leading, spacing: 8) {
                    DeepLinkExample(
                        title: "Profile",
                        scheme: "flowrouter://profile/abc123"
                    )
                    
                    DeepLinkExample(
                        title: "Post",
                        scheme: "flowrouter://post/xyz789"
                    )
                    
                    DeepLinkExample(
                        title: "Search",
                        scheme: "flowrouter://search?q=swiftui"
                    )
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
            .padding()
            
            Spacer()
        }
        .padding()
        .navigationTitle("Home")
    }
}

struct DeepLinkExample: View {
    let title: String
    let scheme: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
            Text(scheme)
                .font(.caption)
                .foregroundColor(.secondary)
                .monospaced()
        }
    }
}

struct DeepLinkExampleProfileView: View {
    let userId: String
    
    var body: some View {
        VStack {
            Text("Profile: \(userId)")
                .font(.headline)
            Text("Opened via deep link: flowrouter://profile/\(userId)")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Profile")
    }
}

struct DeepLinkExamplePostView: View {
    let postId: String
    
    var body: some View {
        VStack {
            Text("Post: \(postId)")
                .font(.headline)
            Text("Opened via deep link: flowrouter://post/\(postId)")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Post")
    }
}

struct DeepLinkExampleSearchView: View {
    let query: String
    
    var body: some View {
        VStack {
            Text("Search Results for: \(query)")
                .font(.headline)
            Text("Opened via deep link: flowrouter://search?q=\(query)")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Search")
    }
}

struct DeepLinkExampleSettingsView: View {
    var body: some View {
        VStack {
            Text("Settings")
                .font(.headline)
            Text("Opened via deep link: flowrouter://settings")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding()
        .navigationTitle("Settings")
    }
}
