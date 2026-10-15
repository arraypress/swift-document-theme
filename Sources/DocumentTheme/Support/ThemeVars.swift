//
//  ThemeVars.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  `--var name=value`: one field of the theme, by name, for one run — the
//  slots every design has. `--var accent=#1F3A5F --var density=compact`.
//  Each tool says which it reads (a résumé has no logo; a Markdown document
//  is never dark), and a name it does not read is refused with the one it
//  was probably meant to be, never ignored.
//

import Foundation
import RecipeKit
import TextPDF

/// A theme field `--var` can set.
public enum ThemeVar: String, CaseIterable, Sendable {
    case accent, typeface, density
    case pageSize = "page-size"
    case justified, scheme, tint, logo

    /// What it takes, for help text and messages.
    public var takes: String {
        switch self {
        case .accent, .tint: "a hex colour, like #1F3A5F"
        case .typeface: "inter, sourceSerif, or .ttf files: regular[,medium,semibold,bold,italic]"
        case .density: Density.allCases.map(\.rawValue).joined(separator: ", ")
        case .pageSize: PageSize.allCases.map { $0.rawValue.lowercased() }.joined(separator: ", ")
        case .justified: "true or false"
        case .scheme: Scheme.allCases.map(\.rawValue).joined(separator: ", ")
        case .logo: "a PNG or JPEG"
        }
    }
}

public enum ThemeVars {

    /// `theme` with each of `vars` set, in name order. `reads` is what the
    /// tool takes; paths (a typeface's files, a logo) are taken from
    /// `folder` when relative and must be there. An empty value clears an
    /// optional field (tint, logo, typeface) or restores a default.
    public static func applied(_ vars: [String: String], to theme: Theme, reads: [ThemeVar],
                               folder: URL) throws(RecipeError) -> Theme {
        var theme = theme
        for (name, value) in vars.sorted(by: { $0.key < $1.key }) {
            theme = try applied(name, value, to: theme, reads: reads, folder: folder)
        }
        return theme
    }

    /// `theme` with one var set.
    static func applied(_ name: String, _ value: String, to theme: Theme, reads: [ThemeVar],
                        folder: URL) throws(RecipeError) -> Theme {
        guard let field = ThemeVar(rawValue: name), reads.contains(field) else {
            let names = reads.map(\.rawValue)
            let close = FieldPaths.closest(name, among: names).map { " — did you mean \($0)?" }
                ?? " (\(names.joined(separator: ", ")))"
            throw RecipeError("\(name) is not a var\(close)")
        }
        var theme = theme
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        switch field {
        case .accent:
            theme.accent = text.isEmpty ? Theme().accent : try colour(text, field)
        case .tint:
            theme.tint = text.isEmpty ? nil : try colour(text, field)
        case .typeface:
            theme.typeface = text.isEmpty ? nil : try typeface(text, folder: folder)
        case .density:
            theme.density = text.isEmpty ? Theme().density : try choice(text, field, Density.allCases)
        case .pageSize:
            theme.pageSize = text.isEmpty ? Theme().pageSize : try choice(text, field, PageSize.allCases)
        case .scheme:
            theme.scheme = text.isEmpty ? Theme().scheme : try choice(text, field, Scheme.allCases)
        case .justified:
            switch text.lowercased() {
            case "true", "yes", "1": theme.justified = true
            case "false", "no", "0", "": theme.justified = false
            default: throw RecipeError("justified is true or false; not \(text)")
            }
        case .logo:
            theme.logo = text.isEmpty ? nil : try file(text, folder: folder, what: "logo")
        }
        return theme
    }

    /// `vars` with the paths in them (a typeface's files, a logo) as a file
    /// in `to` should hold them, when they were written from `from`:
    /// relative when inside that folder, absolute otherwise — so a recipe
    /// and the files it names move as one.
    public static func movedPaths(_ vars: [String: String], from: URL, to: URL) -> [String: String] {
        var moved = vars
        let move = { (path: String) in RecipePaths.stored(RecipePaths.usable(path, from: from), from: to) }
        if let typeface = vars[ThemeVar.typeface.rawValue], !typeface.isEmpty, TypefaceNames.bundled(typeface) == nil {
            moved[ThemeVar.typeface.rawValue] = typeface.split(separator: ",")
                .map { move($0.trimmingCharacters(in: .whitespaces)) }.joined(separator: ",")
        }
        if let logo = vars[ThemeVar.logo.rawValue], !logo.isEmpty { moved[ThemeVar.logo.rawValue] = move(logo) }
        return moved
    }

    // MARK: Reading one value

    static func colour(_ text: String, _ field: ThemeVar) throws(RecipeError) -> String {
        guard HexColours.isHex(text) else { throw RecipeError("\(field.rawValue) is \(field.takes); not \(text)") }
        return text
    }

    static func choice<T: RawRepresentable & CaseIterable>(_ text: String, _ field: ThemeVar,
                                                           _ all: T.AllCases) throws(RecipeError) -> T
        where T.RawValue == String {
        guard let value = T.matching(text) else { throw RecipeError("\(field.rawValue) is \(field.takes); not \(text)") }
        return value
    }

    /// A bundled family by name, or files on disk: regular first, then
    /// medium, semibold, bold and italic, as many as there are.
    static func typeface(_ text: String, folder: URL) throws(RecipeError) -> Typeface {
        if let bundled = TypefaceNames.bundled(text) { return bundled }
        let paths = text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        guard paths.count <= 5 else {
            throw RecipeError("typeface takes up to five files — regular, medium, semibold, bold, italic; not \(paths.count)")
        }
        var urls: [URL] = []
        for path in paths {
            guard path.lowercased().hasSuffix(".ttf") || path.contains("/") else {
                throw RecipeError("typeface is \(ThemeVar.typeface.takes); not \(text)")
            }
            urls.append(URL(fileURLWithPath: try file(path, folder: folder, what: "typeface file")))
        }
        return Typeface.custom(name: urls[0].deletingPathExtension().lastPathComponent, regular: urls[0],
                               medium: urls.count > 1 ? urls[1] : nil, semibold: urls.count > 2 ? urls[2] : nil,
                               bold: urls.count > 3 ? urls[3] : nil, italic: urls.count > 4 ? urls[4] : nil)
    }

    /// A path from `folder` that must be there.
    static func file(_ path: String, folder: URL, what: String) throws(RecipeError) -> String {
        let usable = RecipePaths.usable(path, from: folder)
        guard FileManager.default.fileExists(atPath: usable) else { throw RecipeError("No \(what) at \(path)") }
        return usable
    }
}
