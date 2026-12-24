# Add a greeting to the README

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. The README is listed under "Contacts or publishes to people outside the team" in the [SDD policy's cases](../sdd-policy.md#this-projects-cases), and this change decides nothing new there.

## Problem and outcome

Visitors who open the repository on GitHub see a title, a one-line description, the hero recording and a note under it, with no greeting. Success means the README greets them in one short line, and everything else in it stays as it is.

## Decision

Add one greeting line to `README.md`. The `<picture>` hero block, its sources, its alt text and the note under it stay byte for byte as they are. The owner chose each recommended option in [their answer](https://github.com/MicacoLabs/micaco-demo/pull/1#issuecomment-8039714342):

- **Wording:** `Hello, and welcome to the micaco-demo repository.` It is plain and has no emoji to render differently across viewers.
- **Position:** right after the one-line description `A small demo project for Micaco`, before the hero, so the greeting is the first thing read after the title.
- **No viewer check of the hero:** S2 shows the hero block is unchanged byte for byte, which is enough. The viewer check is separate work.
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

None.

## Requirements and constraints

- R1. `README.md` gains one line of text, `Hello, and welcome to the micaco-demo repository.`, right after the line `A small demo project for Micaco`, plus one blank line between it and that line, so that a blank line separates it from the text before and after it and Markdown renders it as its own paragraph. The greeting is plain Markdown text, with no heading, link, image or personal data.
- R2. No other line of `README.md` changes, and no other file changes, except this specification.

## Security and safety

The greeting is published to anyone who can see the repository, so R1 keeps links, images and personal data out of it.

## Acceptance scenarios

- S1 (R1). On the work item's branch, `git diff origin/main...HEAD -- README.md` shows one added line with the greeting's exact text, plus one added blank line, between `A small demo project for Micaco` and the existing blank line before the `<picture>` block, and the added line contains no Markdown heading, link or image syntax and no personal data.
- S2 (R2). `git diff --stat origin/main...HEAD` lists only `README.md` and this specification, and no line of the `<picture>` block appears in the diff as added or removed.
- S3 (R1). GitHub's rendering of the branch's README, from `gh api /markdown -f mode=gfm -f text="$(git show HEAD:README.md)"`, has the greeting as its own `<p>`, after the description's `<p>` and before the `<picture>`.

## Validation approach

The README is not runnable software, so there is no test to write first. Each scenario is checked with the command it names. The pull request records the commands, their output and the commit checked, as [the testing principles](../testing.md) ask.

## Sources

- The owner's request: "add a greeting to the README".
- [The owner's answers](https://github.com/MicacoLabs/micaco-demo/pull/1#issuecomment-8039714342) to the questions on pull request 1.
- `README.md` at `origin/main` (`3ed4188`).
- [The SDD policy](../sdd-policy.md).
