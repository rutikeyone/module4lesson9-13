//
//  SwiftDataRepositoryTests.swift
//  module4lesson13Tests
//
//  Created by Andrew on 05.12.2026.
//

import Foundation
import Testing
import SwiftData
@testable import module4lesson13

@Suite("SwiftDataNotesRepository")
struct SwiftDataRepositoryTests {
    private func makeRepository() async throws -> SwiftDataNotesRepository {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let modelContainer = try ModelContainer(for: NoteEntity.self, configurations: configuration)
        
        return await SwiftDataNotesRepository(modelContainer: modelContainer)
    }
    
    private func makeNote(title: String, id: UUID? = nil) -> Note {
        Note(id: id ?? UUID(), title: title, createdAt: .now, updatedAt: nil)
    }
    
    @Test func insertedNoteAppearsInFetch() async throws {
        let repository = try await makeRepository()
        let note = makeNote(title: "Hello World")
        
        try await repository.save(note)
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.count == 1)
        #expect(notes.first?.title == "Hello World")
    }
    
    @Test func deletedNoteDisappears() async throws {
        let repository = try await makeRepository()
        let note = makeNote(title: "ByeBye World")
        
        try await repository.save(note)
        try await repository.delete([note.id])
        
        #expect(try await repository.fetchAll().isEmpty)
    }
    
    @Test func updatedNoteNotDoubles() async throws {
        let repository = try await makeRepository()
        
        let id = UUID()
        let newNote = makeNote(title: "Note before update", id: id)
        
        try await repository.save(newNote)
        
        let updatedNote = makeNote(title: "Note after update", id: id)
        try await repository.save(updatedNote)
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.count == 1)
        #expect(notes.first?.id == id)
        #expect(notes.first?.title == "Note after update")
    }
    
    @Test func mirrorLockApply() {
        let initialNoteId = UUID()
        let initialNoteTitle = "A"
        let initialNoteCreatedAt = Date(timeIntervalSince1970: 100)
        let initialNoteUpdatedAt = Date(timeIntervalSince1970: 200)
        
        
        let initialNote = Note(id: initialNoteId, title: initialNoteTitle, createdAt: initialNoteCreatedAt, updatedAt: initialNoteUpdatedAt)
    
        let updatedNoteId = UUID()
        let updatedNoteTitle = "B"
        let updatedNoteCreatedAt = Date(timeIntervalSince1970: 150)
        let updatedNoteUpdatedAt = Date(timeIntervalSince1970: 300)
        
        let updatedNote = Note(id: updatedNoteId, title: updatedNoteTitle, createdAt: updatedNoteCreatedAt, updatedAt: updatedNoteUpdatedAt)
        let noteEntity = NoteMapper.toData(updatedNote)
        
        noteEntity.apply(initialNote)
        
        #expect(noteEntity.id == updatedNoteId)
        #expect(noteEntity.title == initialNoteTitle)
        #expect(noteEntity.createdAt == initialNoteCreatedAt)
        #expect(noteEntity.updatedAt == initialNoteUpdatedAt)
    }
    
    @Test func fetchAllReturnsNewestFirst() async throws {
        let repository = try await makeRepository()
        
        let oldestID = UUID()
        let middleID = UUID()
        let newestID = UUID()
        
        let oldestNote = Note(id: oldestID, title: "Note 1", createdAt: Date(timeIntervalSince1970: 100), updatedAt: nil)
        let middleNote = Note(id: middleID, title: "Note 2", createdAt: Date(timeIntervalSince1970: 200), updatedAt: nil)
        let newestNote = Note(id: newestID, title: "Note 3", createdAt: Date(timeIntervalSince1970: 300), updatedAt: nil)
        
        let notesToSave = [oldestNote, middleNote, newestNote]
        
        for note in notesToSave {
            try await repository.save(note)
        }
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.map(\.id) == [newestID, middleID, oldestID])
    }
    
    @Test func deletingSeveralNotesKeepsTheRest() async throws {
        let repository = try await makeRepository()
        
        let first = makeNote(title: "Первый")
        let second = makeNote(title: "Второй")
        let kept = makeNote(title: "Остается")

        for note in [first, second, kept] {
            try await repository.save(note)
        }
        
        try await repository.delete([first.id, second.id])
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.map(\.id) == [kept.id])
    }
    
    @Test func deletingWithUnknownIdRemovesExistingNotes() async throws {
        let repository = try await makeRepository()
        
        let existing = makeNote(title: "Есть в базе")
        let kept = makeNote(title: "Остается")
        
        try await repository.save(existing)
        try await repository.save(kept)
        
        try await repository.delete([existing.id, UUID()])
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.map(\.id) == [kept.id])
    }
    
    @Test func deletingEmptyListChangesNothing() async throws {
        let repository = try await makeRepository()
        
        let note = makeNote(title: "Не трогать")
        try await repository.save(note)
        
        try await repository.delete([])
        
        let notes = try await repository.fetchAll()
        
        #expect(notes.map(\.id) == [note.id])
    }
}
