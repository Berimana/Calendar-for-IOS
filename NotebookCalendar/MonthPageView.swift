//
//  MonthPageView.swift
//  NotebookCalendar
//
//  ONE sheet of the notebook: spiral rings at the top, the month grid,
//  and the month's notes written on ruled lines.
//  The flipping itself is done by PageCurlView.
//

import SwiftUI

// Colors of the notebook, in one place so they are easy to change.
enum Paper {
    static let sheet = Color(red: 0.99, green: 0.97, blue: 0.91)   // warm paper
    static let rule = Color(red: 0.62, green: 0.76, blue: 0.90).opacity(0.55) // blue lines
    static let margin = Color.red.opacity(0.35)                     // red margin line
    static let ink = Color(red: 0.15, green: 0.18, blue: 0.30)      // dark blue ink
    static let accent = Color(red: 0.85, green: 0.25, blue: 0.20)   // red pen
}

struct MonthPageView: View {
    let month: Date
    let store: NotesStore
    let onSelectDay: (Date) -> Void

    private let lineSpacing: CGFloat = 32
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        ZStack(alignment: .top) {
            RuledPaper(lineSpacing: lineSpacing)

            VStack(spacing: 0) {
                SpiralBinding()
                    .padding(.top, 6)

                header
                    .padding(.top, 18)

                weekdayRow
                    .padding(.top, 14)

                daysGrid

                notesList
                    .padding(.top, 12)

                Spacer(minLength: 0)
            }
            .padding(.leading, 44)     // keep text right of the red margin
            .padding(.trailing, 16)
        }
    }

    // MARK: - Pieces

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(month.formatted(.dateTime.month(.wide)).capitalized)
                .font(.custom("Noteworthy-Bold", size: 40, relativeTo: .largeTitle))
            Spacer()
            Text(month.formatted(.dateTime.year()))
                .font(.custom("Noteworthy-Light", size: 24, relativeTo: .title2))
        }
        .foregroundStyle(Paper.ink)
    }

    private var weekdayRow: some View {
        HStack(spacing: 0) {
            // enumerated(): we need an index as id because symbols can repeat
            // ("T" for Tuesday and Thursday).
            ForEach(Array(CalendarMath.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.custom("Noteworthy-Bold", size: 15, relativeTo: .caption))
                    .foregroundStyle(Paper.ink.opacity(0.6))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var daysGrid: some View {
        LazyVGrid(columns: columns, spacing: 0) {
            ForEach(Array(CalendarMath.gridDays(for: month).enumerated()), id: \.offset) { _, day in
                if let day {
                    DayCell(
                        date: day,
                        hasNote: store.hasNote(on: day),
                        height: lineSpacing * 1.5
                    )
                    .onTapGesture { onSelectDay(day) }
                } else {
                    Color.clear.frame(height: lineSpacing * 1.5)
                }
            }
        }
    }

    private var notesList: some View {
        let monthNotes = store.notes(inMonthOf: month)

        return VStack(alignment: .leading, spacing: 0) {
            Text("Notes")
                .font(.custom("Noteworthy-Bold", size: 20, relativeTo: .headline))
                .foregroundStyle(Paper.accent)
                .frame(height: lineSpacing, alignment: .bottom)

            if monthNotes.isEmpty {
                Text("Tap a day to write something…")
                    .font(.custom("Noteworthy-Light", size: 17, relativeTo: .body))
                    .foregroundStyle(Paper.ink.opacity(0.45))
                    .frame(height: lineSpacing, alignment: .bottom)
            }

            ForEach(monthNotes) { item in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(item.date.formatted(.dateTime.day()))
                        .font(.custom("Noteworthy-Bold", size: 17, relativeTo: .body))
                        .foregroundStyle(Paper.accent)
                        .frame(width: 26, alignment: .trailing)
                    Text(item.text)
                        .font(.custom("Noteworthy-Light", size: 17, relativeTo: .body))
                        .foregroundStyle(Paper.ink)
                        .lineLimit(1)
                }
                .frame(height: lineSpacing, alignment: .bottom)
                .contentShape(Rectangle())
                .onTapGesture { onSelectDay(item.date) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Day cell

struct DayCell: View {
    let date: Date
    let hasNote: Bool
    let height: CGFloat

    private var isToday: Bool { Calendar.current.isDateInToday(date) }
    private var isWeekend: Bool { Calendar.current.isDateInWeekend(date) }

    var body: some View {
        VStack(spacing: 2) {
            Text(date.formatted(.dateTime.day()))
                .font(.custom(isToday ? "Noteworthy-Bold" : "Noteworthy-Light",
                              size: 20, relativeTo: .body))
                .foregroundStyle(isWeekend ? Paper.accent : Paper.ink)
                .frame(width: 36, height: 30)
                .overlay {
                    // A hand-drawn-looking circle around today.
                    if isToday {
                        Ellipse()
                            .stroke(Paper.accent, lineWidth: 2)
                            .rotationEffect(.degrees(-8))
                    }
                }

            // A small dot when the day has a note.
            Circle()
                .fill(hasNote ? Paper.accent : .clear)
                .frame(width: 5, height: 5)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .contentShape(Rectangle())            // the whole cell is tappable
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Decorations

/// Blue horizontal lines + red margin, drawn with Canvas (fast, one view).
struct RuledPaper: View {
    let lineSpacing: CGFloat

    var body: some View {
        Canvas { context, size in
            // Horizontal lines, starting below the spiral area.
            var y: CGFloat = 70
            while y < size.height {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(line, with: .color(Paper.rule), lineWidth: 1)
                y += lineSpacing
            }
            // Vertical red margin.
            var margin = Path()
            margin.move(to: CGPoint(x: 34, y: 0))
            margin.addLine(to: CGPoint(x: 34, y: size.height))
            context.stroke(margin, with: .color(Paper.margin), lineWidth: 1.5)
        }
        .background(Paper.sheet)
    }
}

/// The metal spiral at the top of the sheet: a hole + a ring per position.
struct SpiralBinding: View {
    var body: some View {
        GeometryReader { geometry in
            let count = Int(geometry.size.width / 26)
            HStack(spacing: 0) {
                ForEach(0..<max(count, 1), id: \.self) { _ in
                    ZStack {
                        Circle()                          // the punched hole
                            .fill(Color.black.opacity(0.75))
                            .frame(width: 9, height: 9)
                            .offset(y: 8)
                        Capsule()                         // the metal ring
                            .stroke(
                                LinearGradient(colors: [.gray, .white, .gray],
                                               startPoint: .leading, endPoint: .trailing),
                                lineWidth: 3
                            )
                            .frame(width: 7, height: 26)
                            .offset(y: -2)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 30)
        .padding(.leading, -28)   // the rings go over the whole width
    }
}

#Preview {
    MonthPageView(month: .now, store: NotesStore(), onSelectDay: { _ in })
}
