import XCTest
@testable import TShot

final class AppSettingsTests: XCTestCase {

    // MARK: - Key Constants

    func test_screenshotHotKeyKey_is_not_empty() {
        XCTAssertFalse(AppSettings.screenshotHotKeyKey.isEmpty)
    }

    func test_saveDirectoryPathKey_is_not_empty() {
        XCTAssertFalse(AppSettings.saveDirectoryPathKey.isEmpty)
    }

    func test_saveDirectoryBookmarkDataKey_is_not_empty() {
        XCTAssertFalse(AppSettings.saveDirectoryBookmarkDataKey.isEmpty)
    }

    func test_aiUseVisionTextExtractionKey_is_not_empty() {
        XCTAssertFalse(AppSettings.aiUseVisionTextExtractionKey.isEmpty)
    }

    func test_appLanguageKey_is_not_empty() {
        XCTAssertFalse(AppSettings.appLanguageKey.isEmpty)
    }

    func test_appAppearanceKey_is_not_empty() {
        XCTAssertFalse(AppSettings.appAppearanceKey.isEmpty)
    }

    func test_aiAnalysisAPIKeyKey_is_not_empty() {
        XCTAssertFalse(AppSettings.aiAnalysisAPIKeyKey.isEmpty)
    }

    func test_aiAnalysisBaseURLKey_is_not_empty() {
        XCTAssertFalse(AppSettings.aiAnalysisBaseURLKey.isEmpty)
    }

    func test_aiAnalysisModelKey_is_not_empty() {
        XCTAssertFalse(AppSettings.aiAnalysisModelKey.isEmpty)
    }

    // MARK: - Default Values

    func test_screenshotHotKeyDefaultValue_is_non_empty() {
        XCTAssertFalse(AppSettings.screenshotHotKeyDefaultValue.isEmpty)
    }

    func test_screenshotHotKeyDefaultValue_is_valid() {
        let parsed = ScreenshotHotKey(storageValue: AppSettings.screenshotHotKeyDefaultValue)
        XCTAssertNotNil(parsed)
    }

    func test_aiUseVisionTextExtractionDefaultValue_is_false() {
        XCTAssertFalse(AppSettings.aiUseVisionTextExtractionDefaultValue)
    }

    func test_appLanguageDefaultValue_is_system() {
        XCTAssertEqual(AppSettings.appLanguageDefaultValue, AppLanguage.system.storageValue)
    }

    func test_appAppearanceDefaultValue_is_system() {
        XCTAssertEqual(AppSettings.appAppearanceDefaultValue, AppAppearance.system.storageValue)
    }

    func test_aiAnalysisBaseURLDefaultValue_is_not_empty() {
        XCTAssertFalse(AppSettings.aiAnalysisBaseURLDefaultValue.isEmpty)
    }

    func test_aiAnalysisModelDefaultValue_is_not_empty() {
        XCTAssertFalse(AppSettings.aiAnalysisModelDefaultValue.isEmpty)
    }

    // MARK: - AI Entrances & Key Masking

    func test_effectiveShowAIEntrances_isAlwaysTrue() {
        XCTAssertTrue(AppSettings.effectiveShowAIEntrances)
    }

    func test_maskedAIAPIKey_emptyAndWhitespace() {
        XCTAssertEqual(AppSettings.maskedAIAPIKey(""), "")
        XCTAssertEqual(AppSettings.maskedAIAPIKey("   \n\t "), "")
    }

    func test_maskedAIAPIKey_shortAndStandardKeys_keepOnlyLastTwoChars() {
        XCTAssertEqual(AppSettings.maskedAIAPIKey("a"), "*")
        XCTAssertEqual(AppSettings.maskedAIAPIKey("ab"), "**")
        XCTAssertEqual(AppSettings.maskedAIAPIKey("abc"), "*bc")
        XCTAssertEqual(AppSettings.maskedAIAPIKey("sk-1234567890ab"), "*************ab")

        let longKey = String(repeating: "x", count: 58) + "Z9"
        let expected = String(repeating: "*", count: 58) + "Z9"
        XCTAssertEqual(AppSettings.maskedAIAPIKey("  \(longKey)\n"), expected)
    }

    func test_hasConfiguredAIAPIKey_checksTrimmedValue() {
        let defaults = UserDefaults.makeIsolated()
        XCTAssertFalse(AppSettings.hasConfiguredAIAPIKey(userDefaults: defaults))

        defaults.set("   \n ", forKey: AppSettings.aiAnalysisAPIKeyKey)
        XCTAssertFalse(AppSettings.hasConfiguredAIAPIKey(userDefaults: defaults))

        defaults.set("  sk-valid-key-88 ", forKey: AppSettings.aiAnalysisAPIKeyKey)
        XCTAssertTrue(AppSettings.hasConfiguredAIAPIKey(userDefaults: defaults))
        XCTAssertEqual(AppSettings.configuredAIAPIKey(userDefaults: defaults), "sk-valid-key-88")
    }

    func test_resolvedAIProvider_explicitAndInferred() {
        let defaults = UserDefaults.makeIsolated()
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .openAI)

        defaults.set("https://api.deepseek.com/", forKey: AppSettings.aiAnalysisBaseURLKey)
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .deepSeek)

        defaults.set("https://custom-relay.example.com", forKey: AppSettings.aiAnalysisBaseURLKey)
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .custom)

        defaults.set(AIProvider.qwen.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .qwen)
    }

    func test_inferredAIProvider_recognizesKnownURLsAndPresets() {
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://api.deepseek.com"), .deepSeek)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://api.deepseek.com/v1"), .deepSeek)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://api.openai.com"), .openAI)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://openrouter.ai/api/v1"), .openRouter)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://dashscope.aliyuncs.com/compatible-mode/v1"), .qwen)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://open.bigmodel.cn/api/paas/v4"), .zhipu)
        XCTAssertEqual(AppSettings.inferredAIProvider(fromBaseURL: "https://generativelanguage.googleapis.com/v1beta/openai"), .gemini)
        XCTAssertNil(AppSettings.inferredAIProvider(fromBaseURL: "https://custom-relay.example.com"))

        XCTAssertEqual(
            AppSettings.presetAIModels(forBaseURL: "https://api.deepseek.com").first,
            "deepseek-flash"
        )
        XCTAssertEqual(AIProvider.deepSeek.defaultModel, "deepseek-flash")
    }
}
