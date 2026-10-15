//
//  Density.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//

import Foundation

/// How tightly the page is set. What each setting does to the leading and
/// the margins is the library's that draws the page.
public enum Density: String, Sendable, CaseIterable, Codable {

    /// For a document with room to breathe.
    case relaxed

    case normal

    /// A few more lines on every page.
    case compact
}
