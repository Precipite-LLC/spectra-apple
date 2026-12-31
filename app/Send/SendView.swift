import Foundation
import SpectraCore
import SwiftUI

private enum SendFlowStep: Int, CaseIterable {
    case from
    case recipient
    case amount
    case confirm

    var progressTitle: String {
        switch self {
        case .from: "Asset"
        case .recipient: "Recipient"
        case .amount: "Amount"
        case .confirm: "Review"
        }
    }
}

struct SendView: View {
    @Bindable var store: AppState
    @State private var currentStep: SendFlowStep = .from
    @State private var flowDirection: Int = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sendWalletPassword = ""
    /// The registering wallet's password, for a resumed Bitcoin stake whose
    /// registration it signs.
    @State private var sendRegistrationPassword = ""
    /// Whether the stored sends are unfolded, once the user has said.
    @State private var showsStoredSends: Bool?
    /// The artifact on screen was resumed from the list, not built from the
    /// form, which it does not fill: Back returns to that list.
    @State private var isShowingResumedSend = false
    /// The file dialog for the transaction another device signed is open.
    @State private var isChoosingSignedFile = false
    /// Whether someone is telling the user to send is being asked.
    @State private var isAskingAboutPressure = false
    #if os(iOS)
        @Environment(\.isSceneCaptured) private var isScreenCaptured
    #else
        /// A Mac does not tell an app that its screen is captured.
        private let isScreenCaptured = false
    #endif

    private var isSendBusy: Bool { store.sendFlow.session.isBusy || store.sendFlow.isPreparingPreview }

    private var selectedNetworkSendCoin: AssetHolding? {
        store.availableSendCoins(for: store.sendFlow.walletId).first(where: { $0.id == store.sendFlow.holdingKey })
    }

