# Comparison with related tools

This page compares LeaVenTeX with other tools that turn Lean projects into
readable documents. The information about other projects comes from their
repositories as of 26 December 2026.

| Tool | Scope | Approach | Output | Setup |
| --- | --- | --- | --- | --- |
| LeaVenTeX | Declarations in a Lean file | Renders elaborated types automatically | LaTeX | Lean |
| [LeanTeX](https://github.com/kmill/LeanTeX) | Lean expressions | Extensible LaTeX pretty printer, used from Lean | LaTeX | Lean library |
| [Lean blueprint](https://github.com/PatrickMassot/leanblueprint) | Planning and presenting a formalisation | Human-written LaTeX linked to Lean declarations | PDF and web | Python, plasTeX, Graphviz; TeX for PDF |
| [doc-gen4](https://github.com/leanprover/doc-gen4) | API documentation for Lean libraries | Generates pages from a built project | HTML | Lean and Lake |
| [Verso](https://github.com/leanprover/verso) | Books, manuals, websites and papers about Lean | Documents authored in Lean with a Markdown-like syntax | Depends on the genre | Lean |

## LeanTeX

LeanTeX is the closest in purpose. It is a library for pretty printing Lean
expressions as LaTeX, with commands such as
[`#latex`](https://github.com/kmill/LeanTeX/blob/main/LeanTeX/LatexCmd.lean) and
[`#texify`](https://github.com/kmill/LeanTeX/blob/main/LeanTeX/Widget.lean).
New printers can be registered through attributes, and printers for Mathlib are
in [LeanTeX-mathlib](https://github.com/kmill/LeanTeX-mathlib).

LeaVenTeX instead takes a whole source file and produces a LaTeX fragment or
standalone document. Its notation is a fixed table matched by constant name
(see the [rendering reference](rendering.md)); adding notation means editing the
renderer.

## Lean blueprint

In a blueprint, authors write the mathematical text themselves and use macros
such as `\lean` and `\uses` to link it to declarations and build a dependency
graph. LeaVenTeX generates statements from the Lean code and does not produce
explanatory text or dependency graphs.

## doc-gen4 and Verso

doc-gen4 produces HTML API documentation. Verso is an authoring tool for writing
documents about Lean. Both cover different tasks from converting the statements
in a file to LaTeX.

## Limitations of LeaVenTeX

- Constants without a dedicated renderer use a fallback.
- Proofs are not typeset as mathematics; they can only be included as listings.
- Inductive types, structures, instances and classes are not extracted.

See [known gaps](rendering.md#known-gaps-and-limitations) for the full list.