//
//  FinBoxLendingTests.swift
//  FinBoxLendingTests
//
//  Created by Ashutosh Jena on 19/11/23.
//

import WebKit
import XCTest
@testable import FinBoxLending

final class FinBoxLendingTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

}

final class WebViewCoordinatorTests: XCTestCase {

    func testAppDeeplinksOpenExternally() {
        let urls = [
            "jiofinance://in.jfs.jiofinance/jfs_valueBack_pdp",
            "JIOFINANCE://in.jfs.jiofinance/jfs_valueBack_pdp",
            "upi://pay?pa=test@upi",
            "tel:1234567890",
            "mailto:test@example.com",
        ]
        for string in urls {
            XCTAssertTrue(WebViewCoordinator.shouldOpenExternally(URL(string: string)!), string)
        }
    }

    func testWebViewSchemesLoadInWebView() {
        let urls = [
            "https://lendingwebuat.finbox.in/session/abc",
            "http://example.com",
            "about:blank",
            "about:srcdoc",
            "blob:https://lendingwebuat.finbox.in/1234",
            "data:application/pdf;base64,AAAA",
        ]
        for string in urls {
            XCTAssertFalse(WebViewCoordinator.shouldOpenExternally(URL(string: string)!), string)
        }
    }

    /// The timeout page is loaded with `loadHTMLString(_:baseURL: nil)`, which navigates to `about:blank`
    /// through `decidePolicyFor`. It must still be allowed to load.
    func testHtmlStringLoadIsNotCancelled() {
        let coordinator = RecordingCoordinator()
        let finished = expectation(description: "HTML string finished loading")
        coordinator.onFinish = { finished.fulfill() }

        let webView = WKWebView(frame: .zero)
        webView.navigationDelegate = coordinator
        webView.loadHTMLString("<html><body>Something went wrong!</body></html>", baseURL: nil)

        withExtendedLifetime(webView) {
            wait(for: [finished], timeout: 10)
        }
        XCTAssertTrue(coordinator.decidedUrls.contains("about:blank"), "\(coordinator.decidedUrls)")
    }
}

private final class RecordingCoordinator: WebViewCoordinator {
    var decidedUrls: [String] = []
    var onFinish: (() -> Void)?

    override func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decidedUrls.append(navigationAction.request.url?.absoluteString ?? "")
        super.webView(webView, decidePolicyFor: navigationAction, decisionHandler: decisionHandler)
    }

    override func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        super.webView(webView, didFinish: navigation)
        onFinish?()
    }
}
