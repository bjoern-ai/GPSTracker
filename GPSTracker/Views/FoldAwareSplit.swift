import SwiftUI

/// Lays out a map and its details for any screen shape: stacked on a normal
/// iPhone in portrait, side by side when there is room (landscape, the open
/// iPhone Duo), and split along the fold when the iPhone Duo reports one, so
/// that no text or button sits on the hinge.
struct FoldAwareSplit<Primary: View, Secondary: View>: View {
    /// Height of the primary view when stacked on a normal screen.
    var stackedPrimaryHeight: CGFloat
    /// When stacked without a fold: true keeps the primary view fixed above the
    /// scrolling details, false scrolls it away with them.
    var pinsPrimaryWhenStacked: Bool
    @ViewBuilder var primary: Primary
    /// Not scrollable itself; the split wraps it in a scroll view. Give it
    /// vertical padding, as it starts right below or beside the primary view.
    @ViewBuilder var secondary: Secondary

    /// Narrower than this, side by side would squeeze the details too much.
    private static var minimumSideBySideWidth: CGFloat { 560 }
    /// A fold closer than this to an edge is ignored for the layout.
    private static var minimumPaneLength: CGFloat { 160 }

    private enum Arrangement: Equatable {
        /// Primary on top with the given height, then a gap (the fold), then the details.
        case stacked(primaryHeight: CGFloat, gap: CGFloat, pinned: Bool)
        /// Primary on the leading side with the given width, then a gap, then the details.
        case sideBySide(primaryWidth: CGFloat, gap: CGFloat)
    }

    var body: some View {
        GeometryReader { proxy in
            switch arrangement(in: proxy) {
            case .stacked(let height, let gap, let pinned):
                if pinned {
                    VStack(spacing: gap) {
                        primary.frame(height: height)
                        ScrollView { secondary }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            primary
                                .frame(height: height)
                                .padding(.top, 16)
                            secondary
                        }
                    }
                }
            case .sideBySide(let width, let gap):
                HStack(spacing: gap) {
                    primary.frame(width: width)
                    ScrollView { secondary }
                }
            }
        }
    }

    private func arrangement(in proxy: GeometryProxy) -> Arrangement {
        let size = proxy.size
        if #available(iOS 27.1, *), let fold = foldArrangement(in: proxy) {
            return fold
        }
        if size.width > size.height, size.width >= Self.minimumSideBySideWidth {
            return .sideBySide(primaryWidth: (size.width * 0.5).rounded(), gap: 0)
        }
        // Wide but tall screens (the open iPhone Duo in portrait) get a larger map.
        let height = max(stackedPrimaryHeight, (size.height * 0.4).rounded())
        return .stacked(
            primaryHeight: size.width >= Self.minimumSideBySideWidth ? height : stackedPrimaryHeight,
            gap: 0,
            pinned: pinsPrimaryWhenStacked
        )
    }

    /// Splits the view along a fold (division) that crosses it, if any. An
    /// active fold (device bent) is kept free of content; an inactive one
    /// (device flat open) only decides where the map ends, so the two halves
    /// line up with the two halves of the display.
    @available(iOS 27.1, *)
    private func foldArrangement(in proxy: GeometryProxy) -> Arrangement? {
        let size = proxy.size
        let bounds = CGRect(origin: .zero, size: size)
        let folds = proxy.reservedRegions(kind: .division, options: .includeInactive)
            .filter { $0.frame.intersects(bounds) }
        guard let fold = folds.first(where: \.isActive) ?? folds.first else { return nil }
        let frame = fold.frame.intersection(bounds)
        if frame.height >= frame.width {
            // A vertical fold: one pane on each side of it.
            guard frame.minX >= Self.minimumPaneLength,
                  size.width - frame.maxX >= Self.minimumPaneLength else { return nil }
            return fold.isActive
                ? .sideBySide(primaryWidth: frame.minX, gap: frame.width)
                : .sideBySide(primaryWidth: frame.midX.rounded(), gap: 0)
        } else {
            // A horizontal fold, e.g. half open on a table: map above, details below.
            guard fold.isActive,
                  frame.minY >= Self.minimumPaneLength,
                  size.height - frame.maxY >= Self.minimumPaneLength else { return nil }
            return .stacked(primaryHeight: frame.minY, gap: frame.height, pinned: true)
        }
    }
}
