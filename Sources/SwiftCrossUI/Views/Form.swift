/// A container for grouping controls used for data entry, such as in settings
/// or inspectors.
///
/// Renders its content using each platform's native grouped list view inside a
/// vertically scrollable container.
public struct Form<Content: View>: View {
    /// The content of the form.
    private var content: Content

    /// Creates a form with the given content.
    ///
    /// - Parameter content: A view builder that creates the content of this
    ///   form.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            FormList(content: content)
                .padding()
        }
    }
}

private struct FormList<Content: View>: TypeSafeView, View {
    typealias Children = FormListChildren

    var body: Content

    init(content: Content) {
        self.body = content
    }

    func children<Backend: BaseAppBackend>(
        backend: Backend,
        snapshots: [ViewGraphSnapshotter.NodeSnapshot]?,
        environment: EnvironmentValues
    ) -> FormListChildren {
        let formEnvironment = Self.formEnvironment(from: environment)
        let inner = body.children(
            backend: backend,
            snapshots: snapshots,
            environment: formEnvironment
        )
        return FormListChildren(wrapping: inner, backend: backend)
    }

    func layoutableChildren<Backend: BaseAppBackend>(
        backend: Backend,
        children: FormListChildren
    ) -> [LayoutSystem.LayoutableChild] {
        body.layoutableChildren(backend: backend, children: children.inner)
    }

    func asWidget<Backend: BaseAppBackend>(
        _ children: FormListChildren,
        backend: Backend
    ) -> Backend.Widget {
        backend.createSelectableListView()
    }

    func computeLayout<Backend: BaseAppBackend>(
        _ widget: Backend.Widget,
        children: FormListChildren,
        proposedSize: ProposedViewSize,
        environment: EnvironmentValues,
        backend: Backend
    ) -> ViewLayoutResult {
        let formEnvironment = Self.formEnvironment(from: environment)
        let baseRowPadding = backend.baseItemPadding(ofSelectableListView: widget)
        let minimumRowSize = backend.minimumRowSize(ofSelectableListView: widget)
        let rowPadding = Self.rowPadding(for: baseRowPadding)
        let horizontalTotalPadding = rowPadding.axisTotals.x + baseRowPadding.axisTotals.x
        let verticalTotalPadding = rowPadding.axisTotals.y + baseRowPadding.axisTotals.y

        let rowChildren = body.layoutableChildren(backend: backend, children: children.inner)

        var childResults: [ViewLayoutResult] = []
        var rowHeightsDouble: [Double] = []
        var minWidths: [Double] = []

        for child in rowChildren {
            let fullRowWidth: Double? = proposedSize.width.map { width in
                max(Double(minimumRowSize.x), width - Double(baseRowPadding.axisTotals.x), 0)
            }
            let paddedRowWidth: Double? = proposedSize.width.map { width in
                max(
                    Double(minimumRowSize.x) - Double(rowPadding.axisTotals.x),
                    width - Double(horizontalTotalPadding),
                    0
                )
            }

            var childResult = child.computeLayout(
                proposedSize: ProposedViewSize(paddedRowWidth, nil),
                environment: formEnvironment
            )

            if childResult.preferences.fillsFormRow {
                if let fullRowWidth {
                    childResult = child.computeLayout(
                        proposedSize: ProposedViewSize(fullRowWidth, nil),
                        environment: formEnvironment
                    )
                }
                rowHeightsDouble.append(
                    max(
                        childResult.size.height + Double(baseRowPadding.axisTotals.y),
                        Double(minimumRowSize.y)
                    )
                )
                minWidths.append(childResult.size.width + Double(baseRowPadding.axisTotals.x))
            } else {
                rowHeightsDouble.append(
                    max(
                        childResult.size.height + Double(verticalTotalPadding),
                        Double(minimumRowSize.y)
                    )
                )
                minWidths.append(childResult.size.width + Double(horizontalTotalPadding))
            }

            childResults.append(childResult)
        }

        let height = rowHeightsDouble.reduce(0, +)
        let minimumWidth = minWidths.max() ?? 0
        let size = ViewSize(
            max(proposedSize.width ?? minimumWidth, minimumWidth),
            height
        )

        return ViewLayoutResult(
            size: size,
            childResults: childResults
        )
    }

