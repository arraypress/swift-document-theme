//
//  Decoding.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  Reading hand-written JSON without demanding every field — the rules every
//  document library in the family reads its designs, themes and documents
//  by, written once.
//
//  Swift's synthesised decoder does not use a property's default value: a
//  type whose initialiser lets you omit nine arguments still refuses JSON
//  that omits nine keys. So the decoders are written out, each defaulting
//  what is absent and refusing what is wrong, naming the key — because these
//  files are typed by hand, and "the file is invalid" is not an answer. A
//  key the type does not have is refused too, by RecipeKit's
//  `refuseUnknownKeys`, before any of this runs.
//

import Foundation

extension KeyedDecodingContainer {

    /// The value at `key`, or `fallback` when the key is absent or null.
    ///
    /// Absent and *wrong* are different answers. Written with `try?` this
    /// would default both, so one mistyped value would quietly drop a whole
    /// block and render a document that looked finished. A malformed value
    /// throws and names itself.
    public func value<T: Decodable>(_ key: Key, or fallback: T) throws -> T {
        try decodeIfPresent(T.self, forKey: key) ?? fallback
    }

    /// The value at `key`, or nothing when it is absent or null.
    public func maybe<T: Decodable>(_ key: Key) throws -> T? {
        try decodeIfPresent(T.self, forKey: key)
    }

    /// A named choice at `key` — a page size, a density — matched without
    /// regard to case, or `fallback` when the key is absent. A name that is
    /// none of the choices is refused with the names that are.
    public func choice<T: RawRepresentable & CaseIterable>(
        _ key: Key, or fallback: T, called what: String
    ) throws -> T where T.RawValue == String {
        guard let written = try decodeIfPresent(String.self, forKey: key) else { return fallback }
        guard let matched = T.matching(written) else {
            throw DecodingError.noSuch(what, called: written, options: T.allCases.map(\.rawValue),
                                       at: codingPath + [key])
        }
        return matched
    }
}

extension Decoder {

    /// A named choice where the whole value is the name, saying what the
    /// choices are when it is not one.
    ///
    /// "There is no heading style called "tabbed"" and a list beats "Cannot
    /// initialize Style from invalid String value tabbed", which tells
    /// somebody editing a JSON file nothing they did not already know.
    public func choice<T: RawRepresentable & CaseIterable>(
        _ type: T.Type, called what: String
    ) throws -> T where T.RawValue == String {
        let raw = try singleValueContainer().decode(String.self)
        guard let value = T.matching(raw) else {
            throw DecodingError.noSuch(what, called: raw, options: T.allCases.map(\.rawValue), at: codingPath)
        }
        return value
    }

    /// The value as a bare string, where the JSON wrote one instead of an
    /// object — `"typeface": "serif"`, `"dates": "2023"` — or nil where it
    /// did not, so the keyed decode can go ahead.
    public func shorthand() -> String? {
        guard let single = try? singleValueContainer() else { return nil }
        return try? single.decode(String.self)
    }
}

extension RawRepresentable where Self: CaseIterable, RawValue == String {

    /// The case written as `raw`, without regard to case: `"Letter"` and
    /// `"letter"` are one choice, and a file typed by hand should not be
    /// refused over a capital.
    public static func matching(_ raw: String) -> Self? {
        let typed = raw.lowercased()
        return allCases.first { $0.rawValue.lowercased() == typed }
    }
}

extension DecodingError {

    /// "There is no page size called "foolscap" — one of: A4, Letter": what
    /// somebody editing a JSON file needs to read next.
    /// - Parameter advice: What to write instead, where the list is not the
    ///   whole answer.
    public static func noSuch(
        _ what: String, called raw: String, options: [String], at path: [any CodingKey], advice: String = ""
    ) -> DecodingError {
        var description = "There is no \(what) called \"\(raw)\" — one of: " + options.joined(separator: ", ")
        if !advice.isEmpty { description += ". " + advice }
        return .dataCorrupted(DecodingError.Context(codingPath: path, debugDescription: description))
    }
}
