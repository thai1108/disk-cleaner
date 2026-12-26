import os

/// A thread-safe set of file IDs. File systems hand IDs out in sequence, so bitmap pages
/// stay dense and hold millions of IDs in a few megabytes, where a `Set` needs hundreds.
final class IDBitmap: Sendable {
    private typealias Pages = [UInt64: [UInt64]]

    private static let idsPerPage: UInt64 = 4096
    /// Files of one folder tend to share a page, so parallel workers rarely want the same lock.
    private let shards = (0..<64).map { _ in OSAllocatedUnfairLock(initialState: Pages()) }

    /// Returns false when the ID was already in the set.
    func insert(_ id: UInt64) -> Bool {
        let page = id / Self.idsPerPage
        let bit = Int(id % Self.idsPerPage)
        return shards[Int(page % UInt64(shards.count))].withLock { pages in
            let mask: UInt64 = 1 << UInt64(bit % 64)
            let isNew = pages[page, default: Self.emptyPage][bit / 64] & mask == 0
            if isNew { pages[page, default: Self.emptyPage][bit / 64] |= mask }
            return isNew
        }
    }

    private static let emptyPage = [UInt64](repeating: 0, count: Int(idsPerPage / 64))
}
