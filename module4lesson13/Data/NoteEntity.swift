//
//  NoteIModel.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import SwiftData
import Foundation

@Model
final class NoteEntity {
    @Attribute(.unique) var id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date?
    
    init(id: UUID, title: String, createdAt: Date, updatedAt: Date?) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
}

extension NoteEntity {
    func apply(_ note: Note) {
        title = note.title
        createdAt = note.createdAt
        updatedAt = note.updatedAt
    }
}
