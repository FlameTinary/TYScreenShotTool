import AppKit
import XCTest
@testable import TShot

@MainActor
final class AISettingsAndGatingSmokeTests: XCTestCase {
    func test_settingsViewController_removesDebugCheckboxesMasksKeyAndSelectsModelFromURLDropdown() async {
        let defaults = UserDefaults.makeIsolated()
        let hotKeyService = GlobalHotKeyService(hotKey: .screenshot, onHotKeyPressed: {})
        var fetchedRequests: [(baseURL: String, apiKey: String)] = []
        var onRefreshSignal: (() -> Void)?

        let controller = SettingsViewController(
            globalHotKeyService: hotKeyService,
            userDefaults: defaults,
            modelFetcher: { baseURL, apiKey in
                await MainActor.run {
                    fetchedRequests.append((baseURL, apiKey))
                }
                if baseURL.contains("custom-gateway.example.com") {
                    return ["gateway-model-a", "gateway-model-b"]
                }
                return ["deepseek-flash", "deepseek-v4-pro"]
            }
        )
        controller.onModelsRefreshCompleted = {
            onRefreshSignal?()
        }
        controller.loadView()

        let checkboxes = allSubviews(in: controller.view).compactMap { $0 as? NSButton }
            .filter { $0.title == AppLocalization.text("settings.ai.use_vision")
                || $0.title == AppLocalization.text("settings.ai.show_entrances") }
        XCTAssertTrue(checkboxes.isEmpty)

        XCTAssertTrue(controller.aiKeyField.isEditable)
        XCTAssertEqual(controller.aiKeyField.stringValue, "")
        XCTAssertTrue(controller.aiKeySecondaryButton.isHidden)

        // Bind a key and verify only the last 2 characters remain unmasked
        let rawKey = "sk-test-provider-key-9z"
        let openAIRefreshExp = expectation(description: "Refresh models after saving key")
        onRefreshSignal = { openAIRefreshExp.fulfill() }

        controller.aiKeyField.stringValue = rawKey
        controller.aiKeyPrimaryButton.performClick(nil)
        await fulfillment(of: [openAIRefreshExp], timeout: 2.0)

        XCTAssertEqual(AppSettings.configuredAIAPIKey(userDefaults: defaults), rawKey)
        XCTAssertEqual(controller.aiKeyField.stringValue, "*********************9z")
        XCTAssertFalse(controller.aiKeyField.isEditable)
        XCTAssertFalse(controller.aiKeySecondaryButton.isHidden)

        // Click "Change Key" -> enters editing without exposing saved or masked key
        controller.aiKeyPrimaryButton.performClick(nil)
        XCTAssertTrue(controller.aiKeyField.isEditable)
        XCTAssertEqual(controller.aiKeyField.stringValue, "")

        // Click "Cancel" -> restores masked key without overwriting stored key
        controller.aiKeySecondaryButton.performClick(nil)
        XCTAssertFalse(controller.aiKeyField.isEditable)
        XCTAssertEqual(controller.aiKeyField.stringValue, "*********************9z")
        XCTAssertEqual(AppSettings.configuredAIAPIKey(userDefaults: defaults), rawKey)

        // Switch provider to DeepSeek -> populates URL and refreshes model dropdown list
        let deepSeekRefreshExp = expectation(description: "DeepSeek models loaded into popup")
        onRefreshSignal = { deepSeekRefreshExp.fulfill() }

        let deepSeekIndex = AIProvider.allCases.firstIndex(of: .deepSeek)!
        controller.aiProviderPopUp.selectItem(at: deepSeekIndex)
        controller.aiProviderPopUp.sendAction(controller.aiProviderPopUp.action, to: controller.aiProviderPopUp.target)
        await fulfillment(of: [deepSeekRefreshExp], timeout: 2.0)

        XCTAssertEqual(controller.aiBaseURLField.stringValue, AIProvider.deepSeek.defaultBaseURL)
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .deepSeek)
        XCTAssertEqual(controller.aiModelPopUp.itemTitles, ["deepseek-flash", "deepseek-v4-pro"])
        XCTAssertEqual(controller.aiModelPopUp.titleOfSelectedItem, "deepseek-flash")

        // Choose second model from dropdown and verify persistence
        controller.aiModelPopUp.selectItem(withTitle: "deepseek-v4-pro")
        controller.aiModelPopUp.sendAction(controller.aiModelPopUp.action, to: controller.aiModelPopUp.target)
        XCTAssertEqual(defaults.string(forKey: AppSettings.aiAnalysisModelKey), "deepseek-v4-pro")

        // Change URL to a custom endpoint -> discovers custom models dynamically
        let customRefreshExp = expectation(description: "Custom URL models loaded into popup")
        onRefreshSignal = { customRefreshExp.fulfill() }

