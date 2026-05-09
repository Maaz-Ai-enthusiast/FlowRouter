import Foundation

// MARK: - Test Deep Link Route

enum TestDeepLinkRoute: Hashable, DeepLinkHandling {
    case home
    case profile(id: String)
    case settings
    
    var deepLink: URL? {
        switch self {
        case .home:
            return URL(string: "testapp://home")
        case .profile(let id):
            return URL(string: "testapp://profile/\(id)")
        case .settings:
            return URL(string: "testapp://settings")
        }
    }
    
    static func from(deepLink: URL) -> TestDeepLinkRoute? {
        guard deepLink.scheme == "testapp" else { return nil }
        
        let host = deepLink.host ?? ""
        let pathComponents = deepLink.pathComponents
        
        switch host {
        case "home":
            return .home
        case "profile":
            if pathComponents.count > 1 {
                return .profile(id: pathComponents[1])
            }
        case "settings":
            return .settings
        default:
            break
        }
        
        return nil
    }
}

// MARK: - DeepLinkParser Tests

import XCTest
@testable import FlowRouter

class DeepLinkParserTests: XCTestCase {
    var parser: DeepLinkParser<TestDeepLinkRoute>!
    
    override func setUp() {
        super.setUp()
        parser = DeepLinkParser(scheme: "testapp", domain: "example.com")
    }
    
    override func tearDown() {
        parser = nil
        super.tearDown()
    }
    
    // MARK: - Parsing Tests
    
    func testParseHome() {
        let url = URL(string: "testapp://home")!
        let route = parser.parse(url: url)
        XCTAssertEqual(route, .home)
    }
    
    func testParseProfile() {
        let url = URL(string: "testapp://profile/user123")!
        let route = parser.parse(url: url)
        XCTAssertEqual(route, .profile(id: "user123"))
    }
    
    func testParseSettings() {
        let url = URL(string: "testapp://settings")!
        let route = parser.parse(url: url)
        XCTAssertEqual(route, .settings)
    }
    
    func testParseInvalidScheme() {
        let url = URL(string: "wrongapp://home")!
        let route = parser.parse(url: url)
        XCTAssertNil(route)
    }
    
    func testParseInvalidPath() {
        let url = URL(string: "testapp://invalid")!
        let route = parser.parse(url: url)
        XCTAssertNil(route)
    }
    
    // MARK: - Generation Tests
    
    func testGenerateHome() {
        let route = TestDeepLinkRoute.home
        let url = parser.generate(from: route)
        XCTAssertEqual(url?.absoluteString, "testapp://home")
    }
    
    func testGenerateProfile() {
        let route = TestDeepLinkRoute.profile(id: "user456")
        let url = parser.generate(from: route)
        XCTAssertEqual(url?.absoluteString, "testapp://profile/user456")
    }
    
    // MARK: - Batch Operations
    
    func testParseMultiple() {
        let urls = [
            URL(string: "testapp://home")!,
            URL(string: "testapp://profile/user123")!,
            URL(string: "testapp://settings")!
        ]
        
        let routes = parser.parseMultiple(urls)
        XCTAssertEqual(routes.count, 3)
        XCTAssertEqual(routes[0], .home)
        XCTAssertEqual(routes[1], .profile(id: "user123"))
        XCTAssertEqual(routes[2], .settings)
    }
    
    func testParseMultipleWithInvalid() {
        let urls = [
            URL(string: "testapp://home")!,
            URL(string: "wrongapp://home")!,
            URL(string: "testapp://profile/user123")!
        ]
        
        let routes = parser.parseMultiple(urls)
        XCTAssertEqual(routes.count, 2)
    }
    
    // MARK: - Path Components Tests
    
    func testPathComponents() {
        let url = URL(string: "testapp://profile/user123/posts/456")!
        let components = parser.pathComponents(from: url)
        XCTAssertEqual(components, ["profile", "user123", "posts", "456"])
    }
    
    func testEmptyPathComponents() {
        let url = URL(string: "testapp://home")!
        let components = parser.pathComponents(from: url)
        XCTAssertEqual(components, ["home"])
    }
    
    // MARK: - Query Parameters Tests
    
