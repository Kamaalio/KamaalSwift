import Foundation
import Testing

@testable import KamaalLogger

extension PrivacyManifestTests {
    @Test
    func `KamaalLogger ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