        controller.aiBaseURLField.stringValue = "https://custom-gateway.example.com"
        controller.aiBaseURLField.sendAction(controller.aiBaseURLField.action, to: controller.aiBaseURLField.target)
        await fulfillment(of: [customRefreshExp], timeout: 2.0)

        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .custom)
        XCTAssertEqual(controller.aiModelPopUp.itemTitles, ["gateway-model-a", "gateway-model-b"])
        XCTAssertEqual(defaults.string(forKey: AppSettings.aiAnalysisModelKey), "gateway-model-a")
        XCTAssertFalse(fetchedRequests.isEmpty)

        // Click "Clear" -> deletes saved key and returns field to editable empty state
        onRefreshSignal = nil
        controller.aiKeySecondaryButton.performClick(nil)
        XCTAssertFalse(AppSettings.hasConfiguredAIAPIKey(userDefaults: defaults))
        XCTAssertTrue(controller.aiKeyField.isEditable)
        XCTAssertEqual(controller.aiKeyField.stringValue, "")
        XCTAssertTrue(controller.aiKeySecondaryButton.isHidden)
    }

    func test_settingsViewController_switchingToCustomClearsPresetURLAndLongKeyDoesNotExpandWindow() {
        let defaults = UserDefaults.makeIsolated()
        let hotKeyService = GlobalHotKeyService(hotKey: .screenshot, onHotKeyPressed: {})
        let controller = SettingsViewController(
            globalHotKeyService: hotKeyService,
            userDefaults: defaults,
            modelFetcher: { _, _ in [] }
        )
        let window = SettingsWindowController(contentViewController: controller).window!
        controller.loadView()
        window.layoutIfNeeded()

        let longKey = "sk-proj-" + String(repeating: "a", count: 152) + "Z9"
        controller.aiKeyField.stringValue = longKey
        controller.aiKeyPrimaryButton.performClick(nil)
        window.layoutIfNeeded()
        XCTAssertLessThanOrEqual(window.frame.width, 560)

        let customIndex = AIProvider.allCases.firstIndex(of: .custom)!
        controller.aiProviderPopUp.selectItem(at: customIndex)
        controller.aiProviderPopUp.sendAction(controller.aiProviderPopUp.action, to: controller.aiProviderPopUp.target)
        XCTAssertEqual(AppSettings.resolvedAIProvider(userDefaults: defaults), .custom)
        XCTAssertEqual(controller.aiBaseURLField.stringValue, "")

        // Preserves active editing key input across language refresh
        controller.aiKeyPrimaryButton.performClick(nil)
        controller.aiKeyField.stringValue = "in-progress-edit"
        controller.reloadLocalizedTexts()
        XCTAssertTrue(controller.aiKeyField.isEditable)
        XCTAssertEqual(controller.aiKeyField.stringValue, "in-progress-edit")
    }

    func test_aiAnalysisPreviewContentView_wrapsLongTextAndHidesCopyAllWithoutCallback() {
        let preview = AIAnalysisPreviewContentView(frame: NSRect(x: 0, y: 0, width: 300, height: 220))
        preview.onCopyAll = nil
        preview.onRetry = { }
        preview.onClose = { }
        preview.configure(
            title: "AI Analysis",
            content: .error(
                title: "Request Failed",
                message: "This is a deliberately very long error message explaining that the endpoint failed and should wrap cleanly inside a 300pt panel without overflowing horizontally."
            ),
            copyAllTitle: "Copy All",
            secondaryTitle: nil,
            retryTitle: "Retry",
            closeTitle: "Close"
        )
        preview.layoutSubtreeIfNeeded()

        let visibleCopyAllButtons = allSubviews(in: preview).compactMap { $0 as? NSButton }
            .filter { $0.title == "Copy All" && !$0.isHidden }
        XCTAssertTrue(visibleCopyAllButtons.isEmpty)

        let labels = allSubviews(in: preview).compactMap { $0 as? NSTextField }
        XCTAssertTrue(labels.allSatisfy { $0.frame.width <= 300 })
    }

    func test_captureOverlayView_showsAIButtonAndGatesMissingKey() {
        let overlayView = CaptureOverlayView(frame: NSRect(x: 0, y: 0, width: 1200, height: 800))
        overlayView.showSelectionPreview(
            selectionRect: NSRect(x: 200, y: 200, width: 400, height: 300),
            sourceScreenImage: nil,
            screenFrame: NSRect(x: 0, y: 0, width: 1200, height: 800)
        )
        overlayView.layoutSubtreeIfNeeded()

        XCTAssertFalse(overlayView.aiButton.isHidden)

        var missingKeyTriggered = false
        var aiModeRequested = false
        overlayView.aiKeyAvailabilityProvider = { false }
        overlayView.onAIKeyMissingRequested = { missingKeyTriggered = true }
        overlayView.onAIRequested = { _, _, _ in aiModeRequested = true }

        overlayView.aiButton.performClick(nil)

        XCTAssertTrue(missingKeyTriggered)
        XCTAssertFalse(aiModeRequested)
    }

    func test_scrollingCaptureControlPanelContentView_showsAIButtonAndGatesMissingKey() {
        let panelView = ScrollingCaptureControlPanelContentView(frame: NSRect(x: 0, y: 0, width: 320, height: 42))
        panelView.configure(isOCREnabled: true, isTranslateEnabled: true, isAIEnabled: true)

        XCTAssertFalse(panelView.aiButton.isHidden)

        var missingKeyTriggered = false
        var aiModeSelected = false
        panelView.aiKeyAvailabilityProvider = { false }
        panelView.onAIKeyMissing = { missingKeyTriggered = true }
        panelView.onAISelected = { _ in aiModeSelected = true }

        panelView.aiButton.performClick(nil)

        XCTAssertTrue(missingKeyTriggered)
        XCTAssertFalse(aiModeSelected)
    }

    private func allSubviews(in root: NSView) -> [NSView] {
        var result: [NSView] = [root]
        for child in root.subviews {
            result.append(contentsOf: allSubviews(in: child))
        }
        return result
    }
}
