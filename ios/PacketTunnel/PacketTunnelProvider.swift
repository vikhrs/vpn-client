import NetworkExtension

final class PacketTunnelProvider: NEPacketTunnelProvider {
    override func startTunnel(options: [String : NSObject]?,
                              completionHandler: @escaping (Error?) -> Void) {
        completionHandler(NSError(
            domain: "SplendVPN", code: 501,
            userInfo: [NSLocalizedDescriptionKey:
                "PacketTunnel requires a signed libXray framework and App Group setup."]
        ))
    }

    override func stopTunnel(with reason: NEProviderStopReason,
                             completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
