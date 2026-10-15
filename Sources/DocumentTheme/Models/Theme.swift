//
//  Theme.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  How a document looks, separated from which design it is.
//
//  A theme is the brand: the typeface, the accent, the page, how tightly it
//  is set, the logo. It does not change the arrangement — that is the
//  design's job. It is one shape for every document library in the family
//  (Markdown documents, résumés, letters, cards), so one `brand.json` dresses
//  them all; a field a kind of document has no place for is left alone by
//  it (a résumé has no logo slot; a Markdown document is always light).
//
//  Only the shape lives here. Reading one is `Theme+Decoding`, changing one
//  field by name is `ThemeVars`, and what each library draws from it —
//  margins, palettes — is that library's.
//

import Foundation
import TextPDF

/// The look applied to a design.
public struct Theme: Sendable, Equatable, Codable {

    /// The typeface, where somebody chose one.
    ///
    /// `nil` is not a look — it means *no preference*, and the design's own
    /// face decides. A value always wins, including Inter named explicitly at
    /// a serif design: it is the caller's page, and choosing the default face
    /// on purpose has to be sayable, which is why this is optional rather
    /// than defaulted.
    public var typeface: Typeface?

    /// Brand colour as hex. Near-black by default; designs spend it on rules,
    /// headings and links, never on body text.
    public var accent: String

    /// The paper.
    public var pageSize: PageSize

    /// How tightly the page is set.
    public var density: Density

    /// Whether body prose is set flush to both edges, where the measure is
    /// wide enough for it.
    public var justified: Bool

    /// Light or dark. Résumés, letters and cards.
    public var scheme: Scheme

    /// The page colour, as hex, overriding the scheme's. Résumés, letters and
    /// cards.
    public var tint: String?

    /// A logo, as a path to a PNG or JPEG, for the designs with a place for
    /// one. Markdown documents. Relative to the file that named it.
    public var logo: String?

    /// A theme from its parts; every one has the plain default.
    public init(
        typeface: Typeface? = nil,
        accent: String = "#111111",
        pageSize: PageSize = .a4,
        density: Density = .normal,
        justified: Bool = false,
        scheme: Scheme = .light,
        tint: String? = nil,
        logo: String? = nil
    ) {
        self.typeface = typeface
        self.accent = accent
        self.pageSize = pageSize
        self.density = density
        self.justified = justified
        self.scheme = scheme
        self.tint = tint
        self.logo = logo
    }

    /// The keys a theme file may hold.
    public enum CodingKeys: String, CodingKey, CaseIterable, Sendable {
        case typeface, accent, pageSize, density, justified, scheme, tint, logo
    }
}
