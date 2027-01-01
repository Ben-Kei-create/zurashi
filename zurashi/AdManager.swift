#if ZURASHI_ADS && os(iOS)
import SwiftUI
import UIKit
import Combine
import StoreKit
import GoogleMobileAds
import UserMessagingPlatform

@MainActor final class AdManager: NSObject, ObservableObject, FullScreenContentDelegate {
    static let shared = AdManager()
    private static let cooldownKey = "rematchAdShownAt"
    private let productID = "com.benkei.zurashi.removeads"
    #if DEBUG
    private let unit = "ca-app-pub-3940256099942544/4411468910"
    #else
    private let unit = Bundle.main.object(forInfoDictionaryKey:"ZurashiInterstitialID") as? String ?? ""
    #endif
    private var policy = AdPolicy(lastShown:UserDefaults.standard.double(forKey:cooldownKey))
    private var cached: InterstitialAd?
    private var loadedAt: TimeInterval?
    private var presentingAd: InterstitialAd?
    private var onClose: (() -> Void)?
    private var fetching = false
    private var generation = 0
    private var sdkStarted = false
    private var listener: Task<Void,Never>?
    private var consentUpdated = false
    private var consentRefreshing = false
    private var accessRevision = 0
    private var now: TimeInterval { Date().timeIntervalSince1970 }
    @Published private(set) var product: Product?
    @Published private(set) var removed: Bool?
    @Published private(set) var working = false
    @Published private(set) var message = ""
    @Published private(set) var privacyRequired = false
    @Published private(set) var presenting = false
    var enabled: Bool { !unit.isEmpty }
    private var permitted: Bool {
        enabled && removed == false && consentUpdated && !working &&
        ConsentInformation.shared.canRequestAds &&
        (ConsentInformation.shared.consentStatus == .obtained || ConsentInformation.shared.consentStatus == .notRequired)
    }

