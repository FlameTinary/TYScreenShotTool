import CoreGraphics
import XCTest
@testable import TShot

final class AIProBackendClientTests: XCTestCase {

    func test_defaultBackendURLFollowsBuildConfiguration() {
        #if DEBUG
        XCTAssertEqual(AppSettings.backendBaseURLDefaultValue, "http://127.0.0.1:8787")
        #else
        XCTAssertEqual(AppSettings.backendBaseURLDefaultValue, "https://tshot-ai-backend.tshot.workers.dev")
        #endif
    }

    func test_defaultBaseURLUsesConfiguredBackendURL() {
        let defaults = UserDefaults.makeIsolated()
        defaults.set("https://staging.example.com/api", forKey: AppSettings.backendBaseURLKey)

        let url = AIProBackendClient.defaultBaseURL(userDefaults: defaults)

        XCTAssertEqual(url.absoluteString, "https://staging.example.com/api")
    }

    func test_defaultBaseURLFallsBackWhenConfiguredURLIsInvalid() {
        let defaults = UserDefaults.makeIsolated()
        defaults.set("not a url", forKey: AppSettings.backendBaseURLKey)

        let url = AIProBackendClient.defaultBaseURL(userDefaults: defaults)

        XCTAssertEqual(url.absoluteString, AppSettings.backendBaseURLDefaultValue)
    }

    func test_logoutAndDeleteAccountSendExpectedRequestsWithBearerToken() async throws {
        let defaults = UserDefaults.makeIsolated()
        let keychainService = "com.sheldon.TShot.tests.backendClient.\(UUID().uuidString)"
        let sessionManager = AIProSessionManager(userDefaults: defaults, keychainService: keychainService)
        let userID = "44444444-4444-4444-8444-444444444444"
        sessionManager.saveSession(token: "bearer-xyz", userID: userID)
        defer { sessionManager.signOut() }

        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: config)
        let client = AIProBackendClient(
            session: session,
            sessionManager: sessionManager,
            baseURL: URL(string: "https://mock.tshot.test")!
        )

        var recordedRequests: [(method: String?, path: String?, auth: String?)] = []
        MockURLProtocol.handler = { request in
            recordedRequests.append((
                request.httpMethod,
                request.url?.path,
                request.value(forHTTPHeaderField: "Authorization")
            ))
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data(#"{"ok":true}"#.utf8))
        }
        defer { MockURLProtocol.handler = nil }

        try await client.logout()
        try await client.deleteAccount()

        XCTAssertEqual(recordedRequests.count, 2)
        XCTAssertEqual(recordedRequests[0].method, "POST")
        XCTAssertEqual(recordedRequests[0].path, "/v1/auth/logout")
        XCTAssertEqual(recordedRequests[0].auth, "Bearer bearer-xyz")
        XCTAssertEqual(recordedRequests[1].method, "DELETE")
        XCTAssertEqual(recordedRequests[1].path, "/v1/account")
        XCTAssertEqual(recordedRequests[1].auth, "Bearer bearer-xyz")
    }

    func test_backendErrorsProvideLocalizedEnglishDescriptions() {
        let defaults = UserDefaults.standard
        let original = defaults.string(forKey: AppSettings.appLanguageKey)
        defaults.set(AppLanguage.english.storageValue, forKey: AppSettings.appLanguageKey)
        defer {
            if let original {
                defaults.set(original, forKey: AppSettings.appLanguageKey)
            } else {
                defaults.removeObject(forKey: AppSettings.appLanguageKey)
            }
        }

        let errors: [AIProBackendError] = [
            .authRequired,
            .subscriptionRequired,
            .regionUnavailable,
            .quotaExceeded,
            .duplicateRequest,
            .imageTooLarge,
            .providerInputUnsupported,
            .providerFailed,
            .serverError("500"),
            .decodeFailed("bad json")
        ]

        for error in errors {
            let description = error.errorDescription ?? ""
            XCTAssertFalse(description.isEmpty)
        }
    }

    func test_imageEncoderDownscalesLargeImageAndRespectsPayloadLimit() throws {
        let width = 3200
        let height = 1600
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            XCTFail("Failed to create CGContext")
            return
        }
        context.setFillColor(CGColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1.0))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        guard let image = context.makeImage() else {
            XCTFail("Failed to make CGImage")
            return
        }

        let resized = AIProImageEncoder.resizeIfNeeded(image, maxLongestEdge: AIProImageEncoder.maxLongestEdge)
        XCTAssertEqual(resized.width, 1600)
        XCTAssertEqual(resized.height, 800)

        let encoded = try AIProImageEncoder.encodeForUpload(image)
        XCTAssertFalse(encoded.isEmpty)
    }
}

private final class MockURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
