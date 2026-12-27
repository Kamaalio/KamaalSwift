import Foundation
import Testing

@testable import KamaalUI

extension PrivacyManifestTests {
    @Test
    func `KamaalUI ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
