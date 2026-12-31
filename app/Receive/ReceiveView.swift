import Foundation
import SpectraCore
import SwiftUI

/// Receive opens on the address of the wallet `beginReceive` chose: the one
/// the opening page named — a wallet's own page names it — or the only one
/// that can receive. Otherwise it starts on the wallet list, and choosing a
/// wallet pushes its address, so the navigation bar's back button and swipe
/// return to the list.
struct ReceiveView: View {
    @Bindable var store: AppState
    @State private var isShowingAddress = false

    var body: some View {
        if store.receiveFlow.opensOnAddress {
            ReceiveAddressView(store: store)
        } else {
            walletList
                .navigationDestination(isPresented: $isShowingAddress) {
                    ReceiveAddressView(store: store)
                }
        }
    }

    /// The question, then every wallet that can receive as Home lists it —
    /// its network, what it holds and whether Spectra only watches it — so
    /// the one to receive into is told apart without opening each.
    private var walletList: some View {
        ReceiveScreen {
            FlowPageHeading(
                title: AppLocalization.string("Choose a wallet to receive into"),
                subtitle: AppLocalization.string("Each wallet has its own address on its network."))
            if store.receiveEnabledWallets.isEmpty {
                SpectraEmptyStateCard(
                    title: AppLocalization.string("No receive wallets"),
                    message: AppLocalization.string("Import a wallet to generate receive addresses."),
                    systemImage: SystemSymbol.wallet
                )
            } else {
                SpectraRowGroup(data: store.receiveEnabledWallets) { wallet in
                    // A link, not a choice: every row opens its wallet, so
                    // none is marked.
                    Button { select(wallet) } label: {
                        WalletCardView(presentation: .init(wallet: wallet, store: store))
                            .equatable().spectraRowPadding()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func select(_ wallet: WalletState) {
        spectraHaptic(.light)
        if store.receiveFlow.walletId != wallet.id {
            store.receiveFlow.walletId = wallet.id
            store.syncReceiveAssetSelection()
        }
        isShowingAddress = true
    }
}

private struct ReceiveAddressView: View {
    @Bindable var store: AppState
    @State private var isShowingShareSheet: Bool = false
    /// What an account on a reserve network must first receive to exist,
    /// read from the network while the wallet holds nothing.
    @State private var reserve: AccountReserve?
    /// An amount, and a memo where the network takes one, to ask the sender
    /// for. Empty asks for nothing and the code is the address alone.
    @State private var requestedAmount = ""
    @State private var requestMemoKind: PaymentMemoKind?
    @State private var requestMemo = ""
    @State private var isRequestingAmount = false
    /// Core's last answer to what was asked, used only while the same is.
    @State private var answer: PaymentRequestAnswer?
    /// Show the address in the form a sender of tokens asks for, where the
    /// network has one.
    @State private var isReceivingTokens = false

    private var selectedWallet: WalletState? {
        store.receiveEnabledWallets.first(where: { $0.id == store.receiveFlow.walletId })
    }

    private var selectedCoin: AssetHolding? {
        store.selectedReceiveCoin(for: store.receiveFlow.walletId)
    }

    /// The address as it is shown, copied, shared and encoded: core's display
    /// form, an EVM address in its checksummed case.
    private var address: String? {
        let resolved = store.receiveFlow.resolvedAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !resolved.isEmpty, !store.receiveFlow.isResolving, let chain = selectedCoin?.chainId ?? selectedWallet?.chainId
        else { return nil }
        return displayAddress(chain: chain, address: resolved)
    }

    /// The address in the form a sender of tokens asks for: core's, or `nil`
    /// where the network's tokens arrive at the address itself.
    private var tokenAddress: String? {
        guard let address, let chain = selectedCoin?.chainId ?? selectedWallet?.chainId else { return nil }
        return tokenReceiveAddress(chain: chain, address: address)
    }

    /// What the sender is asked for. `nil` while nothing is: the code is then
    /// the address.
    private var asked: PaymentRequestInput? {
        guard isRequestingAmount, address != nil, let wallet = selectedWallet, let chain = selectedCoin?.chainId
        else { return nil }
        let amount = AmountPresentation.canonicalDecimalInput(requestedAmount)
        let memoText = requestMemo.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !amount.isEmpty || !memoText.isEmpty else { return nil }
        let kinds = paymentMemoKinds(chain: chain)
        let memo = memoText.isEmpty || kinds.isEmpty
            ? nil : PaymentMemo(kind: requestMemoKind.flatMap { kinds.contains($0) ? $0 : nil } ?? kinds[0], value: memoText)
        return PaymentRequestInput(
            walletId: wallet.id, chain: chain, amount: amount.isEmpty ? nil : amount, memo: memo)
    }

    /// Core's payment code for what is asked, or why it cannot be one. `nil`
    /// while nothing is asked and until core answers.
    private var paymentRequest: Result<PaymentRequest, Error>? {
        guard let answer, answer.input == asked else { return nil }
        return answer.result
    }

    /// Ask core for the payment code once typing pauses: core reads the
    /// wallet's receive address for it.
    private func readPaymentRequest(_ input: PaymentRequestInput?) async {
        guard let input else {
            answer = nil
            return
        }
        try? await Task.sleep(for: .milliseconds(350))
        guard !Task.isCancelled else { return }
        let result: Result<PaymentRequest, Error>
        do {
            result = .success(
                try await store.bridge.ready().walletPaymentRequest(
                    walletId: input.walletId, chain: input.chain, amount: input.amount, memo: input.memo))
        } catch {
            result = .failure(error)
        }
        guard !Task.isCancelled else { return }
        answer = PaymentRequestAnswer(input: input, result: result)
    }

    var body: some View {
        let asked = self.asked
        let paymentRequest = self.paymentRequest
        let request = try? paymentRequest?.get()
        let tokenAddress = self.tokenAddress
        // The request names its own address, so the text and the code cannot
        // differ.
        let address = request?.address ?? (isReceivingTokens ? tokenAddress : nil) ?? self.address
        // What the code holds: the request when one is asked, else the
        // address, and nothing while core is still asked for the request.
        let encoded = asked != nil && paymentRequest == nil ? nil : (request?.uri ?? address)
        // Rendered once per pass, for the code on screen and for sharing.
        let qrImage = encoded.flatMap { QRCodeRenderer.makeImage(from: $0) }
        ReceiveScreen {
            if selectedWallet?.signing.isWatchOnly == true { watchOnlyNotice }
            if store.receiveFlow.needsOtherKeys { otherKeysNotice }
            receiveAddressHero(address: address, qrImage: qrImage, isRequest: request != nil)
            if tokenAddress != nil { receiveTokensCard.disabled(isCovered) }
            // A request is for the network's coin, so not beside the token
            // address.
            if !isReceivingTokens, let chain = selectedCoin?.chainId, selectedCoin?.isNativeCoin == true,
                paymentRequestsSupported(chain: chain)
            {
                requestAmountCard(chain: chain).disabled(isCovered)
            }
            receiveActionCard(address: isCovered ? nil : address, canShare: encoded != nil && !isCovered)
        }
        // The text first, so a message or a note carries the address — or the
        // whole request — itself; the image goes with it where it can.
        .shareSheet(
            isPresented: $isShowingShareSheet,
            items: encoded.map { [$0] + (qrImage.map { [$0] } ?? []) } ?? [])
        .onChange(of: store.receiveFlow.holdingKey) {
            requestedAmount = ""
            requestMemo = ""
            isRequestingAmount = false
            isReceivingTokens = false
        }
        .onChange(of: isReceivingTokens) { if isReceivingTokens { isRequestingAmount = false } }
        .task(id: "\(store.receiveFlow.walletId)|\(store.receiveFlow.holdingKey)") {
            await store.refreshReceiveAddress()
        }
        .task(id: asked) { await readPaymentRequest(asked) }
        .task(id: store.receiveFlow.walletId) {
            await store.receiveFlow.readControl { [bridge = store.bridge] in
                try await bridge.ready().walletNeedsOtherKeys(walletId: $0)
            }
        }
        .task(id: store.receiveFlow.walletId) {
            reserve = nil
            guard let wallet = selectedWallet else { return }
            reserve = (try? await store.bridge.ready().walletAccountReserve(walletId: wallet.id)) ?? nil
        }
    }

    private var isCovered: Bool { store.receiveFlow.isAddressCovered }

    /// The wallet's key cannot move this account's funds alone: a phrase
    /// handed out as bait, or the user's own multisig. Only they know which.
    private var otherKeysNotice: some View {
        DangerCard(
            title: AppLocalization.string("receive.control.title"),
            detail: AppLocalization.format("receive.control.detail", selectedWallet?.chainId.displayName ?? "")
        ) {
            DangerSign(systemImage: "exclamationmark.triangle.fill", text: AppLocalization.string("receive.control.given"))
            DangerSign(systemImage: "person.2.fill", text: AppLocalization.string("receive.control.multisig"))
        }
    }

    /// Spectra holds no key for a watched address. Funds sent to it are only
    /// the user's if another wallet holds that key.
    private var watchOnlyNotice: some View {
        Label(
            AppLocalization.string("receive.watchOnly.warning"),
            systemImage: "eye.trianglebadge.exclamationmark"
        )
        .font(.subheadline)
        .foregroundStyle(.spectraWarning)
        .padding(SpectraLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraNoticeFill(.spectraWarning)
    }

    /// Showing the token address: the same account, in the form a sender of
    /// tokens looks for before it sends any.
    private var receiveTokensCard: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            Toggle(isOn: $isReceivingTokens.animation()) {
                Text(AppLocalization.string("Receive CashTokens"))
            }
            if isReceivingTokens {
                Text(AppLocalization.string("receive.cashTokens.hint"))
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(SpectraLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }

    /// Asking for an amount: the network's coin only — a request's amount is
    /// in it — and a memo where the network's payments carry one.
    private func requestAmountCard(chain: Chain) -> some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.m) {
            Toggle(isOn: $isRequestingAmount.animation()) {
                Text(AppLocalization.string("Request an Amount"))
            }
            if isRequestingAmount {
                HStack(spacing: SpectraLayout.Space.s) {
                    Text(AppLocalization.string("Amount"))
                    TextField(AppLocalization.string("Amount"), text: $requestedAmount, prompt: Text(verbatim: "0"))
                        .keyboardType(.decimalPad).monospacedDigit().multilineTextAlignment(.trailing)
                    Text(verbatim: chain.coinSymbol).foregroundStyle(.secondary)
                }
                .frame(minHeight: 44)
                if case let kinds = paymentMemoKinds(chain: chain), !kinds.isEmpty {
                    SendPaymentMemoField(kinds: kinds, kind: $requestMemoKind, text: $requestMemo)
                }
                if case .failure(let error) = paymentRequest {
                    Label(userErrorMessage(error), systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote).foregroundStyle(.red)
                } else {
                    Text(AppLocalization.string("receive.request.hint"))
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .padding(SpectraLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .spectraCardFill()
    }

    private func receiveAddressHero(address: String?, qrImage: PlatformImage?, isRequest: Bool) -> some View {
        let wallet = selectedWallet
        let coin = selectedCoin
        return VStack(spacing: SpectraLayout.Space.m) {
            if let qrImage {
                Image(platformImage: qrImage).interpolation(.none).resizable().scaledToFit()
                    .frame(width: 184, height: 184)
                    .padding(SpectraLayout.Space.l)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: SpectraLayout.Radius.inner, style: .continuous))
                    .accessibilityLabel(AppLocalization.string(isRequest ? "QR code of the payment request" : "QR code of the address"))
                    .blur(radius: isCovered ? 10 : 0)
                    .accessibilityHidden(isCovered)
                    .overlay { if isCovered { showAddressButton } }
            } else if let error = store.receiveFlow.error {
                receiveError(error)
            } else {
                receiveQRCodePlaceholder(size: 216)
                    .accessibilityLabel(AppLocalization.string("Loading receive address…"))
            }

            // The address takes any asset on the chain, so the line names the
            // chain and draws its mark, not the gas token's.
            HStack(spacing: SpectraLayout.Space.m) {
                if let coin {
                    let badge = AssetHolding.nativeChainBadge(for: coin.chainId) ?? (nil, coin.color)
                    CoinBadge(
                        artworkName: badge.artworkName,
                        fallbackText: coin.chainName,
                        color: badge.color,
                        size: SpectraLayout.Badge.row, kind: .chain
                    )
                }
                VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                    Text(wallet?.name ?? AppLocalization.string("Wallet"))
                        .font(.headline)
                    Text(coin?.chainName ?? AppLocalization.string("Select a chain"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if let reserve {
                Label(
                    AppLocalization.format(
                        "This account exists once it receives at least %@ %@; a smaller first payment fails.",
                        AmountPresentation.localizedDecimal(reserve.amount), reserve.symbol),
                    systemImage: "exclamationmark.circle"
                )
                .font(.footnote).foregroundStyle(.spectraWarning).multilineTextAlignment(.center)
            }
            if let address {
                // Grouped, so a sender compares it a group at a time.
                Text(groupedAddress(address))
                    .font(.body.monospaced())
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text(verbatim: address))
                    .blur(radius: isCovered ? 10 : 0)
                    .accessibilityHidden(isCovered)
            }
            if let coin {
                Label(
                    AppLocalization.format("receive.network_only_format", coin.chainName),
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.subheadline.weight(.medium)).foregroundStyle(.spectraWarning).multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(SpectraLayout.Space.l)
        .spectraCardFill()
    }

    private var showAddressButton: some View {
        Button {
            spectraHaptic(.light)
            store.receiveFlow.isKnownMultisig = true
        } label: {
            Text(AppLocalization.string("receive.control.show")).font(.headline).multilineTextAlignment(.center)
                .padding(SpectraLayout.Space.s)
        }
        .spectraCardButton()
    }

    /// The address could not be read: why, and the way to ask again. As
    /// tall as the code it stands in for, and taller when its words need it.
    private func receiveError(_ error: String) -> some View {
        VStack(spacing: SpectraLayout.Space.m) {
            Image(systemName: "exclamationmark.triangle.fill").font(.largeTitle).foregroundStyle(.red)
            Text(error).font(.subheadline).foregroundStyle(.red).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Task { await store.refreshReceiveAddress() }
            } label: {
                Label(AppLocalization.string("Retry"), systemImage: "arrow.clockwise").font(.subheadline.weight(.semibold))
            }
            .spectraCardButton()
        }
        .frame(maxWidth: .infinity, minHeight: 216)
    }

    private func receiveActionCard(address: String?, canShare: Bool) -> some View {
        HStack(spacing: SpectraLayout.Space.s) {
            SpectraQuickAction(title: AppLocalization.string("Share"), systemImage: "square.and.arrow.up") {
                isShowingShareSheet = true
            }
            .disabled(!canShare)

            CopyButton(value: address ?? "", title: AppLocalization.string("Copy Address"), style: .prominent)
                .disabled(address == nil)
        }
    }
}

/// What a payment code asks for: `amount` of `chain`'s coin into the wallet,
/// with `memo`.
private struct PaymentRequestInput: Equatable {
    let walletId: String
    let chain: Chain
    let amount: String?
    let memo: PaymentMemo?
}

/// Core's answer to one input.
private struct PaymentRequestAnswer {
    let input: PaymentRequestInput
    let result: Result<PaymentRequest, Error>
}

/// The backdrop and scrolling column both receive pages share. The pages are
/// pushed, so the navigation bar's back button is their one way out.
private struct ReceiveScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            SpectraBackdrop().ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) { content }
                    .spectraScreenPadding()
            }
        }
        .navigationTitle(AppLocalization.string("Receive"))
        .inlineNavigationTitle()
        .clearNavigationBar()
        .hidesTabBar()
    }
}

/// `SpectraLoadingGlyph` and `SpectraShimmer` carry `@State`, so their
/// memberwise initializers are main-actor isolated; a nonisolated free
/// function cannot call them.
@MainActor private func receiveQRCodePlaceholder(size: CGFloat) -> some View {
    ZStack {
        RoundedRectangle(cornerRadius: SpectraLayout.Radius.card, style: .continuous)
            .fill(Color.white.opacity(0.82))
        VStack(spacing: SpectraLayout.Space.m) {
            SpectraLoadingGlyph(size: 42, tint: .accentColor)
            VStack(spacing: SpectraLayout.Space.s) {
                SpectraShimmer(height: 14)
                    .frame(width: size * 0.58)
                SpectraShimmer(height: 14)
                    .frame(width: size * 0.42)
            }
        }
    }
    .frame(width: size, height: size)
}
