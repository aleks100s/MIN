//
//  TCPClient.swift
//  MIN
//
//  Created by Alexander on 10.09.2025.
//

import Foundation
import Network

final class TCPClient {
    var delegate: TCPClientDelegate?
    private var connection: NWConnection?

    func connect(host: String, port: UInt16) {
        let nwEndpoint = NWEndpoint.Host(host)
        let nwPort = NWEndpoint.Port(rawValue: port)!

        connection = NWConnection(host: nwEndpoint, port: nwPort, using: .tcp)

        connection?.stateUpdateHandler = { state in
            switch state {
            case .ready:
                print("✅ Connected")
                self.delegate?.tcpClientDidConnect(self)
                self.receive()
            case .failed(let error):
                print("❌ Failed: \(error)")
                self.delegate?.tcpClient(self, didReceiveError: error)
            case .cancelled:
                print("❌ Cancelled")
                self.delegate?.tcpClientDidDisconnect(self)
            default:
                break
            }
        }

        connection?.start(queue: .global())
    }

    func send(_ text: String) {
        let data = (text + "\n").data(using: .utf8) ?? Data()
        connection?.send(content: data, completion: .contentProcessed { error in
            if let error = error {
                print("Send error: \(error)")
                self.delegate?.tcpClient(self, didReceiveError: error)
            } else {
                print("➡️ Sent: \(text)")
                self.delegate?.tcpClient(self, didSendText: text)
            }
        })
    }

    private func receive() {
        connection?.receive(minimumIncompleteLength: 1, maximumLength: 4096) { data, _, isComplete, error in
            if let data = data, let text = String(data: data, encoding: .utf8) {
                print("⬅️ Received: \(text)")
                self.delegate?.tcpClient(self, didReceiveText: text)
            }
            if isComplete == false {
                self.receive() // слушаем дальше
            }
        }
    }

    func disconnect() {
        connection?.cancel()
    }
}

protocol TCPClientDelegate {
    func tcpClientDidConnect(_ client: TCPClient)
    func tcpClientDidDisconnect(_ client: TCPClient)
    func tcpClient(_ client: TCPClient, didReceiveError error: Error)
    func tcpClient(_ client: TCPClient, didReceiveText text: String)
    func tcpClient(_ client: TCPClient, didSendText text: String)
}
