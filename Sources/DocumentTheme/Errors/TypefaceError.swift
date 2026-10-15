//
//  TypefaceError.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation

/// Why a bundled family could not be loaded.
public enum TypefaceError: Error, LocalizedError, Equatable, Sendable {

    /// A bundled font file is not in the package's resources.
    case missingFont(String)

    public var errorDescription: String? {
        switch self {
        case .missingFont(let name):
            return "\(name) is missing from the package resources. The build did not copy Resources/Fonts."
        }
    }
}
