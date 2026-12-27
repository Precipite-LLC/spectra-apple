import Foundation

/// A throwaway Monero wallet and the files monero-wallet-cli's view-only copy
/// of it wrote on a private regtest chain: spectra-core's
/// `core/tests/fixtures/monero-offline.json`, made by its
/// `generate-monero-offline-vectors.py`.
enum MoneroOfflineFiles {
    static let address = "454K8BYdRofWvMnqL9JWbSAf9AComvsei2WPdpRKzXZkMmeFS7vU6vJRrW1mFsU4rz3FvMHJDLGZda3fWpMSAcN1TcZ9LZL"
    static let viewKey = "5ee74ae9ffdf96b3337784583703708e28a5e6dd7e50cfb28ad993ed6f55fc02"
    static let spendKey = "1b3ed800987f6786431ecff3a2d4165751fc53eea9a9f35c7f0b687a22ddf108"

    /// `export_outputs`: the outputs whose key images the copy asks for.
    static let outputs = bytes(
        """
        TW9uZXJvIG91dHB1dCBleHBvcnQEBsvNIpS1+OBzvZ/22QjRXUSYZ4AOxfSvhH6sEjjbB6I7hlUQBk3oKpmL9YfRo67A4O3r28rx
        Y6uMb5x7n0+Cny1d2tn4StqChTYIRZdDKgJ8F7KokXKccSI/g7qjZD3qgBmiujFwxEe3W+aZGb/C4eOS2tJxVf7kPye2FZ6k6YYi
        BbEMKnJpVZpXHhOP3G/n5r1fT/PD9IjdW2coIBUBJxISj/5lSbv03YljZPfnB7FCljeCl2zMzeI/fMRggWnbNdIRtl0jD3WTtpnT
        3kzcAi8mwXSN7KRy8n3PW680kyh8MXlamSkm8K+nqs8d1BrvcbHFwDDMs9BNfWP+Wcr3GkcEceL/JNrvk4bTLt2oVX3r9nG9BkKl
        Bcir/VCYzPrlZbyPBxRbLXlEN4FUcNjkZbVJ6UKG5YJvnau1C/osnngcl7DQT7kMLbhP9U5wNYylMo353CvqZuVPGIQ3K4YsAIXb
        aySrqETdJ5L6XirGijlX518WR+HP0YaAEsKewRQZRxXuBap/aU87vpQDnzuNet1ZaLIgLIJBdBvpTVKXOyRaMX+IH9JuILZ7LLoo
        rOjOZcqOP3pF4TW5bQnTaGfF7LVgWMXD6akJV5SEjCNgXbpbwJP0SUuc+YxMuHvEyTX0m/CXLnbfJgQ=
        """)

    /// `unsigned_monero_tx`: 0.7 XMR to a subaddress and 0.05 XMR to an
    /// address, for a fee of 0.0026328 XMR.
    static let unsigned = bytes(
        """
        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
        MPz4pRSt1NiEyqtrEwYB35fn/tT0jukA
        """)

    private static func bytes(_ base64: String) -> Data {
        Data(base64Encoded: base64, options: .ignoreUnknownCharacters)!
    }
}
