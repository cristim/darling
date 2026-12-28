// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

@_spi(Private) import SwiftUI

extension SettingsNavigationPath {
    // GUESS: a path without tokens; no name creates a path, and what the data holds is unknown.
    @_spi(Private) public var pathToken: PathToken { .pathTokens([]) }
}
