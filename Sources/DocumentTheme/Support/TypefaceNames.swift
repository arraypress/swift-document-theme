//
//  TypefaceNames.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  The words that name a bundled family, however somebody typed them.
//

import Foundation

enum TypefaceNames {

    /// Every way of naming a bundled family that is read, in the order a
    /// message lists them.
    static let accepted = ["inter", "sans", "sourceSerif", "serif"]

    /// The bundled family a short name means: `inter`/`sans` or
    /// `sourceSerif`/`source-serif`/`serif`, in any case.
    static func bundled(_ name: String) -> Typeface? {
        switch name.lowercased() {
        case "inter", "sans": return .inter
        case "sourceserif", "source-serif", "serif": return .sourceSerif
        default: return nil
        }
    }
}
