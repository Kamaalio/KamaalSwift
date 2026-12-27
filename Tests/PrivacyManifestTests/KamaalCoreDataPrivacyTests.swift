import Foundation
import Testing

@testable import KamaalCoreData

extension PrivacyManifestTests {
    @Test
    func `KamaalCoreData ships its privacy manifest`() throws {
        try verify(Bundle.module)
    }
}
