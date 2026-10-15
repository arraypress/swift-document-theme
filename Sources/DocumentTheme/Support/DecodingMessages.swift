//
//  DecodingMessages.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  A decoding failure said the way a person reads a file: by key.
//
//  Foundation's own message is "The data couldn't be read because it is
//  missing", which does not say what is missing or where — leaving the
//  caller to diff their file against the documentation by eye.
//

import Foundation

/// Describes a decoding failure by the key it is about.
public enum Decoding {

    /// One line naming the key and what is wrong with it: `missing
    /// "experience[1].role"`, `"page.margin" should be a number`. A key the
    /// file should not have (RecipeKit's strict reading) says so itself.
    public static func describe(_ error: any Error) -> String {
        guard let decoding = error as? DecodingError else { return error.localizedDescription }

        switch decoding {
        case .keyNotFound(let key, let context):
            return "missing \"\(path(context.codingPath, key.stringValue))\""
        case .typeMismatch(let expected, let context):
            return "\"\(path(context.codingPath))\" should be \(name(of: expected))"
        case .valueNotFound(let expected, let context):
            return "\"\(path(context.codingPath))\" is null; expected \(name(of: expected))"
        case .dataCorrupted(let context):
            guard !context.codingPath.isEmpty else { return "not valid JSON" }
            // The library says which values are allowed — "There is no
            // heading style called "stripe" — one of: ruled, plain…" — and
            // throwing that away for "is not readable" throws away the only
            // part that tells somebody what to type instead.
            return "\"\(path(context.codingPath))\" — \(context.debugDescription)"
        @unknown default:
            return error.localizedDescription
        }
    }

    /// `experience[1].role`, the way somebody would point at it in the file.
    static func path(_ codingPath: [any CodingKey], _ last: String? = nil) -> String {
        var parts: [String] = []
        for key in codingPath {
            if let index = key.intValue {
                parts.append("[\(index)]")
            } else {
                parts.append(parts.isEmpty ? key.stringValue : ".\(key.stringValue)")
            }
        }
        if let last { parts.append(parts.isEmpty ? last : ".\(last)") }
        return parts.joined()
    }

    static func name(of type: Any.Type) -> String {
        switch type {
        case is String.Type: return "text"
        case is Int.Type, is Double.Type: return "a number"
        case is Bool.Type: return "true or false"
        default: return "an object"
        }
    }
}
