import Foundation
import Testing

@testable import KamaalSettings

extension PrivacyManifestTests {
    @Test
    func `KamaalSettings ships its privacy manifest`() throws {
        try verify(Bundle.module, collectsFeedback: true)
    }
}
