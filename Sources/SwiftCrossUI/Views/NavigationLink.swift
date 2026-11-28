/// A view that controls a navigation presentation.
///
/// You can use a `NavigationLink` inside a ``NavigationStack`` to push a
/// destination view or append a value to the stack's path. Unlike Apple's
/// SwiftUI API, a value-based `NavigationLink` with an explicit
/// ``NavigationPath`` binding can also be placed outside of a
/// ``NavigationStack`` as long as they share the same path.
public struct NavigationLink<Label: View, Destination: View>: View {
    private enum Target {
        case destination(Destination)
        case value(any Codable, path: Binding<NavigationPath>?)
    }

    @Environment(\.navigationStackContext) private var navigationStackContext
    @Environment(\.listStyle) private var listStyle

    /// The label to display on the link.
    private let label: Label
    /// The target to navigate to when clicked.
    private let target: Target

    public var body: some View {
        if listStyle == .grouped {
            Button {
                performNavigation()
            } label: {
                HStack {
                    label
                    Spacer()
                    Text("›")
                        .foregroundColor(.gray)
                }
            }
        } else {
            Button {
                performNavigation()
            } label: {
                label
            }
        }
    }

    /// Creates a navigation link that presents a destination view.
    ///
    /// - Parameters:
    ///   - destination: A view for the navigation link to present.
    ///   - label: A view builder to produce a label describing the
    ///     `destination` to present.
    public init(
        @ViewBuilder destination: () -> Destination,
        @ViewBuilder label: () -> Label
    ) {
        self.label = label()
        self.target = .destination(destination())
    }

    /// Creates a navigation link that presents a destination view.
    ///
    /// - Parameters:
    ///   - destination: A view for the navigation link to present.
    ///   - label: A view builder to produce a label describing the
    ///     `destination` to present.
    public init(
        destination: Destination,
        @ViewBuilder label: () -> Label
    ) {
        self.label = label()
        self.target = .destination(destination)
    }

    /// Creates a navigation link that presents a destination view, with a text
    /// label that the link generates from a title string.
    ///
    /// - Parameters:
    ///   - title: A string for creating a text label.
    ///   - destination: A view for the navigation link to present.
    public init(
        _ title: String,
        @ViewBuilder destination: () -> Destination
    ) where Label == Text {
        self.label = Text(title)
        self.target = .destination(destination())
    }

    /// Creates a navigation link that presents a destination view, with a text
    /// label that the link generates from a title string.
    ///
    /// - Parameters:
    ///   - title: A string for creating a text label.
    ///   - destination: A view for the navigation link to present.
    public init(
        _ title: String,
        destination: Destination
    ) where Label == Text {
        self.label = Text(title)
        self.target = .destination(destination)
    }

    /// Creates a navigation link that presents the view corresponding to a value.
    /// The link is handled by whatever ``NavigationStack`` is sharing the same
    /// navigation path.
    ///
    /// - Parameters:
    ///   - label: The label to display on the button.
    ///   - value: The value to append to the navigation path when clicked.
    ///   - path: The navigation path to append to when clicked.
    public init(
        _ label: String,
        value: some Codable,
        path: Binding<NavigationPath>
    ) where Label == Text, Destination == Never {
        self.label = Text(label)
        self.target = .value(value, path: path)
    }

    /// Creates a navigation link that presents the view corresponding to a value
    /// in the enclosing ``NavigationStack``.
    ///
    /// - Parameters:
    ///   - title: A string for creating a text label.
    ///   - value: The value to append to the navigation stack's path when clicked.
    public init(
        _ title: String,
        value: some Codable
    ) where Label == Text, Destination == Never {
        self.label = Text(title)
        self.target = .value(value, path: nil)
    }

    /// Creates a navigation link that presents the view corresponding to a value
    /// in the enclosing ``NavigationStack``.
    ///
    /// - Parameters:
    ///   - value: The value to append to the navigation stack's path when clicked.
    ///   - label: A view builder to produce a label describing the link.
    public init(
        value: some Codable,
        @ViewBuilder label: () -> Label
    ) where Destination == Never {
        self.label = label()
        self.target = .value(value, path: nil)
    }

    private func performNavigation() {
        switch target {
            case .destination(let destination):
                if let navigationStackContext {
                    navigationStackContext.pushDestination(AnyView(destination))
                } else {
                    logger.warning(
                        "NavigationLink activated outside of a NavigationStack"
                    )
                }
            case .value(let value, let path):
                if let path {
                    path.wrappedValue.append(value)
                } else if let navigationStackContext {
                    navigationStackContext.pushValue(value)
                } else {
                    logger.warning(
                        "NavigationLink activated without a NavigationPath or enclosing NavigationStack"
                    )
                }
        }
    }
}
