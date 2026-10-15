# swift-document-theme

The theme every document in the family is dressed in — typeface, accent, page size,
density, justification, and for résumés a scheme and a tint, for Markdown documents a
logo — with the bundled fonts, the fill-in reading rules the libraries' hand-written
JSON is decoded by, and `--var` for setting one field by name. One shape, so one
`brand.json` dresses a report from
[swift-markdown-pdf](https://github.com/arraypress/swift-markdown-pdf) and a CV from
[swift-resume-pdf](https://github.com/arraypress/swift-resume-pdf).

```swift
.package(url: "https://github.com/arraypress/swift-document-theme.git", from: "0.1.0")
```

macOS 14 / iOS 17, Swift 6.2 tools. Depends on
[swift-text-pdf](https://github.com/arraypress/swift-text-pdf) (page sizes, colours, the
font loader) and [swift-recipe-kit](https://github.com/arraypress/swift-recipe-kit)
(strict reading) — both Foundation only. Built for the iOS simulator too.

## What is in it

| Part | What it does |
| --- | --- |
| `Theme` | The shape: `typeface`, `accent`, `pageSize`, `density`, `justified`, `scheme`, `tint`, `logo` |
| `Typeface` | A bundled family (`inter`, `sourceSerif`) or files of your own; JSON is the name, or `{"name", "files": [{"path", "weight", "italic"}]}` |
| `Typography` | Loads a family (fresh each call — a font subsets itself to what one document drew) and JetBrains Mono |
| `Density`, `Scheme` | The choices; what each does to a page is the library's that draws it |
| `ThemeVars` | `--var name=value`: one field by name, each tool saying which it reads |
| `ThemeSchema` | The theme as JSON Schema, draft 2020-12 |
| `Decoding` + container helpers | `value(_:or:)`, `maybe`, `choice` (any case, refused with the choices), `shorthand`, `DecodingError.noSuch`, and `Decoding.describe` — the fill-in rules every library in the family reads its JSON by |

## Reading a theme

```swift
let theme = try Theme(contentsOf: url)                 // strict; paths from the file's folder
let laid = try preset.overlaid(with: ["accent": "#7A4A2B"])   // a document's block over a preset
```

Every key is optional — `{}` is the plain theme, and an absent `typeface` means *no
preference*, so the design's own face is used. Names match without regard to case
(`"letter"`, `"Compact"`). Reading is strict: a key a theme does not have is refused with
the one it meant (`acent is not a theme field — did you mean accent?`), a colour that is
not hex is refused rather than rendered black, and a page size, density or scheme that is
not one lists the ones that are.

A field a kind of document has no place for is left alone by it: a résumé has no logo
slot, and a Markdown document is always light, so `scheme` and `tint` do nothing there.
That is what lets one file dress both.

## `--var`

```swift
let theme = try ThemeVars.applied(["accent": "#1F3A5F", "page-size": "letter"], to: preset,
                                  reads: [.accent, .typeface, .density, .pageSize, .justified, .logo],
                                  folder: workingDirectory)
```

| Var | Takes |
| --- | --- |
| `accent`, `tint` | a hex colour, like `#1F3A5F` |
| `typeface` | `inter`, `sourceSerif` (or `sans`, `serif`), or static `.ttf` files: regular, then medium, semibold, bold, italic, comma-separated |
| `density` | `relaxed`, `normal`, `compact` |
| `page-size` | `a4`, `a5`, `letter`, `legal` |
| `justified` | `true` or `false` |
| `scheme` | `light`, `dark` |
| `logo` | a PNG or JPEG |

A name the tool does not read is refused with "did you mean"; an empty value restores
the default. Files must be there, relative to `folder`. `ThemeVars.movedPaths` re-roots
the files in a set of vars for a recipe saved somewhere else.

## Fonts

Inter, Source Serif 4 and JetBrains Mono, static instances under the SIL Open Font
Licence 1.1 (the licences are in `Resources/Fonts`). They are this package's one resource
bundle; a tool shipped through Homebrew finds it through the tap's exec wrapper.

## Tests

`swift test`: 16 tests, no network.

## Licence

MIT.