    var body: some View {
        let selectedCoin = selectedNetworkSendCoin
        ZStack {
            SpectraBackdrop().ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: SpectraLayout.sectionSpacing) {
                        if store.sendFlow.session.artifact == nil { stepProgress }
                        if store.sendFlow.isPreparingReplacement {
                            SpectraLoadingRow(title: AppLocalization.string("Preparing to speed up or cancel the transaction…"))
                        }

                        stepContent
                            .id(currentStep)
                            .transition(stepTransition)
                    }
                    .spectraScreenPadding()
                    .scrollsToKeyboardAnchor(proxy)
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        // The build's, signature's and broadcast's errors ride with the
        // button that raised them, where they are seen whatever the scroll.
        .pageBottomBar {
            VStack(spacing: SpectraLayout.Space.s) {
                SendStatusCards(store: store).padding(.horizontal, SpectraLayout.screenHorizontal)
                flowBottomBar(selectedCoin: selectedCoin)
            }
        }
        .navigationTitle(AppLocalization.string(navigationTitle))
        .inlineNavigationTitle()
        .clearNavigationBar()
        .hidesTabBar()
        // Back is a step back, never the whole flow: the system button and
        // its edge swipe would pop the composer and wipe what was typed.
        .navigationBarBackButtonHidden(true)
        // No keyboard toolbar: its floating Done sat on top of the primary
        // button, which already rides above the keyboard and dismisses it.
        .toolbar {
            if canStepBack {
                ToolbarItem(placement: .barLeading) {
                    Button {
                        spectraHaptic(.light)
                        goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .accessibilityLabel(AppLocalization.string("Back"))
                }
            }
            ToolbarItem(placement: .barTrailing) {
                Button {
                    store.cancelSend()
                } label: {
                    Image(systemName: "xmark")
                }
                .accessibilityLabel(AppLocalization.string("Close"))
            }
        }
        .task(id: currentStep) {
            if currentStep == .from { await store.sendFlow.loadStoredSends() }
        }
        // Out of sight is not closed: on a Mac another tab hides the composer
        // and brings it back as it was, a broadcast send on its outcome page
        // rather than its form ready to build again. Closing it resets it.
        .onDisappear { forgetPasswords() }
        // The passwords belong to the send awaiting its signature: they go
        // once that send is signed, let go or replaced.
        .onChange(of: artifactAwaitingSignature) { _, _ in forgetPasswords() }
        .navigationDestination(isPresented: $isAskingAboutPressure) {
            SendPressurePage(largeFirstPayment: store.sendFlow.recipientCheck?.largeFirstPayment) {
                isAskingAboutPressure = false
            } proceed: {
                isAskingAboutPressure = false
                build()
            }
        }
        .choosesExchangedFile(isPresented: $isChoosingSignedFile) { result in
            switch result {
            case .success(let file): Task { await store.sendFlow.takeSigned(file) }
            case .failure(let failure): store.sendFlow.session.error = failure.localizedDescription
            }
        }
        .alert(AppLocalization.string("Sign this transaction?"), isPresented: Bindable(store.sendFlow).isShowingHighRiskConfirmation) {
            Button(AppLocalization.string("Cancel"), role: .cancel) {
                store.sendFlow.isShowingHighRiskConfirmation = false
            }
            Button(AppLocalization.string("Sign Transaction"), role: .destructive) {
                let password = store.stagedSendRequiresPassword ? sendWalletPassword : nil
                let registrationPassword = needsRegistrationPassword ? sendRegistrationPassword : nil
                let session = store.sendFlow.session.id
                Task {
                    guard store.sendFlow.session.isCurrent(session) else { return }
                    await store.confirmSigning(password: password, registrationPassword: registrationPassword)
                }
            }
        } message: {
            if let artifact = store.sendFlow.session.artifact {
                Text(verbatim: sendSigningConfirmationMessage(artifact: artifact, amounts: store.amounts))
            }
        }
    }

    // MARK: - Flow shell

    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case .from:
            if !store.sendEnabledWallets.isEmpty { SendFromPage(store: store) }
            if !store.sendFlow.storedSends.isEmpty {
                DisclosureGroup(AppLocalization.string("Resume a transaction"), isExpanded: storedSendsAreShown) {
                    storedSendsCard
                }
                .font(.subheadline.weight(.semibold))
                .disclosureGroupStyle(.spectra)
            }
        case .recipient:
            SendRecipientPage(store: store)
        case .amount:
            SendAmountPage(store: store)
        case .confirm:
            if let progress = store.sendFlow.session.progress {
                SendStagesView(store: store, progress: progress)
                if progress.next == .sign, store.stagedSendRequiresPassword || progress.needsRegistrationPassword {
                    passwordCard(progress)
                }
                if progress.next == .signOffline { SendOfflineSigningCard(flow: store.sendFlow) }
                // What is deleted is what was on screen when it was confirmed.
                DiscardSendButton(progress: progress, isBusy: isSendBusy) { [session = store.sendFlow.session.id] in
                    guard store.sendFlow.session.isCurrent(session) else { return }
                    await store.discardPreparedSend()
                }
            } else {
                SendConfirmationStep(store: store)
            }
        }
    }

    /// Folded under the form they are an alternative to, and open where there
    /// is no wallet to fill it from.
    private var storedSendsAreShown: Binding<Bool> {
        Binding(
            get: { showsStoredSends ?? store.sendEnabledWallets.isEmpty },
            set: { showsStoredSends = $0 })
    }

    /// Every stored send, resumed by its row, then the ones core cannot read.
    private var storedSendsCard: some View {
        let stored = store.sendFlow.storedSends
        return VStack(spacing: 0) {
            ForEach(Array(stored.sends.enumerated()), id: \.element.artifact.id) { index, progress in
                if index > 0 { Divider() }
                Button {
                    Task {
                        if await store.sendFlow.resume(id: progress.artifact.id) {
                            isShowingResumedSend = true
                            go(to: .confirm)
                        }
                    }
                } label: {
                    SavedSendRow(progress: progress, walletName: store.wallet(for: progress.artifact.walletId)?.name)
                }
                .buttonStyle(.plain)
            }
            ForEach(Array(stored.unreadable.enumerated()), id: \.element.id) { index, send in
                if index > 0 || !stored.sends.isEmpty { Divider() }
                UnreadableSendRow(send: send, isBusy: isSendBusy) { await store.discardUnreadableSend(id: send.id) }
            }
        }
        .padding(.horizontal, SpectraLayout.cardPadding)
        .spectraCardFill()
    }

    /// The passwords signing takes, typed on the page before Sign: the
    /// confirmation that follows only asks whether to sign.
    private func passwordCard(_ progress: SendProgress) -> some View {
        SpectraCardRows {
            if store.stagedSendRequiresPassword {
                passwordField(AppLocalization.string("Wallet Password"), text: $sendWalletPassword)
            }
            if progress.needsRegistrationPassword, let walletId = progress.artifact.staking?.registrationWalletId {
                passwordField(
                    AppLocalization.format(
                        "staking.registration_password_format", store.wallet(for: walletId)?.name ?? walletId),
                    text: $sendRegistrationPassword)
            }
        }
        .keyboardAnchor()
    }

    private func passwordField(_ title: String, text: Binding<String>) -> some View {
        SecureField(title, text: text)
            .textInputAutocapitalization(.never).autocorrectionDisabled().privacySensitive()
            .spectraRowPadding()
    }

    private func forgetPasswords() {
        sendWalletPassword = ""
        sendRegistrationPassword = ""
    }

    /// The staged send waiting for its signature, if one is.
    private var artifactAwaitingSignature: String? {
        store.sendFlow.session.progress.flatMap { $0.next == .sign ? $0.artifact.id : nil }
    }

    private var needsRegistrationPassword: Bool {
        store.sendFlow.session.progress?.needsRegistrationPassword == true
    }

    private var hasRequiredPasswords: Bool {
        func isTyped(_ password: String) -> Bool {
            !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return (!store.stagedSendRequiresPassword || isTyped(sendWalletPassword))
            && (!needsRegistrationPassword || isTyped(sendRegistrationPassword))
    }

    private var stepTransition: AnyTransition {
        let insertionEdge: Edge = flowDirection >= 0 ? .trailing : .leading
        let removalEdge: Edge = flowDirection >= 0 ? .leading : .trailing
        return .asymmetric(
            insertion: .move(edge: insertionEdge).combined(with: .opacity),
            removal: .move(edge: removalEdge).combined(with: .opacity)
        )
    }

    private var stepProgress: some View {
        HStack(alignment: .top, spacing: SpectraLayout.Space.s) {
            ForEach(SendFlowStep.allCases, id: \.rawValue) { step in
                VStack(spacing: SpectraLayout.Space.xs) {
                    Image(systemName: step.rawValue < currentStep.rawValue ? "checkmark.circle.fill" : step == currentStep ? "circle.inset.filled" : "circle")
                    Text(AppLocalization.string(step.progressTitle))
                        .font(.footnote.weight(step == currentStep ? .semibold : .regular))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(step == currentStep ? Color.accentColor : Color.secondary)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, SpectraLayout.Space.s)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppLocalization.format("Step %lld of %lld", currentStep.rawValue + 1, SendFlowStep.allCases.count))
        .accessibilityValue(AppLocalization.string(currentStep.progressTitle))
    }

    @ViewBuilder
    private func flowBottomBar(selectedCoin: AssetHolding?) -> some View {
        SpectraBottomActionBar {
            if let progress = store.sendFlow.session.progress, progress.next == .done, progress.canRebroadcast {
                Button {
                    startBroadcast()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.headline)
                        .frame(width: 46, height: 46)
                }
                .floatingButtonStyle(prominent: false)
                .accessibilityLabel(AppLocalization.string("Retry Same Transaction"))
                .disabled(isSendBusy || store.sendFlow.session.selectedEndpoints.isEmpty)
            }

            Button {
                handlePrimaryAction()
            } label: {
                HStack(spacing: SpectraLayout.Space.s) {
                    if primaryShowsProgress {
                        SpectraLoadingGlyph(size: 20, tint: .white)
                    }
                    Text(AppLocalization.string(primaryActionTitle))
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 46)
            }
            .floatingButtonStyle()
            .disabled(!canUsePrimaryAction(selectedCoin: selectedCoin))
        }
    }

    /// Core's next step for the staged send; none until one is built.
    private var nextStep: SendNextStep? { store.sendFlow.session.progress?.next }

    private var primaryActionTitle: String {
        switch currentStep {
        case .from, .recipient: return "Next"
        case .amount: return "Review"
        case .confirm:
            // Three stages, each its own action (spectra-core's docs/ARCHITECTURE.md): what was built
            // is inspectable before signing, and a signed send waits for the
            // user to choose which nodes receive it.
            return nextStep?.title ?? "Build Transaction"
        }
    }

    private var primaryShowsProgress: Bool {
        currentStep == .confirm && isSendBusy
    }

    private func handlePrimaryAction() {
        switch currentStep {
        case .from:
            go(to: .recipient)
        case .recipient:
            go(to: .amount)
        case .amount:
            go(to: .confirm)
        case .confirm:
            spectraHaptic(nextStep == .done ? .light : .heavy)
            switch nextStep {
            case nil:
                if store.sendFlow.asksAboutPressure(isScreenCaptured: isScreenCaptured) {
                    isAskingAboutPressure = true
                } else {
                    build()
                }
            case .sign: store.sendFlow.isShowingHighRiskConfirmation = true
            case .signOffline: isChoosingSignedFile = true
            case .broadcast, .rebroadcast: startBroadcast()
            case .done: store.cancelSend()
            }
        }
    }

    private func build() {
        isShowingResumedSend = false
        let session = store.sendFlow.session.id
        Task {
            guard store.sendFlow.session.isCurrent(session) else { return }
            await store.sendFlow.build()
        }
    }

    private func startBroadcast() {
        let session = store.sendFlow.session.id
        Task {
            guard store.sendFlow.session.isCurrent(session) else { return }
            await store.broadcastPreparedSend()
        }
    }

    private func canUsePrimaryAction(selectedCoin: AssetHolding?) -> Bool {
        switch currentStep {
        case .from:
            return store.selectedWalletForSend() != nil && selectedCoin != nil
        case .recipient:
            return store.sendFlow.currentRecipient != nil
        case .amount:
            return store.sendAmountIsValid && store.sendAmountRefusal == nil && store.sendFlow.previewError == nil
        case .confirm:
            if let progress = store.sendFlow.session.progress {
                guard !isSendBusy else { return false }
                switch progress.next {
                case .broadcast: return !store.sendFlow.session.selectedEndpoints.isEmpty
                case .rebroadcast:
                    return !store.sendFlow.session.selectedEndpoints.isEmpty && progress.canRebroadcast
                case .sign: return hasRequiredPasswords
                case .signOffline, .done: return true
                }
            }
            return !isSendBusy
                && store.selectedWalletForSend() != nil
                && selectedCoin != nil
                && store.sendFlow.currentRecipient != nil
                && !store.sendFlow.lookalikeAwaitsComparison
                && store.sendAmountIsValid
                && store.sendAmountRefusal == nil
                && store.sendFlow.quoteIsCurrent
                && store.sendFlow.customEvmFeeValidationError == nil
                && store.sendFlow.evmNonceValidationError == nil
        }
    }

    /// The flow's name while it is composed — the step bar and the page's
    /// own heading say which step this is — and the stage once it is built,
    /// in title case as every navigation title is.
    private var navigationTitle: String {
        guard currentStep == .confirm else { return "Send" }
        guard let progress = store.sendFlow.session.progress else { return "Review Transfer" }
        switch progress.next {
        case .sign, .signOffline: return "Check and Sign"
        case .broadcast: return "Submit Transaction"
        case .rebroadcast: return "Submission Results"
        case .done:
            switch progress.transaction?.status {
            case .confirmed: return "Transfer Complete"
            case .failed: return "Transaction Failed"
            case .pending, nil: return "Waiting for Confirmation"
            }
        }
    }

    /// A step to go back to: none on the first page, and none once the
    /// transaction has gone to a node.
    private var canStepBack: Bool {
        currentStep != .from && store.sendFlow.session.artifact?.attempts.isEmpty != false
    }

    private func goBack() {
        // Back from a built transaction is the review it was built from: the
        // build is let go (it stays resumable), the form is not. A resumed
        // one goes back to the list it came from.
        if currentStep == .confirm, store.sendFlow.session.artifact != nil {
            if isShowingResumedSend {
                isShowingResumedSend = false
                store.sendFlow.invalidateSession()
                go(to: .from)
                return
            }
            withAnimation(reduceMotion ? nil : .snappy(duration: 0.28)) {
                store.sendFlow.invalidateSession()
            }
            return
        }
        guard let previous = SendFlowStep(rawValue: currentStep.rawValue - 1) else { return }
        go(to: previous)
    }

    private func go(to step: SendFlowStep) {
        flowDirection = step.rawValue >= currentStep.rawValue ? 1 : -1
        endTextEditing()
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.28)) {
            currentStep = step
        }
    }
}

