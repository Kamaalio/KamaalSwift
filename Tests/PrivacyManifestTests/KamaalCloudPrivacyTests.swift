import Foundation
import Testing

@testable import KamaalCloud

extension PrivacyManifestTests {
    @Test
    func `KamaalCloud ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
