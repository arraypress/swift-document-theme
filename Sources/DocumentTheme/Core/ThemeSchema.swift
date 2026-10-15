//
//  ThemeSchema.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation

/// The theme's shape as JSON Schema, for an editor or an agent writing one.
public enum ThemeSchema {

    /// The schema as text.
    public static var json: String { ThemeSchemaText.json }

    /// The schema as the bytes of a file.
    public static var data: Data { Data(json.utf8) }

    /// The file's name, for a tool writing it out.
    public static let filename = "theme.schema.json"
}
