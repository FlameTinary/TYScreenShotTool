//
//  WindowSelectionService.swift
//  TYScreenShotTool
//
//  Created by Ethan on 2026/6/19.
//

import AppKit
import CoreGraphics

/// 窗口选择候选
///
/// 表示一个可选择的窗口信息。
struct WindowSelectionCandidate {
    /// 窗口边框
    let frame: CGRect
    /// 窗口所属应用名称
    let ownerName: String
    /// 窗口 ID
    let windowID: CGWindowID
}

/// 窗口选择服务
///
/// 提供屏幕上窗口的检测和选择功能。
final class WindowSelectionService {
    func candidateWindow(at screenPoint: CGPoint) -> WindowSelectionCandidate? {
        guard let screen = screenContaining(screenPoint) else {
            return nil
        }

        let cgPoint = cgPoint(from: screenPoint, on: screen)

        guard let windowInfos = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }

        for windowInfo in windowInfos {
            guard let candidate = candidate(from: windowInfo, on: screen), candidate.cgFrame.contains(cgPoint) else {
                continue
            }

            return WindowSelectionCandidate(
                frame: candidate.frame,
                ownerName: candidate.ownerName,
                windowID: candidate.windowID
            )
        }

        return nil
    }
}

private extension WindowSelectionService {
    struct ResolvedWindowCandidate {
        let frame: CGRect
        let cgFrame: CGRect
        let ownerName: String
        let windowID: CGWindowID
    }

    func candidate(from windowInfo: [String: Any], on screen: NSScreen) -> ResolvedWindowCandidate? {
        guard let ownerPID = windowInfo[kCGWindowOwnerPID as String] as? pid_t,
              ownerPID != ProcessInfo.processInfo.processIdentifier else {
            return nil
        }

        guard let cgBounds = windowInfo[kCGWindowBounds as String] as? [String: Any],
              let cgFrame = CGRect(dictionaryRepresentation: cgBounds as CFDictionary),
              cgFrame.width > 40,
              cgFrame.height > 40 else {
            return nil
        }

        guard let windowNumber = windowInfo[kCGWindowNumber as String] as? NSNumber else {
            return nil
        }

        let ownerName = (windowInfo[kCGWindowOwnerName as String] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard ownerName.isEmpty == false else {
            return nil
        }

        let layer = windowInfo[kCGWindowLayer as String] as? Int ?? 0
        guard layer == 0 else {
            return nil
        }

        let alpha = windowInfo[kCGWindowAlpha as String] as? Double ?? 1
        guard alpha > 0 else {
            return nil
        }

        guard let frame = appKitScreenFrame(from: cgFrame, on: screen),
              frameContainedInScreen(frame, screen: screen),
              frame.width > 40,
              frame.height > 40 else {
            return nil
        }

        return ResolvedWindowCandidate(
            frame: frame,
            cgFrame: cgFrame,
            ownerName: ownerName,
            windowID: CGWindowID(windowNumber.uint32Value)
        )
    }

    func appKitScreenFrame(from cgFrame: CGRect, on _: NSScreen) -> CGRect? {
        guard let primaryMaxY = primaryScreenMaxY() else {
            return nil
        }

        let convertedY = primaryMaxY - cgFrame.origin.y - cgFrame.height

        let frame = CGRect(
            x: cgFrame.origin.x,
            y: convertedY,
            width: cgFrame.width,
            height: cgFrame.height
        )

        return frame.isNull ? nil : frame
    }

    func frameContainedInScreen(_ frame: CGRect, screen: NSScreen) -> Bool {
        screen.frame.minX <= frame.minX &&
            screen.frame.maxX >= frame.maxX &&
            screen.frame.minY <= frame.minY &&
            screen.frame.maxY >= frame.maxY
    }

    func screenContaining(_ point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) }
    }

    func cgPoint(from point: CGPoint, on screen: NSScreen) -> CGPoint {
        let primaryMaxY = primaryScreenMaxY() ?? screen.frame.maxY
        return CGPoint(x: point.x, y: primaryMaxY - point.y)
    }

    func primaryScreenMaxY() -> CGFloat? {
        (NSScreen.screens.first { $0.frame.origin == .zero } ?? NSScreen.screens.first)?.frame.maxY
    }
}
