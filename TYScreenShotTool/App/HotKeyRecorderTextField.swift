//
//  HotKeyRecorderTextField.swift
//  TYScreenShotTool
//
//  Created by Codex on 2026/6/22.
//

import AppKit
import Carbon

@MainActor
final class HotKeyRecorderTextField: NSTextField {
    var onBeginRecording: (() -> Void)?
    var onCandidateChanged: ((ScreenshotHotKey?) -> Void)?
    var onCommit: (() -> Void)?
    var onCancel: (() -> Void)?

    private var currentModifiers: UInt32 = 0
    private var currentCandidate: ScreenshotHotKey?
    nonisolated(unsafe) private var outsideClickMonitor: Any?
    nonisolated(unsafe) private var keyEventMonitor: Any?

    var isRecordingHotKey = false {
        didSet {
            if isRecordingHotKey && oldValue == false {
                currentModifiers = 0
                currentCandidate = nil
                stringValue = ""
            }
            updateAppearance()
            updateOutsideClickMonitor()
            updateKeyEventMonitor()
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        // 必须同时关闭 isEditable 与 isSelectable，防止点击时激活 field editor 抢走 firstResponder
        isEditable = false
        isSelectable = false
        isBordered = false
        drawsBackground = true
        focusRingType = .none
        alignment = .center
        font = .systemFont(ofSize: 13)
        wantsLayer = true
        layer?.cornerRadius = 6
        layer?.borderWidth = 1
        updateAppearance()
    }

    deinit {
        if let outsideClickMonitor {
            NSEvent.removeMonitor(outsideClickMonitor)
        }
        if let keyEventMonitor {
            NSEvent.removeMonitor(keyEventMonitor)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var acceptsFirstResponder: Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {
        // 不调用 super.mouseDown，避免 NSTextField 内部触发文本选择或丢失录制焦点
        window?.makeFirstResponder(self)
        if isRecordingHotKey == false {
            onBeginRecording?()
        }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if isRecordingHotKey {
            return handleRecordedKeyEvent(event)
        }
        return super.performKeyEquivalent(with: event)
    }

    override func keyDown(with event: NSEvent) {
        guard isRecordingHotKey else {
            return
        }

        _ = handleRecordedKeyEvent(event)
    }

    override func flagsChanged(with event: NSEvent) {
        guard isRecordingHotKey else {
            return
        }

        handleRecordedFlagsChanged(event)
    }

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned, isRecordingHotKey {
            onCancel?()
        }
        return resigned
    }

    @discardableResult
    func handleRecordedKeyEvent(_ event: NSEvent) -> Bool {
        guard isRecordingHotKey else {
            return false
        }

        if event.keyCode == UInt16(kVK_Return) || event.keyCode == UInt16(kVK_ANSI_KeypadEnter) {
            onCommit?()
            return true
        }

        if event.keyCode == UInt16(kVK_Escape) {
            onCancel?()
            return true
        }

        // 直接从按键事件读取修饰键，避免 flagsChanged 与事件顺序不一致
        let modifiers = event.carbonModifiers
        if let candidate = ScreenshotHotKey.makeRecordedCandidate(
            keyCode: UInt32(event.keyCode),
            modifiers: modifiers
        ) {
            currentCandidate = candidate
            stringValue = candidate.displayName
            onCandidateChanged?(candidate)
        }
        return true
    }

    func handleRecordedFlagsChanged(_ event: NSEvent) {
        guard isRecordingHotKey else {
            return
        }

        currentModifiers = event.carbonModifiers
        if currentCandidate == nil {
            stringValue = event.modifierSymbolsDisplayName
            onCandidateChanged?(nil)
        }
    }

    func resetRecordingState(displayedValue: String) {
        currentModifiers = 0
        currentCandidate = nil
        stringValue = displayedValue
        isRecordingHotKey = false
    }

    private func updateAppearance() {
        let borderColor = isRecordingHotKey
            ? NSColor.systemBlue.withAlphaComponent(0.55)
            : NSColor.separatorColor.withAlphaComponent(0.9)
        let fillColor = isRecordingHotKey
            ? NSColor.systemBlue.withAlphaComponent(0.08)
            : NSColor.textBackgroundColor

        layer?.borderColor = borderColor.cgColor
        layer?.backgroundColor = fillColor.cgColor
        backgroundColor = fillColor
    }

    private func updateOutsideClickMonitor() {
        if isRecordingHotKey, outsideClickMonitor == nil {
            outsideClickMonitor = NSEvent.addLocalMonitorForEvents(
                matching: [.leftMouseDown, .rightMouseDown]
            ) { [weak self] event in
                guard let self, let window = self.window, event.window === window else {
                    return event
                }

                let point = self.convert(event.locationInWindow, from: nil)
                if self.bounds.contains(point) == false {
                    self.onCancel?()
                }
                return event
            }
        } else if isRecordingHotKey == false, let outsideClickMonitor {
            NSEvent.removeMonitor(outsideClickMonitor)
            self.outsideClickMonitor = nil
        }
    }

    private func updateKeyEventMonitor() {
        if isRecordingHotKey, keyEventMonitor == nil {
            // 在窗口菜单栏快捷键分发之前拦截按键事件，保证 ⌘/⌘⇧/⌘⌥ 等组合键都能被正常录制
            keyEventMonitor = NSEvent.addLocalMonitorForEvents(
                matching: [.keyDown, .flagsChanged]
            ) { [weak self] event in
                guard let self, self.isRecordingHotKey else {
                    return event
                }
                guard let window = self.window, window.isKeyWindow else {
                    return event
                }
                if let eventWindow = event.window, eventWindow !== window {
                    return event
                }

                switch event.type {
                case .keyDown:
                    return self.handleRecordedKeyEvent(event) ? nil : event
                case .flagsChanged:
                    self.handleRecordedFlagsChanged(event)
                    return event
                default:
                    return event
                }
            }
        } else if isRecordingHotKey == false, let keyEventMonitor {
            NSEvent.removeMonitor(keyEventMonitor)
            self.keyEventMonitor = nil
        }
    }
}

// MARK: - Private Helpers

private extension NSEvent {
    var carbonModifiers: UInt32 {
        var value: UInt32 = 0
        if modifierFlags.contains(.command) { value |= UInt32(cmdKey) }
        if modifierFlags.contains(.shift) { value |= UInt32(shiftKey) }
        if modifierFlags.contains(.option) { value |= UInt32(optionKey) }
        if modifierFlags.contains(.control) { value |= UInt32(controlKey) }
        return value
    }

    var modifierSymbolsDisplayName: String {
        var parts: [String] = []
        if modifierFlags.contains(.command) { parts.append("⌘") }
        if modifierFlags.contains(.shift) { parts.append("⇧") }
        if modifierFlags.contains(.option) { parts.append("⌥") }
        if modifierFlags.contains(.control) { parts.append("⌃") }
        return parts.joined()
    }
}
