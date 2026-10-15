//
//  ThemeVarsTests.swift
//  DocumentThemeTests
//
//  Created by David Sherlock on 2026.
//

import Foundation
import Testing
import DocumentTheme
import RecipeKit
import TextPDF

struct ThemeVarsTests {

    let folder = URL(fileURLWithPath: "/tmp")

    func apply(_ vars: [String: String], to theme: Theme = Theme(),
               reads: [ThemeVar] = ThemeVar.allCases) throws(RecipeError) -> Theme {
        try ThemeVars.applied(vars, to: theme, reads: reads, folder: folder)
    }

    func refusal(_ vars: [String: String], reads: [ThemeVar] = ThemeVar.allCases) -> String {
        do { _ = try apply(vars, reads: reads); return "(applied)" } catch { return error.message }
    }

    @Test func setsEachField() throws {
        let theme = try apply(["accent": "#1F3A5F", "typeface": "serif", "density": "compact", "page-size": "letter",
                               "justified": "yes", "scheme": "Dark", "tint": "F6F1E8"])
        #expect(theme == Theme(typeface: .sourceSerif, accent: "#1F3A5F", pageSize: .letter, density: .compact,
                               justified: true, scheme: .dark, tint: "F6F1E8"))
    }

    @Test func anEmptyValueRestoresTheDefault() throws {
        let set = Theme(typeface: .inter, accent: "#1F3A5F", pageSize: .letter, density: .compact, justified: true,
                        scheme: .dark, tint: "#FFF", logo: "/l.png")
        let cleared = try apply(["accent": "", "typeface": "", "density": "", "page-size": "", "justified": "",
                                 "scheme": "", "tint": "", "logo": ""], to: set)
        #expect(cleared == Theme())
    }

    @Test func refusesANameTheToolDoesNotRead() {
        #expect(refusal(["acent": "#111"]) == "acent is not a var — did you mean accent?")
        #expect(refusal(["logo": "a.png"], reads: [.accent, .density])
                == "logo is not a var (accent, density)")
        #expect(refusal(["pagesize": "a4"]) == "pagesize is not a var — did you mean page-size?")
    }

    @Test func refusesABadValueSayingWhatItTakes() {
        #expect(refusal(["accent": "navy"]) == "accent is a hex colour, like #1F3A5F; not navy")
        #expect(refusal(["density": "tight"]) == "density is relaxed, normal, compact; not tight")
        #expect(refusal(["page-size": "b5"]) == "page-size is a4, a5, letter, legal; not b5")
        #expect(refusal(["justified": "maybe"]) == "justified is true or false; not maybe")
        #expect(refusal(["typeface": "comic"]).hasPrefix("typeface is inter, sourceSerif, or .ttf files"))
        #expect(refusal(["typeface": "/nowhere/Brand.ttf"]) == "No typeface file at /nowhere/Brand.ttf")
        #expect(refusal(["logo": "nowhere.png"]) == "No logo at nowhere.png")
    }

    @Test func readsTypefaceFilesInWeightOrder() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        for name in ["R.ttf", "B.ttf"] { try Data().write(to: dir.appendingPathComponent(name)) }
        let theme = try ThemeVars.applied(["typeface": "R.ttf,B.ttf"], to: Theme(), reads: [.typeface], folder: dir)
        #expect(theme.typeface?.name == "R")
        #expect(theme.typeface?.files.map(\.weight) == [400, 500])
    }
}

struct ThemeVarPathTests {

    @Test func pathsMoveWithTheFileThatHoldsThem() {
        let from = URL(fileURLWithPath: "/work")
        let moved = ThemeVars.movedPaths(["typeface": "fonts/R.ttf, fonts/B.ttf", "logo": "/elsewhere/l.png", "accent": "#111"],
                                         from: from, to: URL(fileURLWithPath: "/work/recipes"))
        #expect(moved["typeface"] == "/work/fonts/R.ttf,/work/fonts/B.ttf")
        #expect(moved["logo"] == "/elsewhere/l.png")
        #expect(moved["accent"] == "#111")
        let inside = ThemeVars.movedPaths(["typeface": "fonts/R.ttf", "logo": "l.png"], from: from, to: from)
        #expect(inside == ["typeface": "fonts/R.ttf", "logo": "l.png"])
        #expect(ThemeVars.movedPaths(["typeface": "serif"], from: from, to: URL(fileURLWithPath: "/x")) == ["typeface": "serif"])
    }
}
