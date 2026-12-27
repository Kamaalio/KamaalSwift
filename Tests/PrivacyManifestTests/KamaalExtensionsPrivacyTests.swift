import Foundation
import Testing

@testable import KamaalExtensions

extension PrivacyManifestTests {
    @Test
    func `KamaalExtensions ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
