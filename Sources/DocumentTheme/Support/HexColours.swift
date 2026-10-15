//
//  HexColours.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  What a theme accepts as a colour: hex, with or without the `#`, three
//  or six digits — what the PDF writer reads. Anything else used to render
//  black without a word; a theme refuses it instead.
//

import Foundation

enum HexColours {

    /// Whether `text` is a colour the writer reads: `#1F3A5F`, `1F3A5F`, `#FFF`.
    static func isHex(_ text: String) -> Bool {
        var digits = Substring(text.trimmingCharacters(in: .whitespacesAndNewlines))
        if digits.hasPrefix("#") { digits = digits.dropFirst() }
        return (digits.count == 3 || digits.count == 6) && digits.allSatisfy(\.isHexDigit)
    }

    /// The message for a colour that is not one.
    static func refusal(_ text: String) -> String {
        "There is no colour called \"\(text)\" — a colour is hex, like #1F3A5F"
    }
}
