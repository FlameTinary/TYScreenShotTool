//
//  AIAnalysisPreviewContentView.swift
//  TYScreenShotTool
//
//  Created by Codex on 2026/6/22.
//

import AppKit
import SnapKit

enum AIAnalysisPreviewContent {
    case loading(message: String)
    case error(title: String, message: String)
    case result(AIAnalysisResult)
}

@MainActor
final class AIAnalysisPreviewContentView: NSView {
    private let titleLabel = NSTextField(wrappingLabelWithString: "")
    private let scrollView = NSScrollView()
    private let documentView = AIAnalysisFlippedDocumentView()
    private let bodyStack = NSStackView()
    private let copyAllButton = NSButton(title: "", target: nil, action: nil)
    private let secondaryButton = NSButton(title: "", target: nil, action: nil)
    private let retryButton = NSButton(title: "", target: nil, action: nil)
    private let closeButton = NSButton(title: "", target: nil, action: nil)
    private let topButtonRow = NSStackView()
    private let bottomButtonRow = NSStackView()

    var onCopyAll: (() -> Void)?
    var onCopySecondary: (() -> Void)?
    var onRetry: (() -> Void)?
    var onClose: (() -> Void)?

    private var currentContent: AIAnalysisPreviewContent = .loading(message: "")
    private var hasSecondary: Bool = false
    private var lastArrangedNarrow: Bool?

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        buildLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        copyAllButton.target = self
        copyAllButton.action = #selector(handleCopyAll)
        secondaryButton.target = self
        secondaryButton.action = #selector(handleCopySecondary)
        retryButton.target = self
        retryButton.action = #selector(handleRetry)
        closeButton.target = self
        closeButton.action = #selector(handleClose)
    }

    override func layout() {
        super.layout()
        let narrow = bounds.width < 340
        if lastArrangedNarrow != narrow {
            arrangeButtons()
        }
    }

    func configure(
        title: String,
        content: AIAnalysisPreviewContent,
        copyAllTitle: String,
        secondaryTitle: String?,
        retryTitle: String,
        closeTitle: String
    ) {
        currentContent = content
        titleLabel.stringValue = title
        copyAllButton.title = copyAllTitle
        secondaryButton.title = secondaryTitle ?? ""
        retryButton.title = retryTitle
        closeButton.title = closeTitle

        switch content {
        case .result:
            hasSecondary = true
            secondaryButton.isHidden = false
        default:
            hasSecondary = false
            secondaryButton.isHidden = true
        }

        let canCopyAll = onCopyAll != nil
        copyAllButton.isHidden = !canCopyAll
        copyAllButton.isEnabled = canCopyAll

        rebuildBody()
        arrangeButtons()
    }

    @objc private func handleCopyAll() { onCopyAll?() }
    @objc private func handleCopySecondary() { onCopySecondary?() }
    @objc private func handleRetry() { onRetry?() }
    @objc private func handleClose() { onClose?() }
}

// MARK: - Layout

private extension AIAnalysisPreviewContentView {
    func buildLayout() {
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.documentView = documentView

        documentView.snp.makeConstraints { make in
            make.top.leading.trailing.equalTo(scrollView.contentView)
        }

        bodyStack.orientation = .vertical
        bodyStack.spacing = 12
        bodyStack.alignment = .leading
        documentView.addSubview(bodyStack)
        bodyStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        topButtonRow.orientation = .horizontal
        topButtonRow.spacing = 10
        topButtonRow.alignment = .centerY

        bottomButtonRow.orientation = .horizontal
        bottomButtonRow.spacing = 10
        bottomButtonRow.alignment = .centerY

        addSubview(titleLabel)
        addSubview(scrollView)
        addSubview(topButtonRow)
        addSubview(bottomButtonRow)

        titleLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(16)
        }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        topButtonRow.snp.makeConstraints { make in
            make.top.equalTo(scrollView.snp.bottom).offset(8)
            make.leading.greaterThanOrEqualToSuperview().inset(16)
            make.trailing.equalToSuperview().inset(16)
        }
        bottomButtonRow.snp.makeConstraints { make in
            make.top.equalTo(topButtonRow.snp.bottom).offset(6)
            make.leading.greaterThanOrEqualToSuperview().inset(16)
            make.trailing.bottom.equalToSuperview().inset(16)
        }
    }

    func makeWrappingLabel(
        _ text: String,
        font: NSFont,
        color: NSColor = .labelColor
    ) -> NSTextField {
        let label = NSTextField(wrappingLabelWithString: text)
        label.font = font
        label.textColor = color
        label.cell?.wraps = true
        label.lineBreakMode = .byWordWrapping
        label.maximumNumberOfLines = 0
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }

    func rebuildBody() {
        bodyStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        var arrangedLabels: [NSTextField] = []

        switch currentContent {
        case let .loading(message):
            let label = makeWrappingLabel(message, font: .systemFont(ofSize: 13, weight: .medium), color: .secondaryLabelColor)
            bodyStack.addArrangedSubview(label)
            arrangedLabels.append(label)

        case let .error(title, message):
            let titleField = makeWrappingLabel(title, font: .systemFont(ofSize: 13, weight: .medium), color: .secondaryLabelColor)
            let messageField = makeWrappingLabel(message, font: .systemFont(ofSize: 13))
            bodyStack.addArrangedSubview(titleField)
            bodyStack.addArrangedSubview(messageField)
            arrangedLabels.append(contentsOf: [titleField, messageField])

        case let .result(result):
            let statusLabel = makeWrappingLabel(result.statusTitle, font: .systemFont(ofSize: 12, weight: .medium), color: .secondaryLabelColor)
            bodyStack.addArrangedSubview(statusLabel)
            arrangedLabels.append(statusLabel)

            for section in result.sections {
                let sectionTitle = makeWrappingLabel(section.title, font: .systemFont(ofSize: 13, weight: .semibold))
                let sectionContent = makeWrappingLabel(section.content, font: .systemFont(ofSize: 13))
                bodyStack.addArrangedSubview(sectionTitle)
                bodyStack.addArrangedSubview(sectionContent)
                arrangedLabels.append(contentsOf: [sectionTitle, sectionContent])
            }
        }

        for label in arrangedLabels {
            label.snp.makeConstraints { make in
                make.width.equalTo(bodyStack)
            }
        }
    }

    func arrangeButtons() {
        topButtonRow.setViews([], in: .trailing)
        bottomButtonRow.setViews([], in: .trailing)

        let narrow = bounds.width < 340
        lastArrangedNarrow = narrow
        let showCopyAll = onCopyAll != nil

        if narrow {
            var topViews: [NSView] = []
            if showCopyAll {
                topViews.append(copyAllButton)
            }
            if hasSecondary {
                topViews.append(secondaryButton)
            }
            topButtonRow.setViews(topViews, in: .trailing)

            var bottomViews: [NSView] = []
            if onRetry != nil {
                bottomViews.append(retryButton)
            }
            bottomViews.append(closeButton)
            bottomButtonRow.setViews(bottomViews, in: .trailing)
        } else {
            var allButtons: [NSView] = []
            if showCopyAll {
                allButtons.append(copyAllButton)
            }
            if hasSecondary {
                allButtons.append(secondaryButton)
            }
            if onRetry != nil {
                allButtons.append(retryButton)
            }
            allButtons.append(closeButton)
            topButtonRow.setViews(allButtons, in: .trailing)
        }
    }
}

private final class AIAnalysisFlippedDocumentView: NSView {
    override var isFlipped: Bool {
        true
    }
}
