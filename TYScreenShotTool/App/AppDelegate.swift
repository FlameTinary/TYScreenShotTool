import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var captureSessionService: CaptureSessionService?
    private var globalHotKeyService: GlobalHotKeyService?
    private var settingsOpenCoordinator: SettingsOpenCoordinator?
    private var menuBarController: MenuBarController?

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        installMainMenu()
        AppThemeCoordinator.shared.applyCurrentAppearance()

        let overlayService = CaptureOverlayService()
        let screenCaptureService = ScreenCaptureService()
        let clipboardService = ClipboardService()
        let imageSaveService = ImageSaveService()
        let pinWindowService = PinWindowService()
        let toastService = ToastService()
        let scrollingCaptureService = ScrollingCaptureService()
        let scrollingCapturePanelService = ScrollingCapturePanelService()
        let scrollingCapturePreviewWindowService = ScrollingCapturePreviewWindowService()
        let ocrPreviewWindowService = OCRPreviewWindowService()
        let aiImageTextExtractionService = AIImageTextExtractionService()
        let aiAnalysisService = AIAnalysisService()
        let aiAnalysisPreviewWindowService = AIAnalysisPreviewWindowService()
        let windowSelectionService = WindowSelectionService()
        let hotKeyService = GlobalHotKeyService(
            hotKey: Self.loadConfiguredHotKey(),
            onHotKeyPressed: {}
        )
        let settingsCoordinator = SettingsOpenCoordinator()
        settingsCoordinator.configure {
            SettingsViewController(globalHotKeyService: hotKeyService)
        }

        let sessionService = CaptureSessionService(
            overlayService: overlayService,
            screenCaptureService: screenCaptureService,
            clipboardService: clipboardService,
            imageSaveService: imageSaveService,
            ocrService: OCRService(),
            aiImageTextExtractionService: aiImageTextExtractionService,
            aiAnalysisService: aiAnalysisService,
            pinWindowService: pinWindowService,
            toastService: toastService,
            settingsOpenCoordinator: settingsCoordinator,
            scrollingCaptureService: scrollingCaptureService,
            scrollingCapturePanelService: scrollingCapturePanelService,
            scrollingCapturePreviewWindowService: scrollingCapturePreviewWindowService,
            ocrPreviewWindowService: ocrPreviewWindowService,
            aiAnalysisPreviewWindowService: aiAnalysisPreviewWindowService
        )

        overlayService.onCancel = { [weak sessionService] in
            sessionService?.cancelSession()
        }
        overlayService.onDragStarted = { [weak sessionService] in
            sessionService?.beginDragging()
        }
        overlayService.onSelectionCompleted = { [weak sessionService] rect in
            sessionService?.completeSelection(rect)
        }
        overlayService.onWindowSelectionConfirmed = { [weak sessionService] candidate in
            sessionService?.confirmWindowSelection(candidate)
        }
        overlayService.windowCandidateProvider = { screenPoint in
            windowSelectionService.candidateWindow(at: screenPoint)
        }
        overlayService.onPreviewSelectionChanged = { [weak sessionService] rect in
            sessionService?.updatePendingSelection(rect)
        }
        overlayService.onCopyRequested = { [weak sessionService] style, annotations in
            sessionService?.copyPendingCapture(style: style, annotations: annotations)
        }
        overlayService.onSaveRequested = { [weak sessionService] style, annotations in
            sessionService?.savePendingCapture(style: style, annotations: annotations)
        }
        overlayService.onOCRRequested = { [weak sessionService] style, annotations in
            sessionService?.ocrPendingCapture(style: style, annotations: annotations)
        }
        overlayService.onTranslateRequested = { [weak sessionService] style, annotations in
            sessionService?.translatePendingCapture(style: style, annotations: annotations)
        }
        overlayService.onAIRequested = { [weak sessionService] mode, style, annotations in
            sessionService?.analyzePendingCapture(
                mode: mode,
                style: style,
                annotations: annotations
            )
        }
        overlayService.onAIKeyMissingRequested = { [weak sessionService] in
            sessionService?.handleMissingAIKeyForNormalCapture()
        }
        overlayService.onPinRequested = { [weak sessionService] style, annotations in
            sessionService?.pinPendingCapture(style: style, annotations: annotations)
        }
        overlayService.onLongCaptureRequested = { [weak sessionService] annotations in
            sessionService?.startScrollingCapture(annotations: annotations)
        }
        scrollingCapturePanelService.onCancelRequested = { [weak sessionService] in
            sessionService?.cancelSession()
        }
        scrollingCapturePanelService.onCopyRequested = { [weak sessionService] in
            sessionService?.copyScrollingCaptureResult()
        }
        scrollingCapturePanelService.onOCRRequested = { [weak sessionService] in
            sessionService?.ocrScrollingCaptureResult()
        }
        scrollingCapturePanelService.onTranslateRequested = { [weak sessionService] in
            sessionService?.translateScrollingCaptureResult()
        }
        scrollingCapturePanelService.onAIRequested = { [weak sessionService] mode in
            sessionService?.analyzeScrollingCaptureResult(mode: mode)
        }
        scrollingCapturePanelService.onAIKeyMissingRequested = { [weak sessionService] in
            sessionService?.handleMissingAIKeyForScrollingCapture()
        }
        scrollingCapturePanelService.onSaveRequested = { [weak sessionService] in
            sessionService?.saveScrollingCaptureResult()
        }

        hotKeyService.onHotKeyPressed = { [weak sessionService] in
            let sourceApplication = NSWorkspace.shared.frontmostApplication
            sessionService?.setSourceApplication(sourceApplication)
            NSApplication.shared.activate(ignoringOtherApps: true)
            sessionService?.startSession()
        }

        _ = hotKeyService.register()

        captureSessionService = sessionService
        globalHotKeyService = hotKeyService
        settingsOpenCoordinator = settingsCoordinator
        menuBarController = MenuBarController(settingsOpenCoordinator: settingsCoordinator)
    }

    func applicationWillTerminate(_ aNotification: Notification) {
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    private static func loadConfiguredHotKey() -> ScreenshotHotKey {
        let storageValue = UserDefaults.standard.string(forKey: AppSettings.screenshotHotKeyKey)
            ?? AppSettings.screenshotHotKeyDefaultValue
        return ScreenshotHotKey(storageValue: storageValue) ?? .screenshot
    }

    private func installMainMenu() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: AppText.appQuit,
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        let fileMenuItem = NSMenuItem()
        let fileMenu = NSMenu(title: "File")
        fileMenu.addItem(
            withTitle: AppText.aiResultClose,
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )
        fileMenuItem.submenu = fileMenu
        mainMenu.addItem(fileMenuItem)

        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        let redoItem = editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        redoItem.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)

        NSApplication.shared.mainMenu = mainMenu
    }
}
