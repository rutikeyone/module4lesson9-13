//
//  NotesRepository.swift
//  module4lesson13
//
//  Created by Andrew on 04.12.2026.
//

import Foundation

protocol NotesRepository: Sendable {
    func fetchAll() async throws -> [Note]
    func fetchNote(_ id: UUID) async throws -> Note?
    func save(_ note: Note) async throws
    func delete(_ ids: [UUID]) async throws
    func watchNotes() -> AsyncThrowingStream<[Note], Error>
    func watchNote(_ id: UUID) -> AsyncThrowingStream<Note?, Error>
}
