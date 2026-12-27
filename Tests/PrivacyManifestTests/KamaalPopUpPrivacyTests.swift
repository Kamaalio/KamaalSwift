import Foundation
import Testing

@testable import KamaalPopUp

extension PrivacyManifestTests {
    @Test
    func `KamaalPopUp ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
