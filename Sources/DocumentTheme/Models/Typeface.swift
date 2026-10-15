//
//  Typeface.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  A typeface the designs can be set in: one of the bundled families, or
//  files of your own.
//
//  A struct rather than an enum so callers are not limited to what happens
//  to be bundled. Somebody with a brand face should not have to fork a
//  package to use it — and a tool that dictates the typeface is dictating
//  most of the design. Loading one is ``Typography``.
//

import Foundation

/// A typeface the designs can be set in.
public struct Typeface: Sendable, Equatable, Codable {

    /// For diagnostics, and for a tool to name.
    public let name: String

    /// Files making up the family. Empty for a bundled one.
    public let files: [Face]

    /// Which bundled family this is, if it is one: `inter`, `sourceSerif`.
    public let bundled: String?

    /// One file of a family of your own.
    public struct Face: Sendable, Equatable, Codable {

        /// Where the static TrueType file is.
        public let path: String

        /// 400 regular, 500 medium, 600 semibold, 700 bold.
        public let weight: Int

        /// Whether this is the italic.
        public let italic: Bool

        /// A face from its parts.
        public init(path: String, weight: Int, italic: Bool) {
            self.path = path
            self.weight = weight
            self.italic = italic
        }

        /// The keys a face may hold.
        public enum CodingKeys: String, CodingKey, CaseIterable, Sendable { case path, weight, italic }
    }

    /// A typeface from its parts.
    public init(name: String, files: [Face], bundled: String?) {
        self.name = name
        self.files = files
        self.bundled = bundled
    }

    /// Inter — a neutral grotesque drawn for screens, with a tall x-height
    /// that stays legible at the sizes a dense page needs.
    public static let inter = Typeface(name: "Inter", files: [], bundled: "inter")

    /// Source Serif 4 — a transitional serif. Reads as considered rather
    /// than current, which suits academia, law and essays.
    public static let sourceSerif = Typeface(name: "Source Serif 4", files: [], bundled: "sourceSerif")

    /// The bundled families, for a caller offering a choice.
    public static let bundledFamilies: [Typeface] = [.inter, .sourceSerif]

    /// The name to show.
    public var displayName: String { name }

    /// The keys a typeface object may hold.
    public enum CodingKeys: String, CodingKey, CaseIterable, Sendable { case name, files, bundled }
}
