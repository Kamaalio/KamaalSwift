import Foundation
import Testing

@testable import KamaalUtils

extension PrivacyManifestTests {
    @Test
    func `KamaalUtils ships its privacy manifest`() throws {
        try verify(Bundle.module, userDefaultsWrapper: true)
    }
}
