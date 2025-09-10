//
//  WebSocketManager.swift
//  MIN
//
//  Created by Alexander on 10.09.2025.
//

import Foundation
import Network

final class WebSocketManager: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isConnected = false
    @Published var connectionStatus = "Отключено"
    
    private let client = TCPClient()
    
    func connect() {
        client.delegate = self
        client.connect(host: "87.236.23.43", port: 9000)
    }
    
    func disconnect() {
        client.disconnect()
    }
    
    func sendMessage(_ text: String) {
        client.send(text)
    }
}

extension WebSocketManager: TCPClientDelegate {
    func tcpClientDidConnect(_ client: TCPClient) {
        DispatchQueue.main.async {
            self.connectionStatus = "Подключено"
            self.isConnected = true
        }
    }
    
    func tcpClientDidDisconnect(_ client: TCPClient) {
        client.delegate = nil
        DispatchQueue.main.async {
            self.isConnected = false
            self.connectionStatus = "Отключено"
        }
    }
    
    func tcpClient(_ client: TCPClient, didReceiveError error: any Error) {
        disconnect()
    }
    
    func tcpClient(_ client: TCPClient, didReceiveText text: String) {
        DispatchQueue.main.async {
            let receivedMessage = Message(text: text, isFromUser: false)
            self.messages.append(receivedMessage)
        }
    }
    
    func tcpClient(_ client: TCPClient, didSendText text: String) {
        DispatchQueue.main.async {
            let message = Message(text: text, isFromUser: true)
            self.messages.append(message)
        }
    }
}
