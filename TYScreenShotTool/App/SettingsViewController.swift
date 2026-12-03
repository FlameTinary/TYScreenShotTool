//
//  SettingsViewController.swift
//  TYScreenShotTool
//
//  Created by Codex on 2026/6/22.
//

import AppKit
import SnapKit

@MainActor
final class SettingsViewController: NSViewController {
    typealias AIModelFetcher = @Sendable (String, String) async throws -> [String]

    private let globalHotKeyService: GlobalHotKeyService
    private let userDefaults: UserDefaults
    private let modelFetcher: AIModelFetcher

    private let scrollView = NSScrollView()
    private let documentView = SettingsFlippedDocumentView()
    private let contentStack = NSStackView()

    private let hotKeyField = HotKeyRecorderTextField()
    private let hotKeyErrorLabel = NSTextField(labelWithString: "")
    private let languagePopUp = NSPopUpButton()
    private let appearancePopUp = NSPopUpButton()

    let aiProviderPopUp = NSPopUpButton()
    let aiKeyField = NSTextField()
    let aiKeyPrimaryButton = NSButton(title: "", target: nil, action: nil)
    let aiKeySecondaryButton = NSButton(title: "", target: nil, action: nil)
    let aiKeyStatusLabel = NSTextField(labelWithString: "")
    let aiBaseURLField = NSTextField()
    let aiModelPopUp = NSPopUpButton()
    let aiModelRefreshButton = NSButton(title: "", target: nil, action: nil)
    let aiModelStatusLabel = NSTextField(labelWithString: "")

    var onModelsRefreshCompleted: (() -> Void)?

    private let aiSectionTitleLabel = NSTextField(labelWithString: "")
    private let aiProviderLabel = NSTextField(labelWithString: "")
    private let aiKeyLabel = NSTextField(labelWithString: "")
    private let aiBaseURLLabel = NSTextField(labelWithString: "")
    private let aiModelLabel = NSTextField(labelWithString: "")
    private let aiHelpLabel = NSTextField(labelWithString: "")

    private let saveDirectoryLabel = NSTextField(labelWithString: "")

    private var pendingHotKey: ScreenshotHotKey?
    private var previousHotKey: ScreenshotHotKey?
    private var isEditingAIKey = false
    private var availableAIModels: [String] = []
    private var modelFetchTask: Task<Void, Never>?

    init(
        globalHotKeyService: GlobalHotKeyService,
        userDefaults: UserDefaults = .standard,
        modelFetcher: AIModelFetcher? = nil
    ) {
        self.globalHotKeyService = globalHotKeyService
        self.userDefaults = userDefaults
        self.modelFetcher = modelFetcher ?? { baseURL, apiKey in
            try await AIAnalysisService().fetchAvailableModels(baseURL: baseURL, apiKey: apiKey)
        }
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = NSView()
        buildLayout()
        bindActions()
        reloadValues()
    }

    override func viewWillDisappear() {
        super.viewWillDisappear()
        modelFetchTask?.cancel()
        modelFetchTask = nil
        if hotKeyField.isRecordingHotKey {
            cancelHotKeyRecording()
        }
    }
}

// MARK: - Layout

extension SettingsViewController {
    func buildLayout() {
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder

        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        scrollView.documentView = documentView
        documentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalTo(scrollView.contentView)
            make.width.equalTo(scrollView.contentView)
        }

        contentStack.orientation = .vertical
        contentStack.alignment = .leading
        contentStack.spacing = 16
        contentStack.edgeInsets = NSEdgeInsets(top: 24, left: 24, bottom: 24, right: 24)

        documentView.addSubview(contentStack)
        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        let titleLabel = makeTitleLabel(AppLocalization.text("settings.title"))
        let descriptionLabel = makeDescriptionLabel(AppLocalization.text("settings.description"))
        let hotKeySection = makeHotKeySection()
        let languageSection = makeLanguageSection()
        let appearanceSection = makeAppearanceSection()
        let aiConfigurationSection = makeAIConfigurationSection()
        let saveSection = makeSaveDirectorySection()

        let contentSections: [NSView] = [
            titleLabel,
            descriptionLabel,
            hotKeySection,
            languageSection,
            appearanceSection,
            aiConfigurationSection,
            saveSection,
        ]
        contentSections.forEach(contentStack.addArrangedSubview)

