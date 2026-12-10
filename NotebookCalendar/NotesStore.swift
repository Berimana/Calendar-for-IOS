//
//  NotesStore.swift
//  NotebookCalendar
//
//  Keeps one note per day and saves them on the phone (UserDefaults).
//  `Codable` turns the dictionary into JSON and back.
//
//  Next step when you are comfortable: replace this with SwiftData
//  to store several events per day with times, colors, etc.
//

import Foundation
import Observation

@Observable
final class NotesStore {

    private static let storageKey = "notebook.notes"

    /// Key = "yyyy-MM-dd", value = the note text.
    /// `didSet` runs every time the dictionary changes: we save immediately.
    private(set) var notes: [String: String] = [:] {
        didSet { save() }
    }

    init() {
        load()
    }

    // MARK: - Reading

    func note(for date: Date) -> String {
        notes[CalendarMath.key(for: date)] ?? ""
    }

    func hasNote(on date: Date) -> Bool {
        !note(for: date).isEmpty
    }

    /// All notes of one month, sorted by day, for the list under the grid.
    func notes(inMonthOf month: Date) -> [DayNote] {
        CalendarMath.gridDays(for: month)
            .compactMap { $0 }                       // remove the empty cells
            .filter { hasNote(on: $0) }
            .map { DayNote(date: $0, text: note(for: $0)) }
    }

    // MARK: - Writing

    func setNote(_ text: String, for date: Date) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = CalendarMath.key(for: date)
        if trimmed.isEmpty {
            notes.removeValue(forKey: key)
        } else {
            notes[key] = trimmed
        }
    }

    // MARK: - Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        UserDefaults.standard.set(data, forKey: Self.storageKey)
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: Self.storageKey),
            let saved = try? JSONDecoder().decode([String: String].self, from: data)
        else { return }
        notes = saved
    }
}

/// One note shown in the list. `Identifiable` lets ForEach tell rows apart.
struct DayNote: Identifiable {
    let date: Date
    let text: String
    var id: Date { date }
}