    func commit<Backend: BaseAppBackend>(
        _ widget: Backend.Widget,
        children: FormListChildren,
        layout: ViewLayoutResult,
        environment: EnvironmentValues,
        backend: Backend
    ) {
        let formEnvironment = Self.formEnvironment(from: environment)
        let baseRowPadding = backend.baseItemPadding(ofSelectableListView: widget)
        let minimumRowSize = backend.minimumRowSize(ofSelectableListView: widget)
        let rowPadding = Self.rowPadding(for: baseRowPadding)

        let rowChildren = body.layoutableChildren(backend: backend, children: children.inner)
        let childWidgets = children.inner.widgets(for: backend)
        children.syncRowContainers(for: childWidgets, backend: backend)

        var rowHeights: [Int] = []
        let rowWidth = max(
            LayoutSystem.roundSize(layout.size.width) - baseRowPadding.axisTotals.x,
            minimumRowSize.x
        )

        for (index, child) in rowChildren.enumerated() {
            let childResult = child.commit()
            let rowContainer: Backend.Widget = children.rowContainers[index].into()
            let effectivePadding = childResult.preferences.fillsFormRow ? EdgeInsets() : rowPadding

            let contentRowHeight =
                LayoutSystem.roundSize(childResult.size.height) + effectivePadding.axisTotals.y
            let totalRowHeight = max(
                contentRowHeight + baseRowPadding.axisTotals.y,
                minimumRowSize.y
            )
            let containerHeight = max(
                totalRowHeight - baseRowPadding.axisTotals.y,
                contentRowHeight
            )
            let containerWidth = max(
                rowWidth,
                LayoutSystem.roundSize(childResult.size.width) + effectivePadding.axisTotals.x
            )

            backend.setSize(of: rowContainer, to: SIMD2(containerWidth, containerHeight))
            backend.setPosition(
                ofChildAt: 0,
                in: rowContainer,
                to: SIMD2(effectivePadding.leading, effectivePadding.top)
            )
            rowHeights.append(totalRowHeight)
        }

        backend.setItems(
            ofSelectableListView: widget,
            to: children.rowContainers.map { $0.into() },
            withRowHeights: rowHeights
        )
        backend.setSize(of: widget, to: layout.size.vector)
        backend.updateSelectableListView(widget, environment: formEnvironment)
        backend.setSelectedItem(ofSelectableListView: widget, toItemAt: nil)
    }

    private static func formEnvironment(from environment: EnvironmentValues) -> EnvironmentValues {
        environment
            .with(\.listStyle, .grouped)
            .with(\.buttonStyle, environment.buttonStyle ?? .plain)
            .with(\.toggleStyle, .switch)
    }

    private static func rowPadding(for baseRowPadding: EdgeInsets) -> EdgeInsets {
        EdgeInsets(
            top: max(12 - baseRowPadding.top, 0),
            bottom: max(12 - baseRowPadding.bottom, 0),
            leading: max(16 - baseRowPadding.leading, 0),
            trailing: max(16 - baseRowPadding.trailing, 0)
        )
    }
}

private class FormListChildren: ViewGraphNodeChildren {
    var inner: any ViewGraphNodeChildren
    var rowContainers: [AnyWidget]

    var widgets: [AnyWidget] {
        rowContainers
    }

    var erasedNodes: [ErasedViewGraphNode] {
        inner.erasedNodes
    }

    init<Backend: BaseAppBackend>(
        wrapping inner: any ViewGraphNodeChildren,
        backend: Backend
    ) {
        self.inner = inner
        self.rowContainers = []
        syncRowContainers(for: inner.widgets(for: backend), backend: backend)
    }

    func syncRowContainers<Backend: BaseAppBackend>(
        for childWidgets: [Backend.Widget],
        backend: Backend
    ) {
        guard rowContainers.count != childWidgets.count else {
            return
        }

        if childWidgets.count > rowContainers.count {
            for widget in childWidgets.dropFirst(rowContainers.count) {
                let container = backend.createContainer()
                backend.insert(widget, into: container, at: 0)
                rowContainers.append(AnyWidget(container))
            }
        } else {
            rowContainers.removeLast(rowContainers.count - childWidgets.count)
        }
    }
}