    func start() {
        guard enabled, listener == nil else { return }
        listener = Task {
            for await update in StoreKit.Transaction.updates {
                guard case .verified(let transaction) = update,
                      transaction.productID == productID else { continue }
                await refreshAccess()
                await transaction.finish()
            }
        }
        Task {
            await refreshAccess()
            if removed != true { updateConsent() }
            await loadProduct()
        }
    }
    func loadProduct() async {
        guard enabled else { return }
        product = try? await Product.products(for:[productID]).first
    }
    private func refreshAccess() async {
        accessRevision += 1
        let revision = accessRevision
        removed = nil
        var owned = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard revision == accessRevision else { return }
            switch result {
            case .verified(let transaction) where transaction.productID == productID:
                owned = transaction.revocationDate == nil && !transaction.isUpgraded
            case .unverified(let transaction, _) where transaction.productID == productID:
                message = "購入を確認できません。購入の復元をお試しください。"
                invalidate()
                return
            default: continue
            }
        }
        guard revision == accessRevision else { return }
        removed = owned
        if owned {
            message = ""
            invalidate()
        }
    }
    func purchase() async {
        guard !working, let product, product.type == .nonConsumable, removed == false else { return }
        working = true
        message = ""
        defer { working = false }
        do {
            switch try await product.purchase() {
            case .success(.verified(let transaction)) where transaction.productID == productID && transaction.revocationDate == nil:
                accessRevision += 1
                removed = true
                invalidate()
                await transaction.finish()
            case .success: message = "購入を確認できません。購入の復元をお試しください。"
            case .pending: message = "購入の承認を待っています。"
            case .userCancelled: break
            @unknown default: break
            }
        } catch { message = "購入を完了できませんでした。" }
    }
    func restore() async {
        guard !working else { return }
        working = true
        message = ""
        defer { working = false }
        do {
            try await AppStore.sync()
            await refreshAccess()
            if removed == true { message = "広告解除を復元しました。" }
            if removed == false { message = "復元できる購入はありませんでした。" }
        } catch { message = "購入を復元できませんでした。" }
    }
    private func updateConsent() {
        guard !consentRefreshing else { return }
        consentRefreshing = true
        consentUpdated = false
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self] error in
            Task { @MainActor in
                guard let self else { return }
                self.consentRefreshing = false
                self.consentUpdated = error == nil
                self.privacyRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
                if self.consentUpdated { self.preload() }
            }
        }
    }
    func privacy() async {
        guard !working, !presenting else { return }
        working = true
        message = ""
        invalidate()
        defer { working = false }
        if !consentUpdated {
            updateConsent()
            message = "通信状況をご確認のうえ、もう一度お試しください。"
            return
        }
        do {
            if privacyRequired && ConsentInformation.shared.canRequestAds {
                try await ConsentForm.presentPrivacyOptionsForm(from:nil)
            } else {
                try await ConsentForm.loadAndPresentIfRequired(from:nil)
            }
            privacyRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
            if !privacyRequired { message = "現在、追加の同意手続きはありません。" }
        } catch { message = "プライバシー設定を開けませんでした。" }
    }
    private func invalidate() {
        generation += 1
        cached = nil
        loadedAt = nil
    }
    func result(seed:UInt64, cpuGames:Int, local:Bool, saved:Bool) {
        policy.savedResult(seed:seed,cpuGames:cpuGames,local:local,saved:saved)
        preload()
    }
    // Apply privacy controls before starting the SDK or making ANY ad request.
    // There is no ATT authorization request or IDFA use in our app.
    private func startAdSDKIfNeeded() {
        guard !sdkStarted else { return }
        let configuration = MobileAds.shared.requestConfiguration
        configuration.publisherPrivacyPersonalizationState = .disabled
        configuration.setPublisherFirstPartyIDEnabled(false)
        configuration.coarseLocationCollectionEnabled = false
        configuration.maxAdContentRating = GADMaxAdContentRating.general
        sdkStarted = true
        MobileAds.shared.start()
    }
    private func nonPersonalizedRequest() -> Request {
        let request = Request()
        let extras = Extras()
        // NPA is independent of regional consent; it never enables personalization.
        extras.additionalParameters = ["npa": "1"]
        request.register(extras)
        return request
    }
    private func preload() {
        guard permitted, policy.eligible(now:now), !fetching else { return }
        if let loadedAt, now - loadedAt < 3500, cached != nil { return }
        invalidate()
        fetching = true
        let token = generation
        startAdSDKIfNeeded()
        Task {
            defer { fetching = false }
            guard let ad = try? await InterstitialAd.load(with:unit,request:nonPersonalizedRequest()),
                  token == generation, permitted, policy.eligible(now:now) else { return }
            ad.fullScreenContentDelegate = self
            cached = ad
            loadedAt = now
        }
    }
    // Sole presentation site. A late download can never interrupt a game.
    func rematch(seed:UInt64, play:@escaping () -> Void) {
        guard !presenting else { return }
        let active = UIApplication.shared.applicationState == .active
        // Required regional consent is distinct from ATT. If needed, ask only
        // at an eligible, user-initiated CPU rematch, never during a match.
        let needsRegionalConsent = active && enabled && removed == false && consentUpdated &&
            !working && policy.candidate == seed && policy.eligible(now:now) &&
            ConsentInformation.shared.consentStatus == .required
        switch policy.rematch(seed:seed,now:now,active:active,permitted:permitted,
                              loadedAt:cached == nil ? nil : loadedAt) {
        case .ignore: return
        case .play:
            invalidate()
            guard needsRegionalConsent else { play(); return }
            presenting = true
            working = true
            Task {
                defer {
                    working = false
                    presenting = false
                    play()
                }
                do {
                    try await ConsentForm.loadAndPresentIfRequired(from:nil)
                } catch {
                    // An unavailable consent form must not block the game.
                    consentUpdated = false
                }
                privacyRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
            }
        case .show:
            presenting = true
            onClose = play
            presentingAd = cached
            invalidate()
            presentingAd?.present(from:nil)
        }
    }
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        guard let presentingAd, ad as AnyObject === presentingAd else { return }
        policy.shown(now:now)
        UserDefaults.standard.set(policy.lastShown,forKey:Self.cooldownKey)
    }
    private func finish(_ ad:FullScreenPresentingAd) {
        guard let current = presentingAd, ad as AnyObject === current, policy.ended() else { return }
        let play = onClose
        onClose = nil
        presentingAd = nil
        presenting = false
        play?()
    }
    func adDidDismissFullScreenContent(_ ad:FullScreenPresentingAd) { finish(ad) }
    func ad(_ ad:FullScreenPresentingAd,didFailToPresentFullScreenContentWithError error:Error) { finish(ad) }
}

struct AdPreferences: View {
    @ObservedObject var ads: AdManager
    var body: some View {
        if ads.enabled {
            Section(GameText.text("広告とプライバシー")) {
                #if DEBUG
                Text(GameText.text("テスト版・広告と購入はテスト用です")).foregroundStyle(neon)
                #endif
                if ads.removed == true {
                    Label(GameText.text("広告解除済み"),systemImage:"checkmark.seal.fill")
                } else if ads.removed == nil {
                    Text(GameText.text("購入状況の確認が完了するまで、広告表示と新規購入を停止します。")).font(.footnote)
                } else if let product = ads.product, product.type == .nonConsumable {
                    Button(GameText.text("広告を解除・買い切り " + product.displayPrice)) { Task { await ads.purchase() } }
                } else {
                    Button(GameText.text("広告解除の価格を再取得")) { Task { await ads.loadProduct() } }
                }
                Button(GameText.text("購入を復元")) { Task { await ads.restore() } }
                Text(GameText.text("CPU戦の再戦時に限り、3局ごとに最大1回、10分以上あけて広告が表示されます。"))
                    .font(.footnote)
                Button(GameText.text(ads.privacyRequired ? "プライバシー設定" : "広告の同意設定を確認")) {
                    Task { await ads.privacy() }
                }
                Link(GameText.text("サポート"),destination:URL(string:"https://www.givetex.org/apps/zurashi/support/")!)
                Link(GameText.text("プライバシーポリシー"),destination:URL(string:"https://www.givetex.org/apps/zurashi/privacy/")!)
                Link("Googleによるデータの使用",destination:URL(string:"https://policies.google.com/technologies/partner-sites?hl=ja")!)
                if !ads.message.isEmpty { Text(GameText.text(ads.message)).font(.footnote) }
            }.disabled(ads.working)
        }
    }
}
#endif
