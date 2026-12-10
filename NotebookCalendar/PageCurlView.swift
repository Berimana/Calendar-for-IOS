//
//  PageCurlView.swift
//  NotebookCalendar
//
//  THE PAGE-TURN EFFECT.
//  SwiftUI has no built-in "page curl", but UIKit does: UIPageViewController
//  with `.pageCurl`. `UIViewControllerRepresentable` lets us use a UIKit
//  controller inside SwiftUI. This is a skill you will need in real apps.
//
//  How it works:
//  - Each page is a UIHostingController showing a SwiftUI MonthPageView.
//  - The data source answers "which page comes before / after this one?".
//    We create pages on demand, so the calendar is infinite.
//  - The Coordinator is the object UIKit talks to (data source + delegate).
//

import SwiftUI
import UIKit

struct PageCurlView: UIViewControllerRepresentable {

    /// The month currently visible. A Binding, so SwiftUI buttons
    /// ("Today", arrows) can change it, and swiping updates it back.
    @Binding var currentMonth: Date
    let store: NotesStore
    let onSelectDay: (Date) -> Void

    /// Try `.horizontal` to turn pages like a book instead of a wall calendar.
    var orientation: UIPageViewController.NavigationOrientation = .vertical

    // MARK: Representable

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let pageController = UIPageViewController(
            transitionStyle: .pageCurl,
            navigationOrientation: orientation,
            // .min = the binding is at the top (vertical) or left (horizontal).
            options: [.spineLocation: UIPageViewController.SpineLocation.min.rawValue]
        )
        pageController.dataSource = context.coordinator
        pageController.delegate = context.coordinator
        pageController.view.backgroundColor = .clear

        pageController.setViewControllers(
            [context.coordinator.makePage(for: currentMonth)],
            direction: .forward,
            animated: false
        )

        // UIPageViewController also flips when you TAP near an edge.
        // That would fight with tapping on days, so we keep only the swipe.
        for recognizer in pageController.gestureRecognizers
        where recognizer is UITapGestureRecognizer {
            recognizer.isEnabled = false
        }
        return pageController
    }

    /// Called by SwiftUI whenever `currentMonth` (or anything else) changes.
    func updateUIViewController(_ pageController: UIPageViewController, context: Context) {
        context.coordinator.parent = self

        guard let visible = pageController.viewControllers?.first as? MonthPageController,
              !CalendarMath.isSameMonth(visible.month, currentMonth)
        else { return }

        // The month was changed by a button: flip to it with an animation.
        let direction: UIPageViewController.NavigationDirection =
            currentMonth > visible.month ? .forward : .reverse
        pageController.setViewControllers(
            [context.coordinator.makePage(for: currentMonth)],
            direction: direction,
            animated: true
        )
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: PageCurlView
        private let haptic = UIImpactFeedbackGenerator(style: .light)

        init(parent: PageCurlView) {
            self.parent = parent
        }

        func makePage(for month: Date) -> MonthPageController {
            let page = MonthPageView(
                month: month,
                store: parent.store,
                onSelectDay: { [weak self] day in self?.parent.onSelectDay(day) }
            )
            return MonthPageController(month: month, rootView: page)
        }

        // Data source: the page BEFORE the current one.
        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerBefore viewController: UIViewController) -> UIViewController? {
            guard let page = viewController as? MonthPageController else { return nil }
            return makePage(for: CalendarMath.month(page.month, adding: -1))
        }

        // Data source: the page AFTER the current one.
        func pageViewController(_ pageViewController: UIPageViewController,
                                viewControllerAfter viewController: UIViewController) -> UIViewController? {
            guard let page = viewController as? MonthPageController else { return nil }
            return makePage(for: CalendarMath.month(page.month, adding: 1))
        }

        // Delegate: a swipe finished. If the page really turned,
        // tell SwiftUI which month is now visible.
        func pageViewController(_ pageViewController: UIPageViewController,
                                didFinishAnimating finished: Bool,
                                previousViewControllers: [UIViewController],
                                transitionCompleted completed: Bool) {
            guard completed,
                  let visible = pageViewController.viewControllers?.first as? MonthPageController
            else { return }
            haptic.impactOccurred()
            parent.currentMonth = visible.month
        }
    }
}

// MARK: - One page controller

/// A hosting controller that remembers which month it shows.
final class MonthPageController: UIHostingController<MonthPageView> {
    let month: Date

    init(month: Date, rootView: MonthPageView) {
        self.month = month
        super.init(rootView: rootView)
        // The page must be opaque, otherwise the curl shows through it.
        view.backgroundColor = UIColor(Paper.sheet)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }
}