        // NSStackView .leading alignment does not stretch arranged subviews;
        // each section container fills the stack width explicitly.
        let widthSections: [NSView] = [
            hotKeySection,
            languageSection,
            appearanceSection,
            aiConfigurationSection,
            saveSection,
        ]
        for section in widthSections {
            section.snp.makeConstraints { make in
                make.width.equalTo(contentStack.snp.width).offset(-48)
            }
        }
    }

    func bindActions() {
        hotKeyField.onBeginRecording = { [weak self] in self?.beginHotKeyRecording() }
        hotKeyField.onCandidateChanged = { [weak self] candidate in self?.pendingHotKey = candidate }
        hotKeyField.onCommit = { [weak self] in self?.commitHotKey() }
        hotKeyField.onCancel = { [weak self] in self?.cancelHotKeyRecording() }

        languagePopUp.target = self
        languagePopUp.action = #selector(languageChanged)
        appearancePopUp.target = self
        appearancePopUp.action = #selector(appearanceChanged)

        aiProviderPopUp.target = self
        aiProviderPopUp.action = #selector(aiProviderChanged)

        aiKeyPrimaryButton.target = self
        aiKeyPrimaryButton.action = #selector(handleAIKeyPrimaryAction)
        aiKeySecondaryButton.target = self
        aiKeySecondaryButton.action = #selector(handleAIKeySecondaryAction)

        aiKeyField.target = self
        aiKeyField.action = #selector(handleAIKeyFieldSubmit)
        aiBaseURLField.target = self
        aiBaseURLField.action = #selector(handleAIBaseURLChanged)
        aiBaseURLField.delegate = self
        aiModelPopUp.target = self
        aiModelPopUp.action = #selector(aiModelChanged)
        aiModelRefreshButton.target = self
        aiModelRefreshButton.action = #selector(handleRefreshAIModels)
    }

    func reloadValues() {
        let storedHotKey = ScreenshotHotKey(
            storageValue: userDefaults.string(forKey: AppSettings.screenshotHotKeyKey)
                ?? AppSettings.screenshotHotKeyDefaultValue
        ) ?? .screenshot
        hotKeyField.resetRecordingState(displayedValue: storedHotKey.displayName)
        hotKeyErrorLabel.stringValue = ""

        let currentLanguage = AppLanguage(rawValue: userDefaults.string(forKey: AppSettings.appLanguageKey)
            ?? AppSettings.appLanguageDefaultValue) ?? .system
        languagePopUp.selectItem(at: AppLanguage.allCases.firstIndex(of: currentLanguage) ?? 0)

        let currentAppearance = AppAppearance(rawValue: userDefaults.string(forKey: AppSettings.appAppearanceKey)
            ?? AppSettings.appAppearanceDefaultValue) ?? .system
        appearancePopUp.selectItem(at: AppAppearance.allCases.firstIndex(of: currentAppearance) ?? 0)

        reloadAIConfigurationValues()
        saveDirectoryLabel.stringValue = currentSaveDirectoryPath
    }

    func reloadLocalizedTexts() {
        let windowTitle = AppLocalization.text("window.settings.title")
        view.window?.title = windowTitle

        languagePopUp.removeAllItems()
        languagePopUp.addItems(withTitles: [
            AppLocalization.text("settings.language.option.system"),
            AppLocalization.text("settings.language.option.zh_hans"),
            AppLocalization.text("settings.language.option.en"),
            AppLocalization.text("settings.language.option.ja"),
            AppLocalization.text("settings.language.option.ko"),
            AppLocalization.text("settings.language.option.de"),
            AppLocalization.text("settings.language.option.fr"),
        ])

        appearancePopUp.removeAllItems()
        appearancePopUp.addItems(withTitles: [
            AppLocalization.text("settings.appearance.option.system"),
            AppLocalization.text("settings.appearance.option.light"),
            AppLocalization.text("settings.appearance.option.dark"),
        ])

        hotKeyField.placeholderString = AppLocalization.text("settings.hotkey.placeholder")

        aiSectionTitleLabel.stringValue = AppText.settingsAISectionTitle
        aiProviderLabel.stringValue = AppText.settingsAIProviderLabel
        aiKeyLabel.stringValue = AppText.settingsAIKeyLabel
        aiBaseURLLabel.stringValue = AppText.settingsAIBaseURLLabel
        aiModelLabel.stringValue = AppText.settingsAIModelLabel
        aiModelRefreshButton.title = AppText.settingsAIModelRefreshButton
        aiBaseURLField.placeholderString = AppText.settingsAIBaseURLPlaceholder
        aiKeyField.placeholderString = AppText.settingsAIKeyPlaceholder
        aiHelpLabel.stringValue = AppText.settingsAIHelp

        reloadValues()
    }

    var currentSaveDirectoryPath: String {
        let path = userDefaults.string(forKey: AppSettings.saveDirectoryPathKey) ?? ""
        return path.isEmpty ? AppLocalization.text("settings.save.not_configured") : path
    }
}

