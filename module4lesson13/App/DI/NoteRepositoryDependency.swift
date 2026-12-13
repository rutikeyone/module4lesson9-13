//
//  NotesRepositoryDependency.swift
//  module4lesson13
//
//  Created by Andrew on 06.12.2026.
//

import Foundation
import Dependencies
import SwiftData

enum NotesRepositoryKey: TestDependencyKey {
    private static func makeSwiftDataNotesRepositoryStoredInMemory() -> any NotesRepository {
        do {
            let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
            let container = try ModelContainer(for: NoteEntity.self, configurations: configuration)
            
            return SwiftDataNotesRepository(modelContainer: container)
        } catch {
            fatalError("Не удалось открыть in-memory хранилище: \(error)")
        }
    }
    
    static var previewValue: any NotesRepository {
        return MockNotesRepository(shouldFail: false)
    }
    
    static var testValue: any NotesRepository {
        return makeSwiftDataNotesRepositoryStoredInMemory()
    }
}

extension NotesRepositoryKey: DependencyKey {
    static var liveValue: any NotesRepository {
        do {
            let configuration = ModelConfiguration()
            let container = try ModelContainer(for: NoteEntity.self, configurations: configuration)
            
            return SwiftDataNotesRepository(modelContainer: container)
        } catch {
            fatalError("Не удалось создать хранилище для заметок: \(error)")
        }
    }
}

extension DependencyValues {
    var notesRepository: any NotesRepository {
        get { self[NotesRepositoryKey.self] }
        set { self[NotesRepositoryKey.self] = newValue }
    }
}
