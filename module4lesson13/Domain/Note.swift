//
//  Note.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import Foundation

struct Note: Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let createdAt: Date
    let updatedAt: Date?
}

extension Note {
    static let samples: [Note] = [
        Note(id: UUID(), title: "Первая заметка", createdAt: Date(timeIntervalSince1970: 300), updatedAt: nil),
        Note(id: UUID(), title: "Вторая заметка", createdAt: Date(timeIntervalSince1970: 200), updatedAt: nil),
        Note(id: UUID(), title: "Третья заметка", createdAt: Date(timeIntervalSince1970: 100), updatedAt: nil)
    ]
}
