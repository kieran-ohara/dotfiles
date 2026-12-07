---
paths:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.css"
  - "**/*.scss"
---

# Let the stylesheet do layout

Before adding code for a presentation concern — truncating, aligning, fitting,
sizing — read what the stylesheet already does. Alignment, one-line clipping
and digit width are CSS's job (`tabular-nums`, `truncate`, `min-w-0`), and code
layered on top of them re-decides at a width the stylesheet was never asked
about. When rendered output contradicts the source, compile the rule and check
it before editing code.

A component carries no outer margin - it does not know where it is placed.
The container that places it owns the space between its children (`gap`, a
grid's row gap) and any rule drawn between them, as its own padding and
border.
