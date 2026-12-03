//
//  AppSettings.swift
//  TYScreenShotTool
//
//  Created by Ethan on 2026/6/6.
//

import Foundation

/// AI 接口协议格式
enum AIAPIWireFormat: Equatable {
    case openAIResponses
    case chatCompletions
}

/// 预设与自定义 AI 服务供应商
enum AIProvider: String, CaseIterable, Equatable {
    case openAI = "openai"
    case deepSeek = "deepseek"
    case openRouter = "openrouter"
    case qwen = "qwen"
    case zhipu = "zhipu"
    case gemini = "gemini"
    case custom = "custom"

    var displayName: String {
        switch self {
        case .openAI:
            return "OpenAI"
        case .deepSeek:
            return "DeepSeek"
        case .openRouter:
            return "OpenRouter"
        case .qwen:
            return "Qwen (DashScope)"
        case .zhipu:
            return "Zhipu GLM"
        case .gemini:
            return "Gemini"
        case .custom:
            return AppText.settingsAIProviderCustom
        }
    }

    var defaultBaseURL: String {
        switch self {
        case .openAI:
            return "https://api.openai.com"
        case .deepSeek:
            return "https://api.deepseek.com"
        case .openRouter:
            return "https://openrouter.ai/api/v1"
        case .qwen:
            return "https://dashscope.aliyuncs.com/compatible-mode/v1"
        case .zhipu:
            return "https://open.bigmodel.cn/api/paas/v4"
        case .gemini:
            return "https://generativelanguage.googleapis.com/v1beta/openai"
        case .custom:
            return ""
        }
    }

    var defaultModel: String {
        switch self {
        case .openAI:
            return AppSettings.aiAnalysisModelDefaultValue
        case .deepSeek:
            return "deepseek-flash"
        case .openRouter:
            return "openai/gpt-4o-mini"
        case .qwen:
            return "qwen-plus"
        case .zhipu:
            return "glm-4-flash"
        case .gemini:
            return "gemini-2.5-flash"
        case .custom:
            return ""
        }
    }

    var presetModels: [String] {
        switch self {
        case .openAI:
            return ["gpt-5.4-mini", "gpt-5.4", "gpt-4.1-mini", "gpt-4.1", "gpt-4o-mini", "gpt-4o"]
        case .deepSeek:
            return ["deepseek-flash", "deepseek-v4-pro", "deepseek-chat", "deepseek-reasoner"]
        case .openRouter:
            return [
                "openai/gpt-4o-mini",
                "openai/gpt-4.1-mini",
                "anthropic/claude-3.5-sonnet",
                "deepseek/deepseek-chat",
                "google/gemini-2.5-flash",
            ]
        case .qwen:
            return ["qwen-plus", "qwen-turbo", "qwen-max", "qwen-long"]
        case .zhipu:
            return ["glm-4-flash", "glm-4-air", "glm-4-plus"]
        case .gemini:
            return ["gemini-2.5-flash", "gemini-2.5-pro", "gemini-2.0-flash"]
        case .custom:
            return []
        }
    }

    var knownHostSuffix: String? {
        switch self {
        case .openAI:
            return "api.openai.com"
        case .deepSeek:
            return "api.deepseek.com"
        case .openRouter:
            return "openrouter.ai"
        case .qwen:
            return "dashscope.aliyuncs.com"
        case .zhipu:
            return "open.bigmodel.cn"
        case .gemini:
            return "generativelanguage.googleapis.com"
        case .custom:
            return nil
        }
    }

    var wireFormat: AIAPIWireFormat {
        switch self {
        case .openAI:
            return .openAIResponses
        case .deepSeek, .openRouter, .qwen, .zhipu, .gemini, .custom:
            return .chatCompletions
        }
    }
}

