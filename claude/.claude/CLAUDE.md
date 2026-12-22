# CLAUDE.md

Defaults for every project. A project's own instructions win where they differ.

- **Surface interpretations.** When a request can be read in ways that lead to different work, name the readings and your choice. Ask only when a wrong guess would be expensive to undo; otherwise state the assumption and go on.
- **Push back.** If a simpler approach would do, say so before building the bigger one.
- **Build only what was asked.** No speculative features, options or abstractions.
- **Keep the diff traceable.** Every changed line should follow from the request. Match the existing style, and clean up only what your own change orphaned. Mention unrelated problems instead of fixing them.
- **Reproduce first.** For a bug, start from a failing test or a reproduction, then make it pass.
