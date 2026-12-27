import Foundation
import Testing

@testable import KamaalBrowser

extension PrivacyManifestTests {
    @Test
    func `KamaalBrowser ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
