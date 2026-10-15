//
//  TypographyTests.swift
//  DocumentThemeTests
//
//  Created by David Sherlock on 2026.
//

import Foundation
import Testing
import DocumentTheme
import TextPDF

struct TypographyTests {

    @Test func loadsEveryBundledFamily() throws {
        for typeface in Typeface.bundledFamilies {
            #expect(try Typography.family(typeface).name == typeface.displayName)
        }
        #expect(try Typography.mono().name == "JetBrains Mono")
    }

    @Test func aBundledFamilyIsItsName() throws {
        #expect(String(decoding: try JSONEncoder().encode(Typeface.sourceSerif), as: UTF8.self) == ##""sourceSerif""##)
        #expect(try JSONDecoder().decode(Typeface.self, from: Data(##""Source-Serif""##.utf8)) == .sourceSerif)
        #expect(try JSONDecoder().decode(Typeface.self, from: Data(##""sans""##.utf8)) == .inter)
    }
}
