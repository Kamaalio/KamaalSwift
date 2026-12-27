import Foundation
import Testing

@testable import KamaalNavigation

extension PrivacyManifestTests {
    @Test
    func `KamaalNavigation ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
