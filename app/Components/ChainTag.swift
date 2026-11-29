import Foundation
import SpectraCore

extension ChainTag {
    /// Every tag, in the order the picker offers them.
    static let pickerOrder: [ChainTag] = listChainTags()

    var title: String {
        switch self {
        case .layer1: AppLocalization.string("Layer 1")
        case .layer2: AppLocalization.string("Layer 2")
        case .zkRollup: AppLocalization.string("ZK Rollup")
        case .evm: AppLocalization.string("EVM")
        case .utxo: AppLocalization.string("UTXO")
        case .eutxo: AppLocalization.string("eUTXO")
        case .move: AppLocalization.string("Move")
        case .substrate: AppLocalization.string("Substrate")
        case .cosmos: AppLocalization.string("Cosmos")
        case .pow: AppLocalization.string("PoW")
        case .privacy: AppLocalization.string("Privacy")
        case .payments: AppLocalization.string("Payments")
        case .staking: AppLocalization.string("Staking")
        case .testnet: AppLocalization.string("Testnet")
        }
    }
}

