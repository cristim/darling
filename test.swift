import UIKit
setvbuf(stdout, nil, _IONBF, 0)
MainActor.assumeIsolated {
    func show(_ s: String, _ h: UICollectionViewDiffableDataSource<Int, Int>.ReorderingHandlers) {
        print(s, "can", h.canReorderItem.map { "set 1:\($0(1)) 2:\($0(2))" } ?? "nil", "will", h.willReorder == nil ? "nil" : "set", "did", h.didReorder == nil ? "nil" : "set")
    }
    let view = UICollectionView(frame: CGRect(x: 0, y: 0, width: 9, height: 9), collectionViewLayout: UICollectionViewFlowLayout())
    let source = UICollectionViewDiffableDataSource<Int, Int>(collectionView: view) { _, _, _ in nil }
    show("new struct", .init()); show("new source", source.reorderingHandlers)
    source.reorderingHandlers.canReorderItem = { $0 == 1 }; show("can in place", source.reorderingHandlers)
    source.reorderingHandlers.didReorder = { _ in }; show("did in place", source.reorderingHandlers)
    var h = source.reorderingHandlers; h.canReorderItem = nil; source.reorderingHandlers = h; show("can nil", source.reorderingHandlers)
    var g = UICollectionViewDiffableDataSource<Int, Int>.ReorderingHandlers(); g.canReorderItem = { $0 == 2 }; show("struct can", g)
    source.reorderingHandlers = g; show("assigned", source.reorderingHandlers)
    source.reorderingHandlers = .init(); show("reset", source.reorderingHandlers)
}
print("PASS")
