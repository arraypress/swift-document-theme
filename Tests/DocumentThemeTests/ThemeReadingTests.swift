//
//  ThemeReadingTests.swift
//  DocumentThemeTests
//
//  Created by David Sherlock on 2026.
//

import Foundation
import Testing
import DocumentTheme
import RecipeKit
import TextPDF

struct ThemeReadingTests {

    func theme(_ json: String) throws -> Theme {
        try JSONDecoder().decode(Theme.self, from: Data(json.utf8))
    }

    func refusal(_ json: String) -> String {
        do { _ = try theme(json); return "(read)" } catch { return Decoding.describe(error) }
    }

    @Test func anEmptyFileIsThePlainTheme() throws {
        #expect(try theme("{}") == Theme())
        #expect(Theme().typeface == nil)
    }

    @Test func readsEveryFieldAndNamesInAnyCase() throws {
        let read = try theme(#"""
            {"typeface": "serif", "accent": "#1F3A5F", "pageSize": "letter", "density": "COMPACT",
             "justified": true, "scheme": "dark", "tint": "F6F1E8", "logo": "mark.png"}
            """#)
        #expect(read == Theme(typeface: .sourceSerif, accent: "#1F3A5F", pageSize: .letter, density: .compact,
                              justified: true, scheme: .dark, tint: "F6F1E8", logo: "mark.png"))
    }

    @Test func refusesAMisspeltKeyWithTheOneItMeant() {
        #expect(refusal(##"{"acent": "#111"}"##) == "acent is not a theme field — did you mean accent?")
        #expect(refusal(##"{"pagesize": "A4"}"##) == "pagesize is not a theme field — did you mean pageSize?")
        #expect(refusal(##"{"typeface": {"name": "Brand", "fils": []}}"##)
                == "typeface.fils is not a theme field — did you mean typeface.files?")
        #expect(refusal(##"{"typeface": {"name": "Brand", "files": [{"path": "a.ttf", "wieght": 700}]}}"##)
                == "typeface.files.0.wieght is not a theme field — did you mean typeface.files.0.weight?")
    }

    @Test func refusesWrongValuesByName() {
        #expect(refusal(##"{"accent": "navy"}"##) == ##""accent" — There is no colour called "navy" — a colour is hex, like #1F3A5F"##)
        #expect(refusal(##"{"tint": "#12345"}"##).hasPrefix(##""tint" — There is no colour called"##))
        #expect(refusal(##"{"pageSize": "foolscap"}"##) == ##""pageSize" — There is no page size called "foolscap" — one of: A4, A5, Letter, Legal"##)
        #expect(refusal(##"{"justified": "yes"}"##) == ##""justified" should be true or false"##)
        #expect(refusal(##"{"typeface": "comic"}"##).contains(##"There is no bundled typeface called "comic""##))
    }

    @Test func aNullTintIsNoTint() throws {
        #expect(try theme(##"{"tint": null}"##).tint == nil)
    }

    @Test func roundTrips() throws {
        let custom = Theme(typeface: .custom(name: "Brand", regular: URL(fileURLWithPath: "/f/Brand.ttf")),
                           accent: "#7A4A2B", pageSize: .a5, density: .relaxed, justified: true, scheme: .dark,
                           tint: "#F6F1E8", logo: "/l.png")
        for original in [Theme(), Theme(typeface: .inter), custom] {
            #expect(try JSONDecoder().decode(Theme.self, from: JSONEncoder().encode(original)) == original)
        }
    }

    @Test func overlaysABlockOnAPreset() throws {
        let preset = Theme(typeface: .sourceSerif, accent: "#1F3A5F", density: .relaxed)
        let laid = try preset.overlaid(with: ["accent": "#7A4A2B", "scheme": "dark"])
        #expect(laid == Theme(typeface: .sourceSerif, accent: "#7A4A2B", density: .relaxed, scheme: .dark))
        #expect(throws: RecipeError.self) { try preset.overlaid(with: ["acccent": "#000"]) }
    }

    @Test func pathsComeFromTheFileThatNamedThem() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("brand.json")
        try Data(##"{"logo": "mark.png", "typeface": {"name": "Brand", "files": [{"path": "fonts/B.ttf"}]}}"##.utf8).write(to: file)
        let read = try Theme(contentsOf: file)
        #expect(read.logo == folder.appendingPathComponent("mark.png").standardizedFileURL.path)
        #expect(read.typeface?.files.first?.path == folder.appendingPathComponent("fonts/B.ttf").standardizedFileURL.path)
        #expect(read.typeface?.files.first?.weight == 400)
    }
}
