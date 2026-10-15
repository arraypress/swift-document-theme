//
//  Theme+Files.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  Themes as files: read strictly, laid over one another, and with the paths
//  inside them taken from the file that named them.
//

import Foundation
import RecipeKit

extension Theme {

    /// A theme file, read strictly, its paths (typeface files, logo) taken
    /// from the file's own folder.
    public init(contentsOf url: URL) throws {
        let theme = try JSONDecoder().decode(Theme.self, from: try Data(contentsOf: url))
        self = theme.resolvingPaths(from: url.deletingLastPathComponent())
    }

    /// This theme with the keys of `object` laid over it — a theme block in a
    /// document, over the preset the command named. Read as strictly as a
    /// file: a key a theme does not have is refused.
    public func overlaid(with object: [String: Any]) throws -> Theme {
        var merged = try JSONSerialization.jsonObject(with: JSONEncoder().encode(self)) as? [String: Any] ?? [:]
        for (key, value) in object { merged[key] = value }
        return try JSONDecoder().decode(Theme.self, from: JSONSerialization.data(withJSONObject: merged))
    }

    /// The same theme with its relative paths taken from `folder`.
    public func resolvingPaths(from folder: URL) -> Theme {
        var theme = self
        theme.typeface = typeface?.resolvingPaths(from: folder)
        theme.logo = logo.map { RecipePaths.usable($0, from: folder) }
        return theme
    }
}
