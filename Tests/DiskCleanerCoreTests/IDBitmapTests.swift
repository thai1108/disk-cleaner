import Testing
@testable import DiskCleanerCore

@Suite struct IDBitmapTests {
    @Test func remembersEveryID() {
        let bitmap = IDBitmap()
        // Neighbors, word and page boundaries, and the IDs of the sealed system volume.
        let ids: [UInt64] = [0, 1, 63, 64, 4095, 4096, 4096 * 64, 1_152_921_500_312_580_014, .max]

        #expect(ids.allSatisfy { bitmap.insert($0) })
        #expect(!ids.contains { bitmap.insert($0) })
        #expect(bitmap.insert(2))
    }
}