    func testQueryParameters() {
        let url = URL(string: "testapp://search?q=swift&page=1")!
        let params = parser.queryParameters(from: url)
        XCTAssertEqual(params["q"], "swift")
        XCTAssertEqual(params["page"], "1")
    }
    
    func testEmptyQueryParameters() {
        let url = URL(string: "testapp://home")!
        let params = parser.queryParameters(from: url)
        XCTAssertTrue(params.isEmpty)
    }
}

// MARK: - DeepLinkCoordinator Tests

class DeepLinkCoordinatorTests: XCTestCase {
    var router: Router<TestDeepLinkRoute>!
    var coordinator: DeepLinkCoordinator<TestDeepLinkRoute>!
    
    override func setUp() {
        super.setUp()
        router = Router<TestDeepLinkRoute>()
        coordinator = DeepLinkCoordinator(router: router, scheme: "testapp")
    }
    
    override func tearDown() {
        router = nil
        coordinator = nil
        super.tearDown()
    }
    
    // MARK: - Deep Link Handling
    
    func testHandleValidDeepLink() {
        let url = URL(string: "testapp://profile/user123")!
        let handled = coordinator.handle(url: url)
        
        XCTAssertTrue(handled)
        XCTAssertEqual(router.path, [.profile(id: "user123")])
    }
    
    func testHandleInvalidDeepLink() {
        let url = URL(string: "wrongapp://home")!
        let handled = coordinator.handle(url: url)
        
        XCTAssertFalse(handled)
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testHandleDeepLinkResetStack() {
        router.path = [.home, .settings]
        
        let url = URL(string: "testapp://profile/user123")!
        coordinator.handle(url: url, shouldResetStack: true)
        
        XCTAssertEqual(router.path, [.profile(id: "user123")])
    }
    
    func testHandleDeepLinkPreservesStack() {
        router.path = [.home]
        
        let url = URL(string: "testapp://profile/user123")!
        coordinator.handle(url: url, shouldResetStack: false)
        
        XCTAssertEqual(router.path, [.home, .profile(id: "user123")])
    }
    
    // MARK: - Notification Handling
    
    func testHandleNotificationWithValidURL() {
        let userInfo: [AnyHashable: Any] = [
            "url": "testapp://profile/user123"
        ]
        
        let handled = coordinator.handleNotification(userInfo: userInfo)
        XCTAssertTrue(handled)
        XCTAssertEqual(router.path, [.profile(id: "user123")])
    }
    
    func testHandleNotificationWithMissingURL() {
        let userInfo: [AnyHashable: Any] = [
            "title": "Test Notification"
        ]
        
        let handled = coordinator.handleNotification(userInfo: userInfo)
        XCTAssertFalse(handled)
    }
    
    func testHandleNotificationWithCustomKey() {
        let userInfo: [AnyHashable: Any] = [
            "deepLink": "testapp://settings"
        ]
        
        let handled = coordinator.handleNotification(userInfo: userInfo, urlKey: "deepLink")
        XCTAssertTrue(handled)
        XCTAssertEqual(router.path, [.settings])
    }
    
    func testHandleNotificationResetsStack() {
        router.path = [.home, .settings]
        
        let userInfo: [AnyHashable: Any] = [
            "url": "testapp://profile/user123"
        ]
        
        coordinator.handleNotification(userInfo: userInfo)
        XCTAssertEqual(router.path, [.profile(id: "user123")])
    }
}

// MARK: - DeepLinkHandling Protocol Tests

class DeepLinkHandlingTests: XCTestCase {
    func testDeepLinkBidirectional() {
        let route = TestDeepLinkRoute.profile(id: "user789")
        
        guard let url = route.deepLink else {
            XCTFail("deepLink should not be nil")
            return
        }
        
        let parsedRoute = TestDeepLinkRoute.from(deepLink: url)
        XCTAssertEqual(route, parsedRoute)
    }
    
    func testAllRoutesBidirectional() {
        let routes: [TestDeepLinkRoute] = [.home, .profile(id: "123"), .settings]
        
        for route in routes {
            guard let url = route.deepLink else {
                XCTFail("deepLink for \(route) should not be nil")
                continue
            }
            
            let parsedRoute = TestDeepLinkRoute.from(deepLink: url)
            XCTAssertEqual(route, parsedRoute, "Round-trip failed for \(route)")
        }
    }
}