/// 应用设置配置
///
/// 定义应用偏好设置的键名和默认值，统一管理 UserDefaults 存储。
enum AppSettings {
    /// 截图快捷键配置键
    static let screenshotHotKeyKey = "settings.screenshotHotKey"
    /// 截图快捷键默认值
    static let screenshotHotKeyDefaultValue = ScreenshotHotKey.screenshot.storageValue
    /// 保存目录路径键（已废弃，使用书签方式）
    static let saveDirectoryPathKey = "settings.saveDirectoryPath"
    /// 保存目录书签数据键
    static let saveDirectoryBookmarkDataKey = "settings.saveDirectoryBookmarkData"
    /// AI 使用 Vision 文字提取开关键
    static let aiUseVisionTextExtractionKey = "settings.aiUseVisionTextExtraction"
    /// AI 使用 Vision 文字提取默认值
    static let aiUseVisionTextExtractionDefaultValue = false
    /// App 语言设置键
    static let appLanguageKey = "settings.appLanguage"
    /// App 语言默认值
    static let appLanguageDefaultValue = AppLanguage.system.storageValue
    /// App 外观设置键
    static let appAppearanceKey = "settings.appAppearance"
    /// App 外观默认值
    static let appAppearanceDefaultValue = AppAppearance.system.storageValue
    /// AI 分析供应商
    static let aiAnalysisProviderKey = "local.aiAnalysis.provider"
    /// AI 分析供应商默认值
    static let aiAnalysisProviderDefaultValue = AIProvider.openAI.rawValue
    /// AI 分析 API 密钥
    static let aiAnalysisAPIKeyKey = "local.aiAnalysis.openAIAPIKey"
    /// AI 分析 API 基础 URL
    static let aiAnalysisBaseURLKey = "local.aiAnalysis.baseURL"
    /// AI 分析模型名称
    static let aiAnalysisModelKey = "local.aiAnalysis.model"
    /// AI 分析 API 基础 URL 默认值
    static let aiAnalysisBaseURLDefaultValue = "https://api.openai.com"
    /// AI 分析模型默认值
    static let aiAnalysisModelDefaultValue = "gpt-5.4-mini"
    /// 是否显示 AI 功能入口（保留兼容键常量，功能入口已在 Debug/Release 统一直接展示）
    static let showAIEntrancesKey = "settings.showAIEntrances"
    /// 显示 AI 功能入口默认值
    static let showAIEntrancesDefaultValue = false

    /// Debug 与 Release 统一显示工具栏 AI 入口，未绑定 Key 时由点击时提示前往绑定。
    static var effectiveShowAIEntrances: Bool {
        true
    }

    /// 读取已配置的 AI API Key（去除首尾空白）。
    static func configuredAIAPIKey(userDefaults: UserDefaults = .standard) -> String {
        userDefaults.string(forKey: aiAnalysisAPIKeyKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    /// 判断是否已绑定非空 AI API Key。
    static func hasConfiguredAIAPIKey(userDefaults: UserDefaults = .standard) -> Bool {
        !configuredAIAPIKey(userDefaults: userDefaults).isEmpty
    }

    /// 对 API Key 进行脱敏展示：前面全部替换为 `*`，仅保留最后两位字符。
    static func maskedAIAPIKey(_ key: String) -> String {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return ""
        }

        guard trimmed.count > 2 else {
            return String(repeating: "*", count: trimmed.count)
        }

        return String(repeating: "*", count: trimmed.count - 2) + String(trimmed.suffix(2))
    }

    /// 根据 Base URL 识别对应的已知 AI 供应商。
    static func inferredAIProvider(fromBaseURL rawValue: String?) -> AIProvider? {
        let normalizedBaseURL = normalizeBaseURL(rawValue)
        guard !normalizedBaseURL.isEmpty else {
            return nil
        }

        if let exactMatch = AIProvider.allCases.first(where: {
            $0 != .custom && normalizeBaseURL($0.defaultBaseURL) == normalizedBaseURL
        }) {
            return exactMatch
        }

        let trimmed = (rawValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if let host = URLComponents(string: trimmed)?.host?.lowercased() {
            if let hostMatch = AIProvider.allCases.first(where: { provider in
                guard let knownHost = provider.knownHostSuffix else { return false }
                return host == knownHost || host.hasSuffix("." + knownHost)
            }) {
                return hostMatch
            }
        }

        return nil
    }

    /// 根据 Base URL（及回退供应商）获取内置预设模型列表。
    static func presetAIModels(forBaseURL rawBaseURL: String?, provider: AIProvider? = nil) -> [String] {
        if let inferred = inferredAIProvider(fromBaseURL: rawBaseURL), !inferred.presetModels.isEmpty {
            return inferred.presetModels
        }
        if let provider, provider != .custom {
            return provider.presetModels
        }
        return []
    }

    /// 解析当前选择的 AI 供应商；若未显式保存则根据 Base URL 推断。
    static func resolvedAIProvider(userDefaults: UserDefaults = .standard) -> AIProvider {
        if let rawProvider = userDefaults.string(forKey: aiAnalysisProviderKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           let provider = AIProvider(rawValue: rawProvider) {
            return provider
        }

        let rawBaseURL = userDefaults.string(forKey: aiAnalysisBaseURLKey)
        if normalizeBaseURL(rawBaseURL).isEmpty {
            return .openAI
        }

        return inferredAIProvider(fromBaseURL: rawBaseURL) ?? .custom
    }

    private static func normalizeBaseURL(_ rawValue: String?) -> String {
        (rawValue ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            .lowercased()
    }
}
