//
//  Typeface+Files.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation
import RecipeKit

extension Typeface {

    /// A family loaded from files on disk: static TrueType instances, one per
    /// weight. Only the weights given are available; a design asking for one
    /// that is missing gets the nearest that is, so a family of two files
    /// renders everything.
    ///
    /// Static rather than variable: a variable font would embed as its default
    /// weight throughout, and the PDF writer refuses one rather than let that
    /// happen quietly.
    public static func custom(
        name: String,
        regular: URL,
        medium: URL? = nil,
        semibold: URL? = nil,
        bold: URL? = nil,
        italic: URL? = nil
    ) -> Typeface {
        var faces = [Face(path: regular.path, weight: 400, italic: false)]
        if let medium { faces.append(Face(path: medium.path, weight: 500, italic: false)) }
        if let semibold { faces.append(Face(path: semibold.path, weight: 600, italic: false)) }
        if let bold { faces.append(Face(path: bold.path, weight: 700, italic: false)) }
        if let italic { faces.append(Face(path: italic.path, weight: 400, italic: true)) }
        return Typeface(name: name, files: faces, bundled: nil)
    }

    /// The same family with its files' relative paths taken from `folder` —
    /// the folder of the file that named them.
    public func resolvingPaths(from folder: URL) -> Typeface {
        Typeface(name: name, files: files.map {
            Face(path: RecipePaths.usable($0.path, from: folder), weight: $0.weight, italic: $0.italic)
        }, bundled: bundled)
    }
}
