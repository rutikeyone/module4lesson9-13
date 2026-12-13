//
//  NoteMapper.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import Foundation

enum NoteMapper {
    static func toData(_ note: Note) -> NoteEntity {
        NoteEntity(
            id: note.id,
            title: note.title,
            createdAt: note.createdAt,
            updatedAt: note.updatedAt
        )
    }
    
    static func toDomain(_ note: NoteEntity) -> Note {
        Note(
            id: note.id,
            title: note.title,
            createdAt: note.createdAt,
            updatedAt: note.updatedAt
        )
    }
}
