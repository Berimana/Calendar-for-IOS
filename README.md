# 2 · Notebook Calendar

A month calendar that looks like a spiral notebook and **turns its pages with a real
paper-curl animation**. Swipe up / down (or use the arrows) to change month, tap
"Today" to come back, tap a day to write a note. Notes are saved on the phone, and days
with a note get a red dot. The month's notes are listed on the ruled lines under the grid.

## Files, in the order to read and rebuild them

| Order | File | What you learn |
|---|---|---|
| 0 | `NotebookCalendar.xcodeproj` | The Xcode project: **double-click it to open and run the app**. It stores the targets and settings (iOS 17, portrait, bundle ID). Xcode edits it for you (blue project icon → **General** / **Build Settings**); don't edit it by hand. |
| 1 | `CalendarMath.swift` | `Calendar`, `DateComponents`, building a month grid, the first day of the week depending on the country |
| 2 | `NotesStore.swift` | `@Observable` model, `Codable`, saving with `UserDefaults`, `didSet`, `compactMap / filter / map` |
| 3 | `MonthPageView.swift` | One notebook sheet: `LazyVGrid`, `Canvas` drawing, custom fonts, `overlay`, small reusable views |
| 4 | `PageCurlView.swift` | **UIKit inside SwiftUI**: `UIViewControllerRepresentable`, `Coordinator`, data source and delegate, `UIHostingController` |
| 5 | `ContentView.swift` | `@Binding`, `.sheet(item:)`, `TextEditor`, `@FocusState`, toolbars, `@Environment(\.dismiss)` |
| 6 | `NotebookCalendarApp.swift` | Entry point |

**Tip:** before doing the page curl, build steps 1–3 and simply show `MonthPageView` in
`ContentView` with two arrow buttons. Add `PageCurlView` once everything else works.

## Concepts to really understand
- **Never compute dates by hand.** Months have 28–31 days, there are leap years and
  daylight saving time. Always use `Calendar`.
- **The Representable bridge.** SwiftUI → UIKit goes through `updateUIViewController`
  (here: a button changed the month, so we flip the page). UIKit → SwiftUI goes through the
  Coordinator writing to a `@Binding` (here: the user swiped, so we update `currentMonth`).
- **Pages are created on demand.** The data source only answers "what's before / after this
  page?", so the calendar has no first or last month.

## Exercises (easy → hard)
1. Change `orientation` to `.horizontal` in `PageCurlView`: now it turns like a book.
2. Change the paper colors, the fonts, or make the weekend columns light gray.
3. Add a page-flip sound (`AVAudioPlayer`) in `didFinishAnimating`.
4. Long-press a day to give it a color (holiday, birthday…). Save it like the notes.
5. Replace `NotesStore` with **SwiftData** so a day can have several events with a time.
6. Add a "day view": one page per day, like a tear-off calendar.
7. Add a home-screen **widget** (WidgetKit) showing today's note.
