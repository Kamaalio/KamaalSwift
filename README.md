# KamaalSwift

Swift libraries for building Apple apps. Add the products your target uses.

[Get started](docs/getting-started.md) · [Develop and test](docs/development.md) · [License](LICENSE)

| Product | Guide |
| --- | --- |
| KamaalAlgorithms | [Fuzzy matching and search](Sources/KamaalAlgorithms/README.md) |
| KamaalAPIServices | [GitHub issue reporting](Sources/KamaalAPIServices/README.md) |
| KamaalBrowser | [Open links from SwiftUI](Sources/KamaalBrowser/README.md) |
| KamaalCloud | [CloudKit records and subscriptions](Sources/KamaalCloud/README.md) |
| KamaalCoreData | [Code-first Core Data](Sources/KamaalCoreData/README.md) |
| KamaalExtensions | [Swift and Foundation extensions](Sources/KamaalExtensions/README.md) |
| KamaalLogger | [Logs, visibility, and JSON](Sources/KamaalLogger/README.md) |
| KamaalNavigation | [Navigation stacks and screen routing](Sources/KamaalNavigation/README.md) |
| KamaalNetworker | [HTTP requests and response decoding](Sources/KamaalNetworker/README.md) |
| KamaalPopUp | [HUDs and bottom pop-ups](Sources/KamaalPopUp/README.md) |
| KamaalSettings | [Configurable settings screens](Sources/KamaalSettings/README.md) |
| KamaalStructures | [Queues, stacks, and linked nodes](Sources/KamaalStructures/README.md) |
| KamaalUI | [SwiftUI controls and modifiers](Sources/KamaalUI/README.md) |
| KamaalUtils | [Files, preferences, Keychain, and processes](Sources/KamaalUtils/README.md) |

## Privacy

Each of the 14 libraries ships a separate `PrivacyInfo.xcprivacy` resource.
None tracks users. Two libraries have additional declarations.

- **KamaalUtils** declares UserDefaults reason `1C8F.1` for reads, writes and
  removals requested through `UserDefaultsValue` and `UserDefaultsObject`.
- **KamaalSettings** declares Other User Content for app functionality.
  When configured, the feedback form sends the submitted title and description
  to the GitHub repository selected by the app. The declaration assumes a
  shared reporting account and no link to the sender's identity.

Review your app's own disclosures for any identifying information, extra
feedback data, network payloads or CloudKit records you supply. Check the
combined privacy report in Xcode Organizer before distribution.
