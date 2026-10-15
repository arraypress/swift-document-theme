//
//  Typeface+Codable.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation
import RecipeKit

extension Typeface {

    /// A bundled family is its name — `"inter"`, `"serif"` — because that is
    /// what a theme file wants to say. A family of your own is the object,
    /// with the files that make it.
    public init(from decoder: Decoder) throws {
        if let name = decoder.shorthand() {
            guard let family = TypefaceNames.bundled(name) else {
                throw DecodingError.noSuch(
                    "bundled typeface", called: name, options: TypefaceNames.accepted, at: decoder.codingPath,
                    advice: "A family of your own is an object: {\"name\": …, \"files\": […]}."
                )
            }
            self = family
            return
        }
        try decoder.refuseUnknownKeys(CodingKeys.self, noun: "theme")
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            name: try container.decode(String.self, forKey: .name),
            files: try container.value(.files, or: []),
            bundled: try container.maybe(.bundled)
        )
    }

    /// A bundled family as its name; a family of your own as the object.
    public func encode(to encoder: Encoder) throws {
        if let bundled, files.isEmpty {
            var single = encoder.singleValueContainer()
            try single.encode(bundled)
            return
        }
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(name, forKey: .name)
        try container.encode(files, forKey: .files)
        try container.encodeIfPresent(bundled, forKey: .bundled)
    }
}

extension Typeface.Face {

    /// Every key but `path` has a default: regular, upright.
    public init(from decoder: Decoder) throws {
        try decoder.refuseUnknownKeys(CodingKeys.self, noun: "theme")
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            path: try container.decode(String.self, forKey: .path),
            weight: try container.value(.weight, or: 400),
            italic: try container.value(.italic, or: false)
        )
    }
}
