// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at http://mozilla.org/MPL/2.0/

import Common
import Foundation
import Shared
import UIKit

/// Opens the settings of the Autopsy server: the engines it asks, and the AI summary with llama.cpp or Gemini.
class AutopsySetting: Setting {
    private weak var settingsDelegate: SupportSettingsDelegate?

    override var url: URL? {
        return URL(string: AutopsyServer.address + "/settings")
    }

    override var accessoryView: UIImageView? {
        guard let theme else { return nil }
        return SettingDisclosureUtility.buildDisclosureIndicator(theme: theme)
    }

    override var accessibilityIdentifier: String? {
        return "AutopsySetting"
    }

    init(settings: SettingsTableViewController, settingsDelegate: SupportSettingsDelegate?) {
        self.settingsDelegate = settingsDelegate
        let theme = settings.currentTheme()
        super.init(
            title: NSAttributedString(
                string: Self.titleText,
                attributes: [
                    NSAttributedString.Key.foregroundColor: theme.colors.textPrimary
                ]
            )
        )
    }

    override func onClick(_ navigationController: UINavigationController?) {
        // In a tab, not in the settings' own web view, whose cookies are thrown away: some choices are kept in one.
        guard let url else { return }
        settingsDelegate?.pressedOpenSupportPage(url: url)
    }

    private static var titleText: String {
        let isArabic = Bundle.main.preferredLocalizations.first?.hasPrefix("ar") == true
        return isArabic ? "Autopsy والملخص الذكي" : "Autopsy and AI summary"
    }
}
