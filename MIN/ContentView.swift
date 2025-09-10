//
//  ContentView.swift
//  MIN
//
//  Created by Alexander on 10.09.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var webSocketManager = WebSocketManager()
    @State private var messageText = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Статус подключения
                HStack {
                    Circle()
                        .fill(webSocketManager.isConnected ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    
                    Text(webSocketManager.connectionStatus)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Button(webSocketManager.isConnected ? "Отключиться" : "Подключиться") {
                        if webSocketManager.isConnected {
                            webSocketManager.disconnect()
                        } else {
                            webSocketManager.connect()
                        }
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
                
                // Список сообщений
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(webSocketManager.messages) { message in
                                MessageRowView(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .onChange(of: webSocketManager.messages.count) { _ in
                        if let lastMessage = webSocketManager.messages.last {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Форма ввода сообщения
                MessageInputView(messageText: $messageText) {
                    sendMessage()
                }
            }
            .navigationTitle("Чат")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            webSocketManager.connect()
        }
        .onDisappear {
            webSocketManager.disconnect()
        }
    }
    
    private func sendMessage() {
        let trimmedMessage = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMessage.isEmpty else { return }
        
        webSocketManager.sendMessage(trimmedMessage)
        messageText = ""
    }
}

#Preview {
    ContentView()
}
