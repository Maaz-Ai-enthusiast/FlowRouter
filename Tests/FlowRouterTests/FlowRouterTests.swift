import XCTest
@testable import FlowRouter

// MARK: - Test Route

enum TestRoute: Hashable {
    case home
    case detail(id: String)
    case settings
}

// MARK: - Router Tests

class RouterTests: XCTestCase {
    var router: Router<TestRoute>!
    
    override func setUp() {
        super.setUp()
        router = Router<TestRoute>()
    }
    
    override func tearDown() {
        router = nil
        super.tearDown()
    }
    
    // MARK: - Navigation Tests
    
    func testPush() {
        router.push(.home)
        XCTAssertEqual(router.path, [.home])
        
        router.push(.detail(id: "123"))
        XCTAssertEqual(router.path, [.home, .detail(id: "123")])
    }
    
    func testPop() {
        router.path = [.home, .detail(id: "123")]
        router.pop()
        XCTAssertEqual(router.path, [.home])
    }
    
    func testPopWhenEmpty() {
        XCTAssertTrue(router.path.isEmpty)
        router.pop() // Should not crash
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testPopToDepth() {
        router.path = [.home, .detail(id: "1"), .detail(id: "2"), .settings]
        router.pop(to: 2)
        XCTAssertEqual(router.path, [.home, .detail(id: "1")])
    }
    
    func testPopToRoot() {
        router.path = [.home, .detail(id: "123"), .settings]
        router.popToRoot()
        XCTAssertTrue(router.path.isEmpty)
    }
    
    func testSetPath() {
        let newPath: [TestRoute] = [.home, .detail(id: "456")]
        router.setPath(newPath)
        XCTAssertEqual(router.path, newPath)
    }
    
    // MARK: - Sheet Tests
    
    func testPresentSheet() {
        router.presentSheet(.settings)
        XCTAssertEqual(router.sheetRoute, .settings)
    }
    
    func testDismissSheet() {
        router.sheetRoute = .settings
        router.dismissSheet()
        XCTAssertNil(router.sheetRoute)
    }
    
    // MARK: - FullScreenCover Tests
    
    func testPresentFullScreenCover() {
        router.presentFullScreenCover(.settings)
        XCTAssertEqual(router.fullScreenCoverRoute, .settings)
    }
    
    func testDismissFullScreenCover() {
        router.fullScreenCoverRoute = .settings
        router.dismissFullScreenCover()
        XCTAssertNil(router.fullScreenCoverRoute)
    }
    
    // MARK: - State Tests
    
    func testContains() {
        router.path = [.home, .detail(id: "123")]
        XCTAssertTrue(router.contains(.home))
        XCTAssertTrue(router.contains(.detail(id: "123")))
        XCTAssertFalse(router.contains(.settings))
    }
    
    func testDepth() {
        XCTAssertEqual(router.depth, 0)
        
        router.path = [.home, .detail(id: "123"), .settings]
        XCTAssertEqual(router.depth, 3)
    }
    
    // MARK: - Initialization Tests
    
    func testInitialPath() {
        let initialPath: [TestRoute] = [.home, .detail(id: "123")]
        router = Router<TestRoute>(initialPath: initialPath)
        XCTAssertEqual(router.path, initialPath)
    }
    
    func testInitialSheet() {
        router = Router<TestRoute>(initialSheet: .settings)
        XCTAssertEqual(router.sheetRoute, .settings)
    }
    
    func testInitialFullScreenCover() {
        router = Router<TestRoute>(initialFullScreenCover: .settings)
        XCTAssertEqual(router.fullScreenCoverRoute, .settings)
    }
}

// MARK: - TabRouter Tests

enum TestTab: Hashable {
    case home, profile, settings
}

class TabRouterTests: XCTestCase {
    var tabRouter: TabRouter<TestTab, TestRoute>!
    var homeRouter: Router<TestRoute>!
    var profileRouter: Router<TestRoute>!
    
    override func setUp() {
        super.setUp()
        tabRouter = TabRouter<TestTab, TestRoute>(initialTab: .home)
        homeRouter = Router<TestRoute>()
        profileRouter = Router<TestRoute>()
        
        tabRouter.registerRouter(homeRouter, for: .home)
        tabRouter.registerRouter(profileRouter, for: .profile)
    }
    
    override func tearDown() {
        tabRouter = nil
        homeRouter = nil
        profileRouter = nil
        super.tearDown()
    }
    
    // MARK: - Tab Management Tests
    
    func testInitialTab() {
        XCTAssertEqual(tabRouter.activeTab, .home)
    }
    
    func testSwitchTab() {
        tabRouter.switchTab(.profile)
        XCTAssertEqual(tabRouter.activeTab, .profile)
    }
    
    func testSwitchTabWithReset() {
        homeRouter.path = [.home, .detail(id: "123")]
        tabRouter.switchTab(.home, resetStack: true)
        XCTAssertTrue(homeRouter.path.isEmpty)
    }
    
    func testEnsureRouter() {
        tabRouter.ensureRouter(for: .settings)
        XCTAssertNotNil(tabRouter.tabRouters[.settings])
        XCTAssertEqual(tabRouter.activeTab, .settings)
    }
    
    // MARK: - Navigation Delegation Tests
    
    func testPushOnCurrentTab() {
        tabRouter.push(.home)
        XCTAssertEqual(homeRouter.path, [.home])
        
        tabRouter.switchTab(.profile)
        tabRouter.push(.detail(id: "456"))
        XCTAssertEqual(profileRouter.path, [.detail(id: "456")])
    }
    
    func testPopOnCurrentTab() {
        homeRouter.path = [.home, .detail(id: "123")]
        tabRouter.pop()
        XCTAssertEqual(homeRouter.path, [.home])
    }
    
    // MARK: - State Persistence Tests
    
    func testGetState() {
        homeRouter.path = [.home, .detail(id: "123")]
        tabRouter.switchTab(.profile)
        
        let state = tabRouter.getState()
        XCTAssertEqual(state.activeTab, .profile)
        XCTAssertNotNil(state.tabRouters[.home])
    }
    
    func testRestoreState() {
        homeRouter.path = [.home, .detail(id: "123")]
        let state = tabRouter.getState()
        
        // Create new TabRouter and restore
        let newTabRouter = TabRouter<TestTab, TestRoute>(initialTab: .home)
        newTabRouter.restore(state)
        
        XCTAssertEqual(newTabRouter.activeTab, .profile)
        XCTAssertEqual(newTabRouter.tabRouters[.home]?.path, [.home, .detail(id: "123")])
    }
}

// MARK: - NavigationHistory Tests

class NavigationHistoryTests: XCTestCase {
    var history: NavigationHistory<TestRoute>!
    
    override func setUp() {
        super.setUp()
        history = NavigationHistory<TestRoute>()
    }
    
    override func tearDown() {
        history = nil
        super.tearDown()
    }
    
    func testRecordEvent() {
        history.record(.push, route: .home)
        XCTAssertEqual(history.events.count, 1)
        XCTAssertEqual(history.events[0].type, .push)
        XCTAssertEqual(history.events[0].route, .home)
    }
    
    func testMaxEventsLimit() {
        let history = NavigationHistory<TestRoute>(maxEvents: 5)
        
        for i in 0..<10 {
            history.record(.push, route: i % 2 == 0 ? .home : .settings)
        }
        
        XCTAssertEqual(history.events.count, 5)
    }
    
    func testClearHistory() {
        history.record(.push, route: .home)
        history.record(.pop, route: .home)
        XCTAssertEqual(history.events.count, 2)
        
        history.clear()
        XCTAssertEqual(history.events.count, 0)
    }
}
