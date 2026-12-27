import Foundation
import Testing

@testable import KamaalAPIServices

extension PrivacyManifestTests {
    @Test
    func `KamaalAPIServices ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
