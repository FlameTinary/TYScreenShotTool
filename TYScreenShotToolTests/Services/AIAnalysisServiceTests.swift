import Foundation
import XCTest
@testable import TShot

final class AIAnalysisServiceTests: XCTestCase {
    private var session: URLSession!
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AIStubURLProtocol.self]
        session = URLSession(configuration: configuration)
        userDefaults = UserDefaults.makeIsolated()
        AIStubURLProtocol.reset()
    }

    override func tearDown() {
        AIStubURLProtocol.reset()
        userDefaults = nil
        session = nil
        super.tearDown()
    }

    func test_analyze_withoutAPIKey_throwsMissingAPIKey() async {
        let service = AIAnalysisService(session: session, userDefaults: userDefaults)

        do {
            _ = try await service.analyze(text: "TypeError: undefined", mode: .developerError)
            XCTFail("Expected AIAnalysisError.missingAPIKey")
        } catch let error as AIAnalysisError {
            guard case .missingAPIKey = error else {
                XCTFail("Expected missingAPIKey, got \(error)")
                return
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_analyze_openAIProvider_usesResponsesEndpoint() async throws {
        userDefaults.set(AIProvider.openAI.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("sk-openai-test-99", forKey: AppSettings.aiAnalysisAPIKeyKey)

        var capturedRequest: URLRequest?
        var capturedBody: [String: Any]?
        AIStubURLProtocol.handler = { request in
            capturedRequest = request
            if let data = Self.bodyData(from: request) {
                capturedBody = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            }
            let payload = """
            {
              "output": [
                {
                  "type": "message",
                  "content": [
                    { "type": "output_text", "text": "译文：你好世界" }
                  ]
                }
              ]
            }
            """
            return (200, Data(payload.utf8))
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let result = try await service.analyze(text: "Hello world", mode: .translation(.simplifiedChinese))

        XCTAssertEqual(capturedRequest?.url?.absoluteString, "https://api.openai.com/v1/responses")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer sk-openai-test-99")
        XCTAssertEqual(capturedBody?["model"] as? String, AppSettings.aiAnalysisModelDefaultValue)
        XCTAssertNotNil(capturedBody?["input"])
        XCTAssertEqual(result.sections.first?.content, "你好世界")
    }

    func test_analyze_deepSeekProvider_usesChatCompletionsEndpoint() async throws {
        userDefaults.set(AIProvider.deepSeek.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("sk-deepseek-test-21", forKey: AppSettings.aiAnalysisAPIKeyKey)
        userDefaults.set(AIProvider.deepSeek.defaultBaseURL, forKey: AppSettings.aiAnalysisBaseURLKey)
        userDefaults.set(AIProvider.deepSeek.defaultModel, forKey: AppSettings.aiAnalysisModelKey)

        var capturedRequest: URLRequest?
        var capturedBody: [String: Any]?
        AIStubURLProtocol.handler = { request in
            capturedRequest = request
            if let data = Self.bodyData(from: request) {
                capturedBody = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            }
            let payload = """
            {
              "choices": [
                {
                  "message": {
                    "role": "assistant",
                    "content": "Translation: Build succeeded"
                  }
                }
              ]
            }
            """
            return (200, Data(payload.utf8))
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let result = try await service.analyze(text: "构建成功", mode: .translation(.english))

        XCTAssertEqual(capturedRequest?.url?.absoluteString, "https://api.deepseek.com/v1/chat/completions")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer sk-deepseek-test-21")
        XCTAssertEqual(capturedBody?["model"] as? String, "deepseek-flash")
        let messages = capturedBody?["messages"] as? [[String: Any]]
        XCTAssertEqual(messages?.count, 2)
        XCTAssertEqual(result.sections.first?.content, "Build succeeded")
    }

    func test_analyze_zhipuProvider_doesNotDuplicateVersionSegment() async throws {
        userDefaults.set(AIProvider.zhipu.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("zhipu-key-7a", forKey: AppSettings.aiAnalysisAPIKeyKey)
        userDefaults.set(AIProvider.zhipu.defaultBaseURL, forKey: AppSettings.aiAnalysisBaseURLKey)

        var capturedURL: String?
        AIStubURLProtocol.handler = { request in
            capturedURL = request.url?.absoluteString
            let payload = """
            {
              "choices": [
                {
                  "message": {
                    "content": "重点 1：内容一\\n\\n重点 2：内容二\\n\\n重点 3：内容三"
                  }
                }
              ]
            }
            """
            return (200, Data(payload.utf8))
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let result = try await service.analyze(text: "Some screenshot text", mode: .summary)

        XCTAssertEqual(capturedURL, "https://open.bigmodel.cn/api/paas/v4/chat/completions")
        XCTAssertEqual(result.sections.count, 3)
    }

    func test_analyze_customProviderWithExplicitResponsesPath_usesResponsesFormat() async throws {
        userDefaults.set(AIProvider.custom.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("custom-key-42", forKey: AppSettings.aiAnalysisAPIKeyKey)
        userDefaults.set("https://relay.example.com/proxy/responses", forKey: AppSettings.aiAnalysisBaseURLKey)
        userDefaults.set("custom-model", forKey: AppSettings.aiAnalysisModelKey)

        var capturedURL: String?
        var hasInputKey = false
        AIStubURLProtocol.handler = { request in
            capturedURL = request.url?.absoluteString
            if let data = Self.bodyData(from: request),
               let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                hasInputKey = json["input"] != nil
            }
            let payload = """
            {
              "output": [
                {
                  "type": "message",
                  "content": [
                    { "type": "output_text", "text": "Translation: Done" }
                  ]
                }
              ]
            }
            """
            return (200, Data(payload.utf8))
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let result = try await service.analyze(text: "完成", mode: .translation(.english))

        XCTAssertEqual(capturedURL, "https://relay.example.com/proxy/responses")
        XCTAssertTrue(hasInputKey)
        XCTAssertEqual(result.sections.first?.content, "Done")
    }

    func test_resolvedModelsEndpointURL_handlesProviderPathsAndSuffixes() throws {
        let service = AIAnalysisService(session: session, userDefaults: userDefaults)

        XCTAssertEqual(
            try service.resolvedModelsEndpointURL(from: "https://api.deepseek.com").absoluteString,
            "https://api.deepseek.com/v1/models"
        )
        XCTAssertEqual(
            try service.resolvedModelsEndpointURL(from: "https://open.bigmodel.cn/api/paas/v4").absoluteString,
            "https://open.bigmodel.cn/api/paas/v4/models"
        )
        XCTAssertEqual(
            try service.resolvedModelsEndpointURL(from: "https://generativelanguage.googleapis.com/v1beta/openai").absoluteString,
            "https://generativelanguage.googleapis.com/v1beta/openai/models"
        )
        XCTAssertEqual(
            try service.resolvedModelsEndpointURL(from: "https://relay.example.com/v1/chat/completions").absoluteString,
            "https://relay.example.com/v1/models"
        )
        XCTAssertEqual(
            try service.resolvedModelsEndpointURL(from: "https://relay.example.com/proxy/responses").absoluteString,
            "https://relay.example.com/proxy/models"
        )
    }

    func test_fetchAvailableModels_parsesAndDeduplicatesModels() async throws {
        var capturedRequest: URLRequest?
        AIStubURLProtocol.handler = { request in
            capturedRequest = request
            let payload = """
            {
              "object": "list",
              "data": [
                { "id": "deepseek-flash" },
                { "id": "deepseek-v4-pro" },
                { "id": "deepseek-flash" },
                { "id": "  " }
              ]
            }
            """
            return (200, Data(payload.utf8))
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let models = try await service.fetchAvailableModels(
            baseURL: "https://api.deepseek.com",
            apiKey: "sk-stub-11"
        )

        XCTAssertEqual(capturedRequest?.httpMethod, "GET")
        XCTAssertEqual(capturedRequest?.url?.absoluteString, "https://api.deepseek.com/v1/models")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer sk-stub-11")
        XCTAssertEqual(models, ["deepseek-flash", "deepseek-v4-pro"])
    }

    func test_analyze_empty401Body_reportsHTTPStatusCode() async {
        userDefaults.set(AIProvider.deepSeek.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("sk-key-12", forKey: AppSettings.aiAnalysisAPIKeyKey)

        AIStubURLProtocol.handler = { _ in
            (401, Data())
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        do {
            _ = try await service.analyze(text: "Error", mode: .developerError)
            XCTFail("Expected requestFailed")
        } catch let AIAnalysisError.requestFailed(reason) {
            XCTAssertEqual(reason, "HTTP 401")
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_analyze_urlCancelledError_rethrowsCancellationError() async {
        userDefaults.set(AIProvider.deepSeek.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("sk-key-12", forKey: AppSettings.aiAnalysisAPIKeyKey)

        AIStubURLProtocol.handler = { _ in
            throw URLError(.cancelled)
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        do {
            _ = try await service.analyze(text: "Error", mode: .developerError)
            XCTFail("Expected CancellationError")
        } catch is CancellationError {
            // Expected
        } catch {
            XCTFail("Expected CancellationError, got \(error)")
        }
    }

    func test_analyze_interfaceStructure_acceptsBoldMarkdownHeadings() async throws {
        userDefaults.set(AIProvider.deepSeek.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        userDefaults.set("sk-key-12", forKey: AppSettings.aiAnalysisAPIKeyKey)

        AIStubURLProtocol.handler = { _ in
            let text = """
            **界面结构**：
            **组件识别**：按钮、输入框
            **结构层级**：垂直布局
            **视觉特征**：毛玻璃卡片
            **交互语义**：点击保存
            **实现提示**：使用 NSStackView
            """
            let responseDict: [String: Any] = [
                "choices": [
                    ["message": ["content": text]]
                ]
            ]
            let data = try JSONSerialization.data(withJSONObject: responseDict)
            return (200, data)
        }

        let service = AIAnalysisService(session: session, userDefaults: userDefaults)
        let result = try await service.analyze(text: "Save Settings", mode: .interfaceStructure)
        XCTAssertFalse(result.sections.isEmpty)
    }

    func test_scrollingCaptureService_identicalFramesHaveNoVisualChange() throws {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(
            data: nil,
            width: 120,
            height: 120,
            bitsPerComponent: 8,
            bytesPerRow: 120 * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.setFillColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 120, height: 120))
        let image = context.makeImage()!

        let scrollingService = ScrollingCaptureService()
        XCTAssertFalse(try scrollingService.hasVisualChange(between: image, and: image))
    }

    private static func bodyData(from request: URLRequest) -> Data? {
        if let body = request.httpBody {
            return body
        }
        guard let stream = request.httpBodyStream else {
            return nil
        }
        stream.open()
        defer { stream.close() }
        var data = Data()
        let bufferSize = 4096
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }
        while stream.hasBytesAvailable {
            let read = stream.read(buffer, maxLength: bufferSize)
            if read > 0 {
                data.append(buffer, count: read)
            } else {
                break
            }
        }
        return data
    }
}

private final class AIStubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var handler: ((URLRequest) throws -> (Int, Data))?

    static func reset() {
        handler = nil
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        do {
            let (statusCode, data) = try handler(request)
            let response = HTTPURLResponse(
                url: request.url ?? URL(string: "https://example.com")!,
                statusCode: statusCode,
                httpVersion: "HTTP/1.1",
                headerFields: ["Content-Type": "application/json"]
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
