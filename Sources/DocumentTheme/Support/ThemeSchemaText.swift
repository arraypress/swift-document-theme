//
//  ThemeSchemaText.swift
//  DocumentTheme
//
//  Created by David Sherlock on 2026.
//
//  The theme's JSON Schema (draft 2020-12), compiled in as a string rather
//  than shipped as a resource, so it is there however the binary is reached.
//  Kept honest by the document libraries' schema tests, which validate every
//  preset they carry against it.
//

enum ThemeSchemaText {

    static let json = ##"""
    {
      "$schema": "https://json-schema.org/draft/2020-12/schema",
      "$id": "https://github.com/arraypress/swift-document-theme/theme.schema.json",
      "title": "Theme",
      "description": "The look laid over any design: typeface, accent, page, density. One shape for every document in the family; a field a kind of document has no place for is left alone by it. Every key is optional.",
      "type": "object",
      "additionalProperties": false,
      "properties": {
        "typeface": {
          "description": "A bundled family by name, or a family of your own by its files.",
          "oneOf": [
            {
              "type": "string",
              "enum": ["inter", "sans", "sourceSerif", "serif"]
            },
            {
              "type": "object",
              "additionalProperties": false,
              "required": ["name"],
              "properties": {
                "name": { "type": "string", "description": "For diagnostics." },
                "files": {
                  "type": "array",
                  "items": {
                    "type": "object",
                    "additionalProperties": false,
                    "required": ["path"],
                    "properties": {
                      "path": { "type": "string", "description": "A static TrueType file, relative to the file that names it." },
                      "weight": { "type": "integer", "minimum": 100, "maximum": 900, "description": "400 when absent." },
                      "italic": { "type": "boolean", "description": "false when absent." }
                    }
                  }
                },
                "bundled": { "type": ["string", "null"] }
              }
            }
          ]
        },
        "accent": {
          "type": "string",
          "pattern": "^#?([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6})$",
          "description": "Brand colour as hex, such as #1F3A5F."
        },
        "pageSize": {
          "type": "string",
          "enum": ["A4", "A5", "Letter", "Legal"],
          "description": "Matched without regard to case."
        },
        "density": {
          "type": "string",
          "enum": ["relaxed", "normal", "compact"]
        },
        "justified": {
          "type": "boolean",
          "description": "Whether body prose is set flush to both edges."
        },
        "scheme": {
          "type": "string",
          "enum": ["light", "dark"],
          "description": "Résumés, letters and cards."
        },
        "tint": {
          "type": "string",
          "pattern": "^#?([0-9A-Fa-f]{3}|[0-9A-Fa-f]{6})$",
          "description": "Hex; the page painted this. Résumés, letters and cards."
        },
        "logo": {
          "type": "string",
          "description": "A PNG or JPEG for the designs with a place for one, relative to the file that names it. Markdown documents."
        }
      }
    }

    """##
}
