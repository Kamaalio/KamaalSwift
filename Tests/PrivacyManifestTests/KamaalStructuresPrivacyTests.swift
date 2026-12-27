import Foundation
import Testing

@testable import KamaalStructures

extension PrivacyManifestTests {
    @Test
    func `KamaalStructures ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
