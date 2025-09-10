//
//  Message.swift
//  MIN
//
//  Created by Alexander on 10.09.2025.
//

import Foundation

struct Message: Identifiable, Codable {
    let id = UUID()
    let text: String
    let timestamp: Date
    let isFromUser: Bool
    
    init(text: String, isFromUser: Bool) {
        self.text = text
        self.isFromUser = isFromUser
        self.timestamp = Date()
    }
}
