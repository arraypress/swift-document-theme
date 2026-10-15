//
//  Theme+Decoding.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation
import RecipeKit
import TextPDF

extension Theme {

    /// Decodes a theme the way somebody writes one: name what you want
    /// changed and leave the rest out; a key a theme does not have, a
    /// colour that is not hex, a page size, density or scheme that is not
    /// one, refused by name.
    ///
    /// An absent `typeface` matters most — it decodes as *no preference*,
    /// which is what lets the design's own face through.
    public init(from decoder: Decoder) throws {
        try decoder.refuseUnknownKeys(CodingKeys.self, noun: "theme")
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            typeface: try container.maybe(.typeface),
            accent: try container.colour(.accent) ?? "#111111",
            pageSize: try container.choice(.pageSize, or: .a4, called: "page size"),
            density: try container.choice(.density, or: .normal, called: "density"),
            justified: try container.value(.justified, or: false),
            scheme: try container.choice(.scheme, or: .light, called: "scheme"),
            tint: try container.colour(.tint),
            logo: try container.maybe(.logo)
        )
    }
}

extension KeyedDecodingContainer where Key == Theme.CodingKeys {

    /// A hex colour at `key`, or nil when it is absent or null.
    fileprivate func colour(_ key: Key) throws -> String? {
        guard let text = try decodeIfPresent(String.self, forKey: key) else { return nil }
        guard HexColours.isHex(text) else {
            throw DecodingError.dataCorrupted(.init(codingPath: codingPath + [key],
                                                    debugDescription: HexColours.refusal(text)))
        }
        return text
    }
}
