import Foundation
import Testing

@testable import KamaalAlgorithms

extension PrivacyManifestTests {
    @Test
    func `KamaalAlgorithms ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
