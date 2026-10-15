//
//  Typography.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  The typefaces, loaded.
//
//  Three families travel with the package — Inter for a sans, Source Serif 4
//  for a serif, JetBrains Mono for code and figures — all under the SIL Open
//  Font Licence 1.1, which permits redistribution inside a larger work; the
//  licences travel with them in Resources/Fonts. They are embedded and subset
//  into every document, so a page looks the same on every machine that opens
//  it. Static instances, not variable ones: subsetting a variable font keeps
//  the outlines and drops the deltas that make a weight.
//

import Foundation
import TextPDF

/// Loads the families.
public enum Typography {

    /// JetBrains Mono, for code and for the parts of a page that are data
    /// rather than prose.
    public static func mono() throws -> FontFamily {
        var family = FontFamily(name: "JetBrains Mono")
        for face in monoFaces {
            family.add(try load(face.file), weight: face.weight, italic: face.italic)
        }
        return family
    }

    /// A fresh family, loaded from the package's resources or from the
    /// caller's files.
    ///
    /// Fresh each call, deliberately: an ``EmbeddedFont`` accumulates the
    /// glyphs it has drawn so it can subset itself, so one shared between two
    /// documents would carry the first's characters into the second.
    public static func family(_ typeface: Typeface) throws -> FontFamily {
        var family = FontFamily(name: typeface.displayName)

        guard typeface.files.isEmpty else {
            for face in typeface.files {
                let weight = FontFamily.Weight(rawValue: face.weight) ?? .regular
                family.add(try EmbeddedFont.load(URL(fileURLWithPath: face.path)), weight: weight, italic: face.italic)
            }
            return family
        }

        for face in bundledFaces(of: typeface) {
            family.add(try load(face.file), weight: face.weight, italic: face.italic)
        }
        return family
    }

    /// The bundled files making up a family, by weight and slope.
    static func bundledFaces(of typeface: Typeface) -> [(file: String, weight: FontFamily.Weight, italic: Bool)] {
        switch typeface.bundled {
        case "sourceSerif":
            return [
                ("SourceSerif4-Regular", .regular, false),
                ("SourceSerif4-Semibold", .semibold, false),
                ("SourceSerif4-Bold", .bold, false),
                ("SourceSerif4-It", .regular, true),
            ]
        default:
            return [
                ("Inter-Regular", .regular, false),
                ("Inter-Medium", .medium, false),
                ("Inter-SemiBold", .semibold, false),
                ("Inter-Bold", .bold, false),
                ("Inter-Italic", .regular, true),
            ]
        }
    }

    /// The monospaced family every typeface can reach for.
    static let monoFaces: [(file: String, weight: FontFamily.Weight, italic: Bool)] = [
        ("JetBrainsMono-Regular", .regular, false),
        ("JetBrainsMono-Medium", .medium, false),
        ("JetBrainsMono-Bold", .bold, false),
    ]

    /// A bundled font file by its name without the extension —
    /// `SourceSerif4-Regular` — for a caller that wants the file itself.
    public static func bundledFile(_ name: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
    }

    private static func load(_ file: String) throws -> EmbeddedFont {
        guard let url = bundledFile(file) else { throw TypefaceError.missingFont("\(file).ttf") }
        return try EmbeddedFont.load(url)
    }
}
