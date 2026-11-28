import Testing

import DummyBackend
@testable @_spi(Backends) import SwiftCrossUI

@Suite("Form and NavigationStack tests")
struct NavigationAndFormTests {
    @MainActor
    @Test("Form renders children inside a grouped native list view")
    func formRendersChildren() throws {
        let view = Form {
            Text("First")
            Text("Second")
        }

        let node = ViewGraphHelpers.committedNode(for: view)
        let scrollContainer = try #require(
            node.widget.firstWidget(ofType: DummyBackend.ScrollContainer.self)
        )
        let listView = try #require(
            scrollContainer.firstWidget(ofType: DummyBackend.SelectableListView.self)
        )
        #expect(listView.listStyle == .grouped)
        #expect(listView.items.count == 2)

        let texts = listView.descendantsMatching { (_: DummyBackend.TextView) in true }
        #expect(texts.map(\.content) == ["First", "Second"])
    }

    @MainActor
    @Test("Buttons, NavigationLinks, and Toggles in Form use native list-row styling")
    func formButtonAndNavigationLinkStyling() throws {
        var toggleState = false
        let binding = Binding(get: { toggleState }, set: { toggleState = $0 })
        let view = NavigationStack {
            Form {
                Button("Action") {}
                Toggle("Notifications", isOn: binding)
                NavigationLink("Settings") {
                    Text("Settings Detail")
                }
            }
        }

        let node = ViewGraphHelpers.committedNode(
            for: view,
            proposedSize: ProposedViewSize(320, 480)
        )
        let actionButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Action"
            } != nil
        }
        #expect(actionButton.buttonStyle == .plain)
        #expect(actionButton.size.x > 200)

        let toggleSwitch = try #require(
            node.widget.firstWidget(ofType: DummyBackend.ToggleSwitch.self)
        )
        #expect(toggleSwitch.state == false)

        let linkButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Settings"
            } != nil
        }
        #expect(linkButton.buttonStyle == .plain)
        #expect(linkButton.size.x > 200)
        #expect(
            linkButton.label?.first { (text: DummyBackend.TextView) in
                text.content == "›"
            } != nil
        )
    }

    @MainActor
    @Test("Root-only NavigationStack pushes and pops with NavigationLink")
    func rootOnlyNavigationStackPushAndPop() throws {
        let view = NavigationStack {
            VStack {
                Text("Root")
                NavigationLink("Go to Detail") {
                    Text("Detail View")
                }
            }
        }

        let node = ViewGraphHelpers.committedNode(for: view)

        let rootText = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Root"
        }
        #expect(rootText.content == "Root")

        let linkButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Go to Detail"
            } != nil
        }

        linkButton.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        let detailText = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Detail View"
        }
        #expect(detailText.content == "Detail View")

        let backButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Back"
            } != nil
        }

        backButton.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        let restoredRootText = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Root"
        }
        #expect(restoredRootText.content == "Root")
    }

    @MainActor
    @Test("NavigationLink with custom label and destination supports dismiss")
    func navigationLinkCustomLabelAndDismiss() throws {
        struct DismissibleDetailView: View {
            @Environment(\.dismiss) var dismiss

            var body: some View {
                VStack {
                    Text("Dismissible Detail")
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }

        let view = NavigationStack {
            Form {
                Text("Home")
                NavigationLink {
                    DismissibleDetailView()
                } label: {
                    Text("Open Detail")
                }
            }
        }

        let node = ViewGraphHelpers.committedNode(for: view)

        let linkButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Open Detail"
            } != nil
        }

        linkButton.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        let detailText = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Dismissible Detail"
        }
        #expect(detailText.content == "Dismissible Detail")

        let closeButton = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Close"
            } != nil
        }

        closeButton.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        let homeText = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Home"
        }
        #expect(homeText.content == "Home")
    }

    @MainActor
    @Test("Root-only NavigationStack supports multi-level nested navigation")
    func nestedNavigation() throws {
        let view = NavigationStack {
            VStack {
                Text("Level 0")
                NavigationLink("To Level 1") {
                    VStack {
                        Text("Level 1")
                        NavigationLink("To Level 2", destination: Text("Level 2"))
                    }
                }
            }
        }

        let node = ViewGraphHelpers.committedNode(for: view)

        let toLevel1 = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "To Level 1"
            } != nil
        }
        toLevel1.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        _ = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Level 1"
        }

        let toLevel2 = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "To Level 2"
            } != nil
        }
        toLevel2.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        _ = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Level 2"
        }

        let backToLevel1 = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Back"
            } != nil
        }
        backToLevel1.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        _ = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Level 1"
        }

        let backToLevel0 = try node.widget.locateDescendant { (button: DummyBackend.Button) in
            button.label?.first { (text: DummyBackend.TextView) in
                text.content == "Back"
            } != nil
        }
        backToLevel0.action?()
        _ = ViewGraphHelpers.computeAndCommitExistingNode(node, with: view)

        _ = try node.widget.locateDescendant { (text: DummyBackend.TextView) in
            text.content == "Level 0"
        }
    }
}
