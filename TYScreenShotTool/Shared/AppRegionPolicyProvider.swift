import Foundation
import StoreKit

extension Notification.Name {
    /// 当 StoreKit storefront 或 Debug 区域覆盖发生变化时触发，用于刷新设置页与入口可见性。
    static let regionPolicyDidChange = Notification.Name("regionPolicyDidChange")
}

/// App 端区域策略来源。
///
/// 同步判断优先读取缓存，避免截图工具栏点击时等待 StoreKit。
/// App 启动后会后台刷新 StoreKit storefront 并写入缓存。
struct AppRegionPolicyProvider {
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func currentPolicy() -> RegionPolicy {
        #if DEBUG
        if let debugOverride = normalizedStorefrontCode(
            userDefaults.string(forKey: AppSettings.debugStorefrontCodeOverrideKey)
        ) {
            return RegionPolicyResolver.policy(forStorefrontCode: debugOverride)
        }
        #endif

        return RegionPolicyResolver.policy(
            forStorefrontCode: userDefaults.string(forKey: AppSettings.cachedStorefrontCodeKey)
        )
    }

    func refreshStorefrontCache() async {
        guard let storefront = await Storefront.current,
              let storefrontCode = normalizedStorefrontCode(storefront.countryCode) else {
            return
        }

        updateCachedStorefrontCode(storefrontCode)
    }

    /// 持续监听系统 StoreKit storefront 变更（如首次加载后同步、切换 Apple ID 商店区域）。
    /// 该 API 仅读取本地 StoreKit 商店区域，不向 TShot 自建后端发起任何网络请求。
    func observeStorefrontUpdates(onChanged: (@MainActor (RegionPolicy) -> Void)? = nil) -> Task<Void, Never> {
        Task {
            for await storefront in Storefront.updates {
                guard !Task.isCancelled else { return }
                guard let storefrontCode = normalizedStorefrontCode(storefront.countryCode) else {
                    continue
                }
                let changed = updateCachedStorefrontCode(storefrontCode)
                if changed, let onChanged {
                    let updatedPolicy = RegionPolicyResolver.policy(forStorefrontCode: storefrontCode)
                    await onChanged(updatedPolicy)
                }
            }
        }
    }

    @discardableResult
    private func updateCachedStorefrontCode(_ storefrontCode: String) -> Bool {
        let previous = normalizedStorefrontCode(
            userDefaults.string(forKey: AppSettings.cachedStorefrontCodeKey)
        )
        userDefaults.set(storefrontCode, forKey: AppSettings.cachedStorefrontCodeKey)
        guard previous != storefrontCode else {
            return false
        }
        Task { @MainActor in
            NotificationCenter.default.post(name: .regionPolicyDidChange, object: nil)
        }
        return true
    }

    private func normalizedStorefrontCode(_ code: String?) -> String? {
        guard let normalized = code?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased(),
            normalized.isEmpty == false else {
            return nil
        }
        return normalized
    }
}
