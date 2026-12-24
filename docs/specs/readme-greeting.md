# Add a greeting to the README

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. The README is listed under "Contacts or publishes to people outside the team" in the [SDD policy's cases](../sdd-policy.md#this-projects-cases), and this change decides nothing new there.

## Problem and outcome

Visitors who open the repository on GitHub see a title, a one-line description, the hero recording and a note under it, with no greeting. Success means the README greets them in one short line, and everything else in it stays as it is.

## Decision

Add one greeting line to `README.md`. The wording and the position are open questions 1 and 2. The `<picture>` hero block, its sources, its alt text and the note under it stay byte for byte as they are.

- **ADR:** none. No work beyond this item depends on a line of README text, and it is undone with a one-line edit.
- **Machinery:** none. No script, check, workflow or dependency is added.
- **Living documents:** `README.md` is the only living document that describes what visitors see, and this change updates it. The change adds no lasting rule.

## Examples

- A visitor opens `https://github.com/MicacoLabs/micaco-demo`. The rendered README shows the greeting, and the hero block below it renders as it did before.
- Failure case: an edit that also touches the `<picture>` block, or changes any line other than the greeting, does not meet this specification.

## Out of scope

- Any change to the hero recordings in `docs/media/` or to the `<picture>` block.
- Any other wording change, such as to the title or the one-line description.
- Translations of the greeting.

## Open questions

1. **What does the greeting say?**
   - (a) `Welcome to micaco-demo! 👋`
   - (b) `Hello, and welcome to the micaco-demo repository.`
   - (c) Wording you provide.

   Recommendation: (b). It is plain and has no emoji to render differently across viewers.
2. **Where does it go?**
   - (a) Right after the one-line description `A small demo project for Micaco`, before the hero.
   - (b) After the note under the hero.

   Recommendation: (a), so the greeting is the first thing read after the title.
3. **Should this change also check the hero's light, dark and reduced-motion forms on GitHub?**
   - (a) No: S2 shows the hero block is unchanged byte for byte, which is enough.
   - (b) Yes: add an acceptance scenario that opens the README on GitHub in each of the three forms.

   Recommendation: (a). The greeting does not touch the hero block, and the viewer check is separate work.

## Requirements and constraints

- R1. `README.md` gains one line of text, the greeting chosen in question 1, at the position chosen in question 2, plus at most one blank line, so that a blank line separates it from the text before and after it and Markdown renders it as its own paragraph. The greeting is plain Markdown text, with no heading, link, image or personal data.
- R2. No other line of `README.md` changes, and no other file changes, except this specification.

## Security and safety

The greeting is published to anyone who can see the repository, so R1 keeps links, images and personal data out of it.

## Acceptance scenarios

- S1 (R1). On the work item's branch, `git diff origin/main...HEAD -- README.md` shows one added line with the chosen text, plus at most one added blank line, at the chosen position, and the added line contains no Markdown heading, link or image syntax and no personal data.
- S2 (R2). `git diff --stat origin/main...HEAD` lists only `README.md` and this specification, and no line of the `<picture>` block appears in the diff as added or removed.
- S3 (R1, R2). GitHub's rendering of the branch's README shows the greeting as its own paragraph and the hero recording unchanged.

## Validation approach

The README is not runnable software, so there is no test to write first. S1 and S2 are checked with the `git diff` commands they name, and S3 by opening the branch's README on GitHub. The pull request records the commands, their output and the commit checked, as [the testing principles](../testing.md) ask.

## Sources

- The owner's request: "add a greeting to the README".
- `README.md` at `origin/main` (`3ed4188`).
- [The SDD policy](../sdd-policy.md).
