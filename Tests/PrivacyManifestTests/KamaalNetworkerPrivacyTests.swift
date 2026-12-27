import Foundation
import Testing

@testable import KamaalNetworker

extension PrivacyManifestTests {
    @Test
    func `KamaalNetworker ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
