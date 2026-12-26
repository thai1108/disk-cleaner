import Foundation
import Testing
@testable import DiskCleaner
@testable import DiskCleanerCore

@MainActor @Suite struct AnalysisTests {
    private func volume(_ path: String = "/Volumes/Test", available: Int64) -> Volume {
        Volume(
            url: URL(fileURLWithPath: path), name: "Test", totalCapacity: 1_000, availableCapacity: available,
            availableIncludingPurgeable: available + 10, isRoot: false, isInternal: true, format: "APFS"
        )
    }

    private func analysis(of target: ScanTarget) -> Analysis {
        Analysis(target: target, root: FileNode(rootPath: target.path, kind: .directory), unreadableCount: 0, duration: 1)
    }

    /// The results header and the sidebar show the same disk, so they must agree on free space.
    @Test func followsFreeSpaceOfItsVolumeAfterTheScan() {
        let analysis = analysis(of: ScanTarget(volume: volume(available: 100)))

        analysis.updateVolume(from: [volume("/Volumes/Other", available: 5), volume(available: 300)])

        #expect(analysis.volume?.availableCapacity == 300)
        #expect(analysis.unaccountedSpace == 700)
    }

    @Test func keepsLastKnownSpaceWhenItsVolumeIsGone() {
        let analysis = analysis(of: ScanTarget(volume: volume(available: 100)))

        analysis.updateVolume(from: [])

        #expect(analysis.volume?.availableCapacity == 100)
    }

    @Test func folderScanHasNoVolume() {
        let analysis = analysis(of: ScanTarget(folder: FileManager.default.temporaryDirectory))

        analysis.updateVolume(from: [volume("/", available: 300)])

        #expect(analysis.volume == nil)
    }
}
