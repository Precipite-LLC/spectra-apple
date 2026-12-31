import SpectraCore
import SwiftUI

/// What core warns of in a reviewed transaction, one line each, wherever an
/// artifact is reviewed: a send's stages and a staking action's review. An
/// address that only looks like one the user knows is held against it.
struct ReviewWarnings: View {
    let artifact: SendArtifact

    var body: some View {
        ForEach(Array(artifact.review.warnings.enumerated()), id: \.offset) { _, warning in
            if case .risk(.lookalike(let address, let known)) = warning {
                LookalikeWarning(destination: address, known: known, chain: artifact.chainId)
            } else {
                Label(warning.localizedText(chain: artifact.chainId, symbol: artifact.symbol), systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.spectraWarning)
            }
        }
    }
}
