//
//  ContentView.swift
//  NotebookCalendar
//
//  The main screen: a small toolbar + the flipping notebook.
//  Tapping a day opens a sheet to write a note for that day.
//

import SwiftUI

struct ContentView: View {

    @State private var store = NotesStore()
    @State private var currentMonth = CalendarMath.startOfMonth(for: .now)
    /// When not nil, the note editor sheet is shown for this day.
    @State private var editingDay: EditingDay?

    var body: some View {
        VStack(spacing: 12) {
            toolbar

            PageCurlView(
                currentMonth: $currentMonth,
                store: store,
                onSelectDay: { day in editingDay = EditingDay(date: day) }
            )
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .shadow(color: .black.opacity(0.35), radius: 10, y: 6)
            .padding(.horizontal, 14)

            Text("Swipe up / down to turn the page")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(.bottom, 8)
        .background(desk.ignoresSafeArea())
        .sheet(item: $editingDay) { day in
            NoteEditorView(date: day.date, store: store)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: - Toolbar

    private var toolbar: some View {
        HStack {
            Button { changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left.circle.fill")
            }
            .accessibilityLabel("Previous month")

            Spacer()

            Button("Today") {
                currentMonth = CalendarMath.startOfMonth(for: .now)
            }
            .font(.headline)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(.white.opacity(0.2), in: Capsule())

            Spacer()

            Button { changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right.circle.fill")
            }
            .accessibilityLabel("Next month")
        }
        .font(.title)
        .foregroundStyle(.white)
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    /// A wooden-desk-like background made with a simple gradient.
    private var desk: some View {
        LinearGradient(
            colors: [Color(red: 0.45, green: 0.30, blue: 0.20),
                     Color(red: 0.30, green: 0.19, blue: 0.12)],
            startPoint: .top, endPoint: .bottom
        )
    }

    private func changeMonth(by value: Int) {
        currentMonth = CalendarMath.month(currentMonth, adding: value)
    }
}

/// `.sheet(item:)` needs an Identifiable value.
struct EditingDay: Identifiable {
    let date: Date
    var id: Date { date }
}

// MARK: - Note editor

struct NoteEditorView: View {
    let date: Date
    let store: NotesStore

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.custom("Noteworthy-Light", size: 20, relativeTo: .body))
                .scrollContentBackground(.hidden)      // let our paper color show
                .padding()
                .background(Paper.sheet)
                .focused($isFocused)
                .navigationTitle(date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            store.setNote(text, for: date)
                            dismiss()
                        }
                    }
                    if store.hasNote(on: date) {
                        ToolbarItem(placement: .bottomBar) {
                            Button("Delete note", role: .destructive) {
                                store.setNote("", for: date)
                                dismiss()
                            }
                            .tint(.red)
                        }
                    }
                }
        }
        .onAppear {
            text = store.note(for: date)
            isFocused = true
        }
    }
}

#Preview {
    ContentView()
}