/// A stored send, as the From page offers it back: what it does, what it
/// moves, on which network, to whom, and which stage it is waiting in.
private struct SavedSendRow: View {
    let progress: SendProgress
    let walletName: String?

    private var artifact: SendArtifact { progress.artifact }

    private var stageText: String {
        switch artifact.stage {
        case .prepared: return AppLocalization.string("Ready to sign")
        default: return AppLocalization.string(artifact.attempts.isEmpty ? "Ready to broadcast" : "Submitted")
        }
    }

    var body: some View {
        let chain = artifact.chainId
        let badge = AssetHolding.nativeChainBadge(for: chain) ?? (nil, Color.secondary)
        HStack(spacing: SpectraLayout.Space.m) {
            CoinBadge(artworkName: badge.artworkName, fallbackText: artifact.symbol, color: badge.color, size: SpectraLayout.Badge.inline, kind: .chain)
            VStack(alignment: .leading, spacing: SpectraLayout.Space.xxs) {
                Text(progress.kind.title(symbol: artifact.symbol))
                    .font(.subheadline.weight(.semibold))
                Text(verbatim: AmountPresentation.exactAmount(artifact.amount, symbol: artifact.symbol))
                    .font(.subheadline)
                    .spectraNumericTextLayout()
                Text(verbatim: artifact.chainId.displayName)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let walletName {
                    Label(walletName, systemImage: SystemSymbol.wallet)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Text(AttributedString("→ ") + readableAddress(artifact.recipient, chain: chain))
                    .font(.footnote.monospaced())
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: SpectraLayout.Space.s)
            VStack(alignment: .trailing, spacing: SpectraLayout.Space.xxs) {
                Text(stageText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tint)
                Text(Date(timeIntervalSince1970: artifact.createdAt), format: .relative(presentation: .named))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(.vertical, SpectraLayout.Space.m)
        .contentShape(Rectangle())
    }
}

/// A stored send this build cannot read: its network where core knows it,
/// what it still holds, and discarding it once nothing of it can be on the
/// network.
private struct UnreadableSendRow: View {
    let send: UnreadableSend
    let isBusy: Bool
    let discard: () async -> Void
    @State private var isConfirming = false

    var body: some View {
        VStack(alignment: .leading, spacing: SpectraLayout.Space.xs) {
            if let chain = send.chainId {
                Text(verbatim: chain.displayName).font(.subheadline.weight(.semibold))
            }
            Label(
                AppLocalization.string("This transaction cannot be read on this device, so it cannot be signed or sent."),
                systemImage: "exclamationmark.triangle"
            )
            .font(.footnote)
            .foregroundStyle(.spectraWarning)
            if send.holdsReservations {
                Text(AppLocalization.string("It holds funds or a nonce until it is discarded."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            if send.canDiscard {
                // Whether it was signed cannot be read, so the question says
                // what discarding a signed one does.
                Button(AppLocalization.string("Discard"), role: .destructive) { isConfirming = true }
                    .buttonStyle(.borderless)
                    .font(.subheadline.weight(.semibold))
                    .disabled(isBusy)
                    .discardTransactionDialog(
                        isPresented: $isConfirming,
                        message: AppLocalization.string(
                            "This deletes the transaction and frees the coins or nonce it reserves. A copy of the signed transaction kept elsewhere stays valid and can still be sent."),
                        discard: discard)
            } else {
                Text(AppLocalization.string("It may be on the network, so it cannot be discarded yet."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, SpectraLayout.Space.m)
    }
}
