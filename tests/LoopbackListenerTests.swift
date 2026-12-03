import Darwin
import Testing

/// Core's embedded Tor serves its SOCKS5 proxy on 127.0.0.1, on a port the
/// system picks, from inside the app. The app's sandbox must let it listen
/// there: a Mac app's bind fails with EPERM without
/// `com.apple.security.network.server`.
struct LoopbackListenerTests {
    @Test func theAppListensOnLoopback() throws {
        let listener = socket(AF_INET, SOCK_STREAM, 0)
        try #require(listener >= 0, "socket: \(Self.lastError())")
        defer { close(listener) }
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = 0
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        let bindError = bound == 0 ? "" : Self.lastError()
        try #require(bound == 0, "bind 127.0.0.1:0: \(bindError)")
        let listening = listen(listener, 1)
        let listenError = listening == 0 ? "" : Self.lastError()
        #expect(listening == 0, "listen: \(listenError)")
    }

    private static func lastError() -> String {
        String(cString: strerror(errno))
    }
}
