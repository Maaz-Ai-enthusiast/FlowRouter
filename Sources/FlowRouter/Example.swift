import SwiftUI

// MARK: - Route Definitions

enum TabBarRoute: Hashable {
    case home
    case profile
    case settings
}

enum HomeRoute: Hashable {
    case feed
    case postDetail(id: String)
    case userProfile(id: String)
}

enum ProfileRoute: Hashable {
    case main
    case edit
    case followers
    case following
}

// MARK: - Example App

/// Example SwiftUI app demonstrating FlowRouter with tab navigation
public struct FlowRouterExampleApp: App {
    @StateObject private var homeRouter = Router<HomeRoute>()
    @StateObject private var profileRouter = Router<ProfileRoute>()
    @StateObject private var tabRouter = TabRouter<TabBarRoute, HomeRoute>(initialTab: .home)
    
    public init() {}
    
    public var body: some Scene {
        WindowGroup {
            TabView(selection: $tabRouter.activeTab) {
                // Home Tab
                NavigationStack(path: $homeRouter.path) {
                    HomeView()
                        .navigationDestination(for: HomeRoute.self) { route in
                            homeDestinationView(for: route)
                        }
                        .sheet(item: $homeRouter.sheetRoute) { route in
                            homeSheetView(for: route)
                        }
                }
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(TabBarRoute.home)
                .environmentRouter(homeRouter)
                
                // Profile Tab
                NavigationStack(path: $profileRouter.path) {
                    ProfileView()
                        .navigationDestination(for: ProfileRoute.self) { route in
                            profileDestinationView(for: route)
                        }
                }
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(TabBarRoute.profile)
                .environmentRouter(profileRouter)
                
                // Settings Tab
                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gear")
                    }
                    .tag(TabBarRoute.settings)
            }
        }
    }
    
    // MARK: - Home Destinations
    
    @ViewBuilder
    func homeDestinationView(for route: HomeRoute) -> some View {
        switch route {
        case .feed:
            FeedView()
        case .postDetail(let id):
            PostDetailView(postId: id)
        case .userProfile(let id):
            UserProfileView(userId: id)
        }
    }
    
    @ViewBuilder
    func homeSheetView(for route: HomeRoute) -> some View {
        switch route {
        case .postDetail(let id):
            VStack {
                HStack {
                    Text("Post \(id)")
                        .font(.headline)
                    Spacer()
                    Button("Done") {
                        homeRouter.dismissSheet()
                    }
                }
                .padding()
                Divider()
                Text("Post content goes here")
                    .padding()
                Spacer()
            }
        default:
            EmptyView()
        }
    }
    
    // MARK: - Profile Destinations
    
    @ViewBuilder
    func profileDestinationView(for route: ProfileRoute) -> some View {
        switch route {
        case .main:
            ProfileView()
        case .edit:
            EditProfileView()
        case .followers:
            FollowersView()
        case .following:
            FollowingView()
        }
    }
}

// MARK: - View Stubs

struct HomeView: View {
    @EnvironmentRouter<HomeRoute> var router
    
    var body: some View {
        VStack {
            Text("Home View")
                .font(.largeTitle)
            
            Button("View Post") {
                router.push(.postDetail(id: "123"))
            }
            .padding()
            
            Button("View User Profile") {
                router.push(.userProfile(id: "user456"))
            }
            .padding()
            
            Button("Show in Sheet") {
                router.presentSheet(.postDetail(id: "789"))
            }
            .padding()
        }
    }
}

struct FeedView: View {
    var body: some View {
        Text("Feed View")
    }
}

struct PostDetailView: View {
    let postId: String
    
    var body: some View {
        VStack {
            Text("Post Detail: \(postId)")
                .font(.headline)
            Spacer()
        }
        .navigationTitle("Post")
    }
}

struct UserProfileView: View {
    let userId: String
    
    var body: some View {
        VStack {
            Text("User Profile: \(userId)")
                .font(.headline)
            Spacer()
        }
        .navigationTitle("User")
    }
}

struct ProfileView: View {
    @EnvironmentRouter<ProfileRoute> var router
    
    var body: some View {
        VStack {
            Text("My Profile")
                .font(.largeTitle)
            
            Button("Edit Profile") {
                router.push(.edit)
            }
            .padding()
            
            Button("View Followers") {
                router.push(.followers)
            }
            .padding()
        }
    }
}

struct EditProfileView: View {
    var body: some View {
        VStack {
            Text("Edit Profile")
                .font(.headline)
            Spacer()
        }
        .navigationTitle("Edit")
    }
}

struct FollowersView: View {
    var body: some View {
        VStack {
            Text("Followers")
                .font(.headline)
            Spacer()
        }
        .navigationTitle("Followers")
    }
}

struct FollowingView: View {
    var body: some View {
        VStack {
            Text("Following")
                .font(.headline)
            Spacer()
        }
        .navigationTitle("Following")
    }
}

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Text("Settings")
                    .font(.largeTitle)
                Spacer()
            }
        }
    }
}
