import SwiftUI
import UIKit

/// 全螢幕「翻書模式」：整頁滿版山景，左右滑動時由 UIPageViewController 的 .pageCurl
/// 做出真正的書頁捲曲效果（不是一般的水平滑動）。
struct BookReaderView: View {
    @Environment(\.dismiss) private var dismiss

    let mountain: Mountain
    let look: PhotoLook

    @State private var pageIndex: Int

    init(mountain: Mountain, initialPage: Int, look: PhotoLook) {
        self.mountain = mountain
        self.look = look
        let last = max(mountain.gallery.count - 1, 0)
        _pageIndex = State(initialValue: min(max(initialPage, 0), last))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            PageCurlReader(mountain: mountain, look: look, pageIndex: $pageIndex)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button {
                        SoundPlayer.shared.play(.tap)
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(.black.opacity(0.42), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.24), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("關閉翻書模式")

                    Spacer()

                    Label("翻書模式", systemImage: "book.pages.fill")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.38), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))

                    Spacer()

                    Color.clear.frame(width: 42, height: 42)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(mountain.gallery.indices, id: \.self) { index in
                        Button {
                            SoundPlayer.shared.play(.pick)
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                pageIndex = index
                            }
                        } label: {
                            Capsule(style: .continuous)
                                .fill(index == pageIndex ? Color.white : Color.white.opacity(0.36))
                                .frame(width: index == pageIndex ? 24 : 7, height: 7)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("第 \(index + 1) 頁")
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.black.opacity(0.32), in: Capsule())
                .padding(.bottom, 14)
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .background(Color.black)
    }
}

// MARK: - One full-page spread

struct BookPageView: View {
    let mountain: Mountain
    let photo: MountainPhoto
    let pageNumber: Int
    let total: Int
    let look: PhotoLook

    private var titleSize: CGFloat {
        UIScreen.main.bounds.width >= 700 ? 56 : 42
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                Image(photo.id)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .modifier(PhotoLookModifier(look: look))

                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.58), location: 0.0),
                        .init(color: .clear, location: 0.25),
                        .init(color: .black.opacity(0.08), location: 0.55),
                        .init(color: .black.opacity(0.88), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)

                VStack(alignment: .leading, spacing: 10) {
                    Text(mountain.range.name)
                        .font(.caption.weight(.bold))
                        .tracking(1.4)
                        .foregroundStyle(Palette.gold)

                    Text(mountain.name)
                        .font(.system(size: titleSize, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 6)

                    Text(photo.caption)
                        .font(.system(size: 16, weight: .medium, design: .serif))
                        .foregroundStyle(.white.opacity(0.94))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(alignment: .center, spacing: 10) {
                        Text("攝影：\(photo.credit) · \(photo.license)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.78))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Text(String(format: "%02d / %02d", pageNumber + 1, total))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.94))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.36), in: Capsule())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 96)
                .padding(.top, 96)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}

// MARK: - UIPageViewController(.pageCurl)

struct PageCurlReader: UIViewControllerRepresentable {
    let mountain: Mountain
    let look: PhotoLook
    @Binding var pageIndex: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let options: [UIPageViewController.OptionsKey: Any] = [
            .spineLocation: NSNumber(value: UIPageViewController.SpineLocation.min.rawValue)
        ]
        let controller = UIPageViewController(
            transitionStyle: .pageCurl,
            navigationOrientation: .horizontal,
            options: options
        )
        controller.dataSource = context.coordinator
        controller.delegate = context.coordinator
        controller.isDoubleSided = false
        controller.view.backgroundColor = .black

        let start = min(max(pageIndex, 0), max(mountain.gallery.count - 1, 0))
        context.coordinator.currentIndex = start
        if let first = context.coordinator.controller(at: start) {
            controller.setViewControllers([first], direction: .forward, animated: false)
        }
        return controller
    }

    func updateUIViewController(_ controller: UIPageViewController, context: Context) {
        let coordinator = context.coordinator
        let count = mountain.gallery.count
        let target = min(max(pageIndex, 0), max(count - 1, 0))
        guard target != coordinator.currentIndex,
              controller.viewControllers?.first is BookPageController,
              let next = coordinator.controller(at: target) else { return }

        let direction: UIPageViewController.NavigationDirection = target > coordinator.currentIndex ? .forward : .reverse
        coordinator.currentIndex = target
        controller.setViewControllers([next], direction: direction, animated: true)
    }

    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: PageCurlReader
        var currentIndex = 0

        init(parent: PageCurlReader) {
            self.parent = parent
        }

        func controller(at index: Int) -> BookPageController? {
            let gallery = parent.mountain.gallery
            guard gallery.indices.contains(index) else { return nil }
            let page = BookPageView(
                mountain: parent.mountain,
                photo: gallery[index],
                pageNumber: index,
                total: gallery.count,
                look: parent.look
            )
            let host = BookPageController(index: index, rootView: page)
            host.view.backgroundColor = .black
            return host
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
            guard let current = viewController as? BookPageController else { return nil }
            return controller(at: current.index - 1)
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
            guard let current = viewController as? BookPageController else { return nil }
            return controller(at: current.index + 1)
        }

        func pageViewController(
            _ pageViewController: UIPageViewController,
            didFinishAnimating finished: Bool,
            previousViewControllers: [UIViewController],
            transitionCompleted completed: Bool
        ) {
            guard completed, let current = pageViewController.viewControllers?.first as? BookPageController else { return }
            currentIndex = current.index
            if parent.pageIndex != current.index {
                parent.pageIndex = current.index
                SoundPlayer.shared.play(.pick)
            }
        }
    }
}

final class BookPageController: UIHostingController<BookPageView> {
    let index: Int

    init(index: Int, rootView: BookPageView) {
        self.index = index
        super.init(rootView: rootView)
    }

    @MainActor @preconcurrency required dynamic init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