// MARK: - Section Builders

private extension SettingsViewController {
    func makeTitleLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 18, weight: .semibold)
        return label
    }

    func makeDescriptionLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabelColor
        label.maximumNumberOfLines = 0
        return label
    }

    func makeSectionTitle(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        return label
    }

    func makeSecondaryLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = .systemFont(ofSize: 11)
        label.textColor = .secondaryLabelColor
        label.maximumNumberOfLines = 0
        return label
    }

    func configureSecondaryLabel(_ label: NSTextField, text: String) {
        label.stringValue = text
        label.font = .systemFont(ofSize: 11)
        label.textColor = .secondaryLabelColor
        label.maximumNumberOfLines = 0
    }

    func makeHotKeySection() -> NSView {
        let container = NSView()

        let sectionTitle = makeSectionTitle(AppLocalization.text("settings.hotkey.section"))
        let label = makeSecondaryLabel(AppLocalization.text("settings.hotkey.label"))

        hotKeyField.placeholderString = AppLocalization.text("settings.hotkey.placeholder")

        let helpLabel = makeSecondaryLabel(AppLocalization.text("settings.hotkey.help"))

        hotKeyErrorLabel.font = .systemFont(ofSize: 11)
        hotKeyErrorLabel.textColor = .systemRed
        hotKeyErrorLabel.maximumNumberOfLines = 0

        container.addSubview(sectionTitle)
        container.addSubview(label)
        container.addSubview(hotKeyField)
        container.addSubview(hotKeyErrorLabel)
        container.addSubview(helpLabel)

        sectionTitle.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        label.snp.makeConstraints { make in
            make.top.equalTo(sectionTitle.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        hotKeyField.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(6)
            make.leading.equalToSuperview()
            make.width.equalTo(220)
            make.height.equalTo(28)
        }
        hotKeyErrorLabel.snp.makeConstraints { make in
            make.top.equalTo(hotKeyField.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
        }
        helpLabel.snp.makeConstraints { make in
            make.top.equalTo(hotKeyErrorLabel.snp.bottom).offset(4)
            make.leading.trailing.bottom.equalToSuperview()
        }

        return container
    }

    func makeLanguageSection() -> NSView {
        let container = NSView()

        let sectionTitle = makeSectionTitle(AppLocalization.text("settings.language.section"))
        let label = makeSecondaryLabel(AppLocalization.text("settings.language.label"))

        languagePopUp.removeAllItems()
        languagePopUp.addItems(withTitles: [
            AppLocalization.text("settings.language.option.system"),
            AppLocalization.text("settings.language.option.zh_hans"),
            AppLocalization.text("settings.language.option.en"),
            AppLocalization.text("settings.language.option.ja"),
            AppLocalization.text("settings.language.option.ko"),
            AppLocalization.text("settings.language.option.de"),
            AppLocalization.text("settings.language.option.fr"),
        ])

        container.addSubview(sectionTitle)
        container.addSubview(label)
        container.addSubview(languagePopUp)

        sectionTitle.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        label.snp.makeConstraints { make in
            make.top.equalTo(sectionTitle.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        languagePopUp.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(6)
            make.leading.bottom.equalToSuperview()
            make.width.equalTo(240)
        }

        return container
    }

    func makeAppearanceSection() -> NSView {
        let container = NSView()

        let sectionTitle = makeSectionTitle(AppLocalization.text("settings.appearance.section"))
        let label = makeSecondaryLabel(AppLocalization.text("settings.appearance.label"))

        appearancePopUp.removeAllItems()
        appearancePopUp.addItems(withTitles: [
            AppLocalization.text("settings.appearance.option.system"),
            AppLocalization.text("settings.appearance.option.light"),
            AppLocalization.text("settings.appearance.option.dark"),
        ])

        container.addSubview(sectionTitle)
        container.addSubview(label)
        container.addSubview(appearancePopUp)

        sectionTitle.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        label.snp.makeConstraints { make in
            make.top.equalTo(sectionTitle.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        appearancePopUp.snp.makeConstraints { make in
            make.top.equalTo(label.snp.bottom).offset(6)
            make.leading.bottom.equalToSuperview()
            make.width.equalTo(240)
        }

        return container
    }

    func makeAIConfigurationSection() -> NSView {
        let container = NSView()

        aiSectionTitleLabel.stringValue = AppText.settingsAISectionTitle
        aiSectionTitleLabel.font = .systemFont(ofSize: 13, weight: .semibold)

        configureSecondaryLabel(aiProviderLabel, text: AppText.settingsAIProviderLabel)
        rebuildAIProviderItems()

        configureSecondaryLabel(aiKeyLabel, text: AppText.settingsAIKeyLabel)
        aiKeyField.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        aiKeyField.usesSingleLineMode = true
        aiKeyField.cell?.lineBreakMode = .byTruncatingHead
        aiKeyField.placeholderString = AppText.settingsAIKeyPlaceholder

        aiKeyPrimaryButton.bezelStyle = .rounded
        aiKeySecondaryButton.bezelStyle = .rounded

        aiKeyStatusLabel.font = .systemFont(ofSize: 11)
        aiKeyStatusLabel.textColor = .secondaryLabelColor
        aiKeyStatusLabel.maximumNumberOfLines = 0

        configureSecondaryLabel(aiBaseURLLabel, text: AppText.settingsAIBaseURLLabel)
        aiBaseURLField.font = .systemFont(ofSize: 12)
        aiBaseURLField.usesSingleLineMode = true
        aiBaseURLField.placeholderString = AppText.settingsAIBaseURLPlaceholder

        configureSecondaryLabel(aiModelLabel, text: AppText.settingsAIModelLabel)
        aiModelRefreshButton.bezelStyle = .rounded
        aiModelRefreshButton.title = AppText.settingsAIModelRefreshButton
        aiModelStatusLabel.font = .systemFont(ofSize: 11)
        aiModelStatusLabel.textColor = .secondaryLabelColor
        aiModelStatusLabel.maximumNumberOfLines = 0

        configureSecondaryLabel(aiHelpLabel, text: AppText.settingsAIHelp)

        let keyButtonRow = NSStackView(views: [aiKeyPrimaryButton, aiKeySecondaryButton])
        keyButtonRow.orientation = .horizontal
        keyButtonRow.spacing = 8
        keyButtonRow.alignment = .centerY

        container.addSubview(aiSectionTitleLabel)
        container.addSubview(aiProviderLabel)
        container.addSubview(aiProviderPopUp)
        container.addSubview(aiKeyLabel)
        container.addSubview(aiKeyField)
        container.addSubview(keyButtonRow)
        container.addSubview(aiKeyStatusLabel)
        container.addSubview(aiBaseURLLabel)
        container.addSubview(aiBaseURLField)
        container.addSubview(aiModelLabel)
        container.addSubview(aiModelPopUp)
        container.addSubview(aiModelRefreshButton)
        container.addSubview(aiModelStatusLabel)
        container.addSubview(aiHelpLabel)

        aiSectionTitleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        aiProviderLabel.snp.makeConstraints { make in
            make.top.equalTo(aiSectionTitleLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        aiProviderPopUp.snp.makeConstraints { make in
            make.top.equalTo(aiProviderLabel.snp.bottom).offset(6)
            make.leading.equalToSuperview()
            make.width.equalTo(260)
        }
        aiKeyLabel.snp.makeConstraints { make in
            make.top.equalTo(aiProviderPopUp.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
        }
        aiKeyField.snp.makeConstraints { make in
            make.top.equalTo(aiKeyLabel.snp.bottom).offset(6)
            make.leading.equalToSuperview()
            make.trailing.equalTo(keyButtonRow.snp.leading).offset(-8)
            make.height.equalTo(26)
        }
        keyButtonRow.snp.makeConstraints { make in
            make.centerY.equalTo(aiKeyField)
            make.trailing.equalToSuperview()
        }
        keyButtonRow.setContentHuggingPriority(.required, for: .horizontal)
        keyButtonRow.setContentCompressionResistancePriority(.required, for: .horizontal)
        aiKeyStatusLabel.snp.makeConstraints { make in
            make.top.equalTo(aiKeyField.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
        }
        aiBaseURLLabel.snp.makeConstraints { make in
            make.top.equalTo(aiKeyStatusLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
        }
        aiBaseURLField.snp.makeConstraints { make in
            make.top.equalTo(aiBaseURLLabel.snp.bottom).offset(6)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(26)
        }
        aiModelLabel.snp.makeConstraints { make in
            make.top.equalTo(aiBaseURLField.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview()
        }
        aiModelPopUp.snp.makeConstraints { make in
            make.top.equalTo(aiModelLabel.snp.bottom).offset(6)
            make.leading.equalToSuperview()
            make.trailing.equalTo(aiModelRefreshButton.snp.leading).offset(-8)
        }
        aiModelRefreshButton.snp.makeConstraints { make in
            make.centerY.equalTo(aiModelPopUp)
            make.trailing.equalToSuperview()
        }
        aiModelRefreshButton.setContentHuggingPriority(.required, for: .horizontal)
        aiModelRefreshButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        aiModelStatusLabel.snp.makeConstraints { make in
            make.top.equalTo(aiModelPopUp.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
        }
        aiHelpLabel.snp.makeConstraints { make in
            make.top.equalTo(aiModelStatusLabel.snp.bottom).offset(6)
            make.leading.trailing.bottom.equalToSuperview()
        }

        return container
    }

    func makeSaveDirectorySection() -> NSView {
        let container = NSView()

        let sectionTitle = makeSectionTitle(AppLocalization.text("settings.save.section"))

        saveDirectoryLabel.font = .systemFont(ofSize: 12)
        saveDirectoryLabel.textColor = .secondaryLabelColor
        saveDirectoryLabel.maximumNumberOfLines = 2

        let chooseButton = NSButton(
            title: AppLocalization.text("settings.save.choose"),
            target: self,
            action: #selector(handleChooseSaveDirectory)
        )
        let clearButton = NSButton(
            title: AppLocalization.text("settings.save.clear"),
            target: self,
            action: #selector(handleClearSaveDirectory)
        )

        let helpLabel = makeSecondaryLabel(AppLocalization.text("settings.save.help"))

        container.addSubview(sectionTitle)
        container.addSubview(saveDirectoryLabel)
        container.addSubview(chooseButton)
        container.addSubview(clearButton)
        container.addSubview(helpLabel)

        sectionTitle.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        saveDirectoryLabel.snp.makeConstraints { make in
            make.top.equalTo(sectionTitle.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview()
        }
        chooseButton.snp.makeConstraints { make in
            make.top.equalTo(saveDirectoryLabel.snp.bottom).offset(8)
            make.leading.equalToSuperview()
        }
        clearButton.snp.makeConstraints { make in
            make.centerY.equalTo(chooseButton)
            make.leading.equalTo(chooseButton.snp.trailing).offset(12)
        }
        helpLabel.snp.makeConstraints { make in
            make.top.equalTo(chooseButton.snp.bottom).offset(6)
            make.leading.trailing.bottom.equalToSuperview()
        }

        return container
    }
}

// MARK: - AI Configuration Helpers

private extension SettingsViewController {
    func rebuildAIProviderItems() {
        aiProviderPopUp.removeAllItems()
        aiProviderPopUp.addItems(withTitles: AIProvider.allCases.map(\.displayName))
    }

    func reloadAIConfigurationValues() {
        rebuildAIProviderItems()

        let provider = AppSettings.resolvedAIProvider(userDefaults: userDefaults)
        aiProviderPopUp.selectItem(at: AIProvider.allCases.firstIndex(of: provider) ?? 0)

        let storedBaseURL = userDefaults.string(forKey: AppSettings.aiAnalysisBaseURLKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        aiBaseURLField.stringValue = storedBaseURL.isEmpty ? provider.defaultBaseURL : storedBaseURL

        isEditingAIKey = false
        refreshAIKeyDisplay(clearFieldWhenEditing: false)
        refreshAIModelsForCurrentURL(fetchRemote: true)
    }

    func effectiveCurrentBaseURL() -> String {
        let fieldURL = aiBaseURLField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if !fieldURL.isEmpty {
            return fieldURL
        }
        return selectedAIProvider().defaultBaseURL
    }

    func populateModelPopUp(models: [String], preferredSelection: String?) {
        var seen = Set<String>()
        let deduped = models
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }

        aiModelPopUp.removeAllItems()
        guard !deduped.isEmpty else {
            availableAIModels = []
            aiModelPopUp.addItem(withTitle: AppText.settingsAIModelEmptyOption)
            aiModelPopUp.isEnabled = false
            return
        }

        availableAIModels = deduped
        aiModelPopUp.isEnabled = true
        aiModelPopUp.addItems(withTitles: deduped)

        let providerDefault = selectedAIProvider().defaultModel
        let chosenIndex: Int
        if let preferredSelection, let index = deduped.firstIndex(of: preferredSelection) {
            chosenIndex = index
        } else if !providerDefault.isEmpty, let index = deduped.firstIndex(of: providerDefault) {
            chosenIndex = index
        } else {
            chosenIndex = 0
        }

        aiModelPopUp.selectItem(at: chosenIndex)
        userDefaults.set(deduped[chosenIndex], forKey: AppSettings.aiAnalysisModelKey)
    }

    func refreshAIModelsForCurrentURL(fetchRemote: Bool) {
        let baseURL = effectiveCurrentBaseURL()
        let provider = selectedAIProvider()
        let storedModel = userDefaults.string(forKey: AppSettings.aiAnalysisModelKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        var fallbackModels = AppSettings.presetAIModels(forBaseURL: baseURL, provider: provider)
        if !storedModel.isEmpty, !fallbackModels.contains(storedModel) {
            fallbackModels.insert(storedModel, at: 0)
        }

        populateModelPopUp(models: fallbackModels, preferredSelection: storedModel.isEmpty ? nil : storedModel)

        modelFetchTask?.cancel()
        modelFetchTask = nil

        let apiKey = AppSettings.configuredAIAPIKey(userDefaults: userDefaults)
        guard fetchRemote, !apiKey.isEmpty, !baseURL.isEmpty else {
            aiModelRefreshButton.isEnabled = true
            aiModelStatusLabel.stringValue = fallbackModels.isEmpty
                ? AppText.settingsAIModelFetchFailedEmptyStatus
                : AppText.settingsAIModelPresetStatus
            aiModelStatusLabel.textColor = .secondaryLabelColor
            return
        }

        aiModelStatusLabel.stringValue = AppText.settingsAIModelLoadingStatus
        aiModelStatusLabel.textColor = .secondaryLabelColor
        aiModelRefreshButton.isEnabled = false

        let fetcher = modelFetcher
        modelFetchTask = Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                if self.effectiveCurrentBaseURL() == baseURL {
                    self.aiModelRefreshButton.isEnabled = true
                    self.onModelsRefreshCompleted?()
                }
            }

            do {
                let fetchedModels = try await fetcher(baseURL, apiKey)
                guard !Task.isCancelled, self.effectiveCurrentBaseURL() == baseURL else {
                    return
                }
                let currentStoredModel = self.userDefaults.string(forKey: AppSettings.aiAnalysisModelKey)?
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                self.populateModelPopUp(
                    models: fetchedModels,
                    preferredSelection: (currentStoredModel?.isEmpty == false) ? currentStoredModel : nil
                )
                self.aiModelStatusLabel.stringValue = AppText.settingsAIModelLoadedStatus(self.availableAIModels.count)
                self.aiModelStatusLabel.textColor = .secondaryLabelColor
            } catch {
                guard !Task.isCancelled, self.effectiveCurrentBaseURL() == baseURL else {
                    return
                }
                self.aiModelStatusLabel.stringValue = self.availableAIModels.isEmpty
                    ? AppText.settingsAIModelFetchFailedEmptyStatus
                    : AppText.settingsAIModelFetchFailedPresetStatus
                self.aiModelStatusLabel.textColor = .secondaryLabelColor
            }
        }
    }

    func refreshAIKeyDisplay(clearFieldWhenEditing: Bool) {
        let savedKey = AppSettings.configuredAIAPIKey(userDefaults: userDefaults)

        if !savedKey.isEmpty && !isEditingAIKey {
            aiKeyField.stringValue = AppSettings.maskedAIAPIKey(savedKey)
            aiKeyField.placeholderString = AppText.settingsAIKeyPlaceholder
            aiKeyField.isEditable = false
            aiKeyField.isSelectable = false
            aiKeyPrimaryButton.title = AppText.settingsAIKeyChangeButton
            aiKeySecondaryButton.title = AppText.settingsAIKeyClearButton
            aiKeySecondaryButton.isHidden = false
            aiKeyStatusLabel.stringValue = AppText.settingsAIKeyConfiguredStatus
            aiKeyStatusLabel.textColor = .secondaryLabelColor
            return
        }

        if clearFieldWhenEditing {
            aiKeyField.stringValue = ""
        } else if savedKey.isEmpty && !isEditingAIKey {
            aiKeyField.stringValue = ""
        }

        aiKeyField.placeholderString = AppText.settingsAIKeyPlaceholder
        aiKeyField.isEditable = true
        aiKeyField.isSelectable = true
        aiKeyPrimaryButton.title = AppText.settingsAIKeySaveButton

        if !savedKey.isEmpty {
            aiKeySecondaryButton.title = AppText.cancelButton
            aiKeySecondaryButton.isHidden = false
        } else {
            aiKeySecondaryButton.isHidden = true
        }

        aiKeyStatusLabel.stringValue = AppText.settingsAIKeyNotConfiguredStatus
        aiKeyStatusLabel.textColor = .secondaryLabelColor
    }

    func selectedAIProvider() -> AIProvider {
        let index = aiProviderPopUp.indexOfSelectedItem
        guard AIProvider.allCases.indices.contains(index) else {
            return .openAI
        }
        return AIProvider.allCases[index]
    }

    func persistBaseURLAndSyncProvider() {
        let trimmedBaseURL = aiBaseURLField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedBaseURL.isEmpty {
            userDefaults.removeObject(forKey: AppSettings.aiAnalysisBaseURLKey)
        } else {
            userDefaults.set(trimmedBaseURL, forKey: AppSettings.aiAnalysisBaseURLKey)
        }

        if let inferred = AppSettings.inferredAIProvider(fromBaseURL: trimmedBaseURL) {
            if let index = AIProvider.allCases.firstIndex(of: inferred) {
                aiProviderPopUp.selectItem(at: index)
            }
            userDefaults.set(inferred.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        } else if !trimmedBaseURL.isEmpty {
            if let index = AIProvider.allCases.firstIndex(of: .custom) {
                aiProviderPopUp.selectItem(at: index)
            }
            userDefaults.set(AIProvider.custom.rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        } else {
            userDefaults.set(selectedAIProvider().rawValue, forKey: AppSettings.aiAnalysisProviderKey)
        }
    }

    func commitEnteredAIKey() {
        let candidate = aiKeyField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !candidate.isEmpty else {
            aiKeyStatusLabel.stringValue = AppText.settingsAIKeyEmptyError
            aiKeyStatusLabel.textColor = .systemRed
            return
        }

        persistBaseURLAndSyncProvider()
        userDefaults.set(candidate, forKey: AppSettings.aiAnalysisAPIKeyKey)
        isEditingAIKey = false
        refreshAIKeyDisplay(clearFieldWhenEditing: false)
        view.window?.makeFirstResponder(nil)
        refreshAIModelsForCurrentURL(fetchRemote: true)
    }
}

// MARK: - Actions

private extension SettingsViewController {
    @objc func languageChanged() {
        let selected = AppLanguage.allCases[languagePopUp.indexOfSelectedItem]
        userDefaults.set(selected.storageValue, forKey: AppSettings.appLanguageKey)
        NotificationCenter.default.post(name: .appLanguageDidChange, object: nil)
    }

    @objc func appearanceChanged() {
        let selected = AppAppearance.allCases[appearancePopUp.indexOfSelectedItem]
        userDefaults.set(selected.storageValue, forKey: AppSettings.appAppearanceKey)
        AppThemeCoordinator.shared.applyCurrentAppearance()
    }

    @objc func aiProviderChanged() {
        let provider = selectedAIProvider()
        userDefaults.set(provider.rawValue, forKey: AppSettings.aiAnalysisProviderKey)

        if provider != .custom {
            aiBaseURLField.stringValue = provider.defaultBaseURL
            userDefaults.set(provider.defaultBaseURL, forKey: AppSettings.aiAnalysisBaseURLKey)
            if !provider.defaultModel.isEmpty {
                userDefaults.set(provider.defaultModel, forKey: AppSettings.aiAnalysisModelKey)
            }
        } else {
            persistBaseURLAndSyncProvider()
        }

        refreshAIModelsForCurrentURL(fetchRemote: true)
    }

    @objc func handleAIKeyPrimaryAction() {
        if !isEditingAIKey && AppSettings.hasConfiguredAIAPIKey(userDefaults: userDefaults) {
            isEditingAIKey = true
            refreshAIKeyDisplay(clearFieldWhenEditing: true)
            view.window?.makeFirstResponder(aiKeyField)
            return
        }

        commitEnteredAIKey()
    }

    @objc func handleAIKeyFieldSubmit() {
        guard aiKeyField.isEditable else {
            return
        }

        commitEnteredAIKey()
    }

    @objc func handleAIKeySecondaryAction() {
        if isEditingAIKey {
            isEditingAIKey = false
            refreshAIKeyDisplay(clearFieldWhenEditing: false)
            view.window?.makeFirstResponder(nil)
            return
        }

        userDefaults.removeObject(forKey: AppSettings.aiAnalysisAPIKeyKey)
        isEditingAIKey = false
        aiKeyField.stringValue = ""
        refreshAIKeyDisplay(clearFieldWhenEditing: true)
        refreshAIModelsForCurrentURL(fetchRemote: false)
    }

    @objc func handleAIBaseURLChanged() {
        persistBaseURLAndSyncProvider()
        refreshAIModelsForCurrentURL(fetchRemote: true)
    }

    @objc func aiModelChanged() {
        let index = aiModelPopUp.indexOfSelectedItem
        guard availableAIModels.indices.contains(index) else {
            return
        }
        userDefaults.set(availableAIModels[index], forKey: AppSettings.aiAnalysisModelKey)
    }

    @objc func handleRefreshAIModels() {
        persistBaseURLAndSyncProvider()
        refreshAIModelsForCurrentURL(fetchRemote: true)
    }

    @objc func handleChooseSaveDirectory() { chooseSaveDirectory() }
    @objc func handleClearSaveDirectory() { clearSaveDirectory() }

    func beginHotKeyRecording() {
        let current = ScreenshotHotKey(
            storageValue: userDefaults.string(forKey: AppSettings.screenshotHotKeyKey)
                ?? AppSettings.screenshotHotKeyDefaultValue
        ) ?? .screenshot
        previousHotKey = current
        pendingHotKey = nil
        hotKeyErrorLabel.stringValue = ""
        // 录制期间暂停当前全局热键，避免按下原热键时直接触发全屏截屏
        globalHotKeyService.suspend()
        hotKeyField.isRecordingHotKey = true
    }

    func commitHotKey() {
        guard let pendingHotKey else {
            hotKeyErrorLabel.stringValue = AppLocalization.text("settings.hotkey.error.no_primary_key")
            return
        }

        if globalHotKeyService.updateHotKey(pendingHotKey) {
            userDefaults.set(pendingHotKey.storageValue, forKey: AppSettings.screenshotHotKeyKey)
            hotKeyField.resetRecordingState(displayedValue: pendingHotKey.displayName)
            self.pendingHotKey = nil
            hotKeyErrorLabel.stringValue = ""
        } else {
            hotKeyErrorLabel.stringValue = AppLocalization.text("settings.hotkey.error.registration_failed")
            cancelHotKeyRecording()
        }
    }

    func cancelHotKeyRecording() {
        let fallback = previousHotKey ?? .screenshot
        _ = globalHotKeyService.resume()
        hotKeyField.resetRecordingState(displayedValue: fallback.displayName)
        pendingHotKey = nil
    }

    func chooseSaveDirectory() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.prompt = AppLocalization.text("settings.save.choose")
        panel.message = AppLocalization.text("settings.save.panel_message")

        let currentPath = userDefaults.string(forKey: AppSettings.saveDirectoryPathKey) ?? ""
        if currentPath.isEmpty == false {
            panel.directoryURL = URL(fileURLWithPath: currentPath, isDirectory: true)
        } else {
            panel.directoryURL = FileManager.default.homeDirectoryForCurrentUser
        }

        guard panel.runModal() == .OK, let selectedDirectoryURL = panel.url else {
            return
        }

        do {
            let bookmarkData = try selectedDirectoryURL.bookmarkData(
                options: .withSecurityScope,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
            userDefaults.set(bookmarkData, forKey: AppSettings.saveDirectoryBookmarkDataKey)
            userDefaults.set(selectedDirectoryURL.path, forKey: AppSettings.saveDirectoryPathKey)
            saveDirectoryLabel.stringValue = selectedDirectoryURL.path
        } catch {
            print("Save directory bookmark creation failed: \(error.localizedDescription)")
        }
    }

    func clearSaveDirectory() {
        userDefaults.set("", forKey: AppSettings.saveDirectoryPathKey)
        userDefaults.set(Data(), forKey: AppSettings.saveDirectoryBookmarkDataKey)
        saveDirectoryLabel.stringValue = currentSaveDirectoryPath
    }
}

// MARK: - NSTextFieldDelegate

extension SettingsViewController: NSTextFieldDelegate {
    func controlTextDidEndEditing(_ obj: Notification) {
        guard let textField = obj.object as? NSTextField else {
            return
        }

        if textField === aiBaseURLField {
            persistBaseURLAndSyncProvider()
            refreshAIModelsForCurrentURL(fetchRemote: true)
        }
    }
}

// MARK: - Scroll Document View

private final class SettingsFlippedDocumentView: NSView {
    override var isFlipped: Bool {
        true
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let appLanguageDidChange = Notification.Name("appLanguageDidChange")
}
