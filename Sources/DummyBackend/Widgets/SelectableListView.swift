@_spi(Backends) import SwiftCrossUI

extension DummyBackend {
    public class SelectableListView: Widget {
        public var items: [Widget] = []
        public var rowHeights: [Int] = []
        public var selectionHandler: ((Int) -> Void)?
        public var selectedIndex: Int?
        public var listStyle: ListStyle = .default

        public override func getChildren() -> [Widget] {
            items
        }
    }
}
