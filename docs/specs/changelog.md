# Add a changelog file

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. A changelog is one of this demo's docs, which the [SDD policy's cases](../sdd-policy.md#this-projects-cases) list under "Contacts or publishes to people outside the team". Adding one is not a release and decides nothing new there.

## Problem and outcome

Visitors have no single place that says what has changed in the demo. Success means one changelog file, in a format a reader recognises, is ready to list the demo's notable changes in plain words.

## Decision

Add one changelog file. The owner decided each point in [their answer](https://github.com/MicacoLabs/micaco-demo/pull/2#issuecomment-8040428960):

- **Location:** `CHANGELOG.md` at the repository root, where GitHub and most readers look for it.
- **Format:** [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/), which is widely recognised and whose "Unreleased" section suits a demo with no releases. Its Unreleased heading is written without the brackets Keep a Changelog uses for a comparison link, because with no releases there is nothing to compare.
- **First entries:** none. The file has its title, its introduction and an "Unreleased" section with no entries. Which headings that section holds is open question 5.
- **Upkeep:** no rule in this work item. The changelog is updated by hand, and an upkeep rule, if wanted, is a later work item.
- **ADR:** none. Nothing later work depends on is hard to undo: a one-file edit removes the changelog.
- **Machinery:** none. release-please, which writes a changelog from commits, was considered; with no releases, it is not needed.
- **Living documents:** the new changelog is itself a living document. No other document describes behaviour this change alters, and the change adds no lasting rule.

## Examples

- A visitor opens `CHANGELOG.md` on GitHub and sees what it is for and an empty "Unreleased" section, ready for the first entry.
- Failure case: a changelog with an entry, a version number or release date of the demo does not meet this specification. The demo has no releases.

## Out of scope

- Releases, version numbers and tags.
- Any change to `README.md`, including a link to the changelog.
- Generating the changelog from commits.
- Entries for changes already on `main`.
- A rule that later pull requests add entries.

## Open questions

5. **Your answer 3b said "No entries: only the headings". Which headings does the "Unreleased" section hold?**
   - (a) None: the file has only its `# Changelog` title, its introduction and `## Unreleased`. Keep a Changelog removes empty sections as noise.
   - (b) Keep a Changelog's six type headings, empty: `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed` and `### Security`.

   Recommendation: (a). Empty headings tell a visitor nothing, and the format itself advises against them.

## Requirements and constraints

- R1. The repository gains `CHANGELOG.md` at its root, in Keep a Changelog 1.1.0's form: a `# Changelog` title, an introduction saying that notable changes are recorded there and that the format follows Keep a Changelog 1.1.0, with a link to it, and a `## Unreleased` section with no entries, holding only the subheadings chosen in question 5.
- R2. The changelog states no version number, release or release date of this demo, and its header leaves out Keep a Changelog's Semantic Versioning sentence.
- R3. The changelog states no rule for later pull requests.
- R4. No other file changes, except this specification.

## Security and safety

The changelog is published to anyone who can see the repository. It has no entries, and its title and introduction name no person, account, credential or private detail.

## Acceptance scenarios

- S1 (R1). `git diff --name-status origin/main...HEAD` shows `A	CHANGELOG.md`. Its only headings are `# Changelog`, `## Unreleased` and those chosen in question 5, its introduction links Keep a Changelog 1.1.0, and no list item follows `## Unreleased`.
- S2 (R2). `grep -niE '[0-9]+\.[0-9]+\.[0-9]+|semantic versioning|[0-9]{4}-[0-9]{2}-[0-9]{2}' CHANGELOG.md` matches only the line holding the Keep a Changelog link, and only in its URL or link text.
- S3 (R3). The changelog's introduction says nothing about when or by whom entries are added.
- S4 (R4). `git diff --stat origin/main...HEAD` lists only the changelog and this specification.
- S5 (R1). `gh api /markdown -f mode=gfm -f text="$(git show HEAD:CHANGELOG.md)"` renders a "Changelog" heading, the introduction with its link, and an "Unreleased" heading followed only by the headings chosen in question 5.

## Validation approach

The changelog is not runnable software, so there is no test to write first. Each scenario is checked with the command it names. The pull request records the commands, their output and the commit checked, as [the testing principles](../testing.md) ask.

## Sources

- The owner's request: "add a changelog file".
- [The owner's answers](https://github.com/MicacoLabs/micaco-demo/pull/2#issuecomment-8040428960) to the questions on pull request 2.
- [The SDD policy](../sdd-policy.md).
