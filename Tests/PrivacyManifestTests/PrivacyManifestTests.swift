import Foundation
import Testing

struct PrivacyManifestTests {
    // Each test imports one library so Bundle.module resolves to that library's resource bundle.
    func verify(_ bundle: Bundle, userDefaultsWrapper: Bool = false, collectsFeedback: Bool = false) throws {
        let url = try #require(bundle.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        let manifest = try #require(plist as? [String: Any])
        #expect(manifest["NSPrivacyTracking"] as? Bool == false)

        let access = try #require(manifest["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let wrapper: [String: Any] = [
            "NSPrivacyAccessedAPIType": "NSPrivacyAccessedAPICategoryUserDefaults",
            "NSPrivacyAccessedAPITypeReasons": ["1C8F.1"],
        ]
        #expect(NSArray(array: access).isEqual(to: userDefaultsWrapper ? [wrapper] : []))

        let collection = try #require(manifest["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let feedback: [String: Any] = [
            "NSPrivacyCollectedDataType": "NSPrivacyCollectedDataTypeOtherUserContent",
            "NSPrivacyCollectedDataTypeLinked": false,
            "NSPrivacyCollectedDataTypeTracking": false,
            "NSPrivacyCollectedDataTypePurposes": ["NSPrivacyCollectedDataTypePurposeAppFunctionality"],
        ]
        #expect(NSArray(array: collection).isEqual(to: collectsFeedback ? [feedback] : []))
    }
}
