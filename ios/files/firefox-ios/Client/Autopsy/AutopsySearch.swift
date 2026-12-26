// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at http://mozilla.org/MPL/2.0/

import Common
import Shared
import UIKit

/// Autopsy as a search engine of the browser.
enum AutopsySearch {
    static let engineID = "autopsy"
    static let name = "Autopsy"
    static let imageName = "autopsyMark"

    /// First in the list, which makes it the default until the user picks another one.
    static func engine() -> OpenSearchEngine {
        return OpenSearchEngine(engineID: engineID,
                                shortName: name,
                                telemetrySuffix: nil,
                                image: UIImage(named: imageName) ?? UIImage(),
                                searchTemplate: AutopsyServer.address + "/search?q={searchTerms}",
                                suggestTemplate: AutopsyServer.address + "/suggest?q={searchTerms}",
                                isCustomEngine: false)
    }

    /// Whether a page comes from the server inside this app. It never crosses a network, so it isn't "not secure".
    static func isOwnPage(_ url: URL?) -> Bool {
        guard let url else { return false }
        return url.scheme == "http" && url.host == "127.0.0.1" && url.port == Int(AutopsyServer.port)
    }

    /// This app is not made by Mozilla, so it sends Mozilla no usage data, joins no studies and shows no sponsored
    /// content. News stories on the home page can be switched on in the settings.
    static func applyDefaults(to prefs: Prefs) {
        let off = [
            AppConstants.prefSendUsageData,
            AppConstants.prefSendDailyUsagePing,
            AppConstants.prefSendCrashReports,
            AppConstants.prefStudiesToggle,
            AppConstants.prefRolloutsToggle,
            PrefsKeys.FeatureFlags.SponsoredShortcuts,
            PrefsKeys.SearchSettings.showFirefoxSponsoredSuggestions,
            PrefsKeys.UserFeatureFlagPrefs.ASPocketStories
        ]
        for key in off where prefs.boolForKey(key) == nil {
            prefs.setBool(false, forKey: key)
        }
    }
}
