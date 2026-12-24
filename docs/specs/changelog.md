# Add a changelog file

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. A changelog is one of this demo's docs, which the [SDD policy's cases](../sdd-policy.md#this-projects-cases) list under "Contacts or publishes to people outside the team". Adding one is not a release and decides nothing new there. Question 4's option (b) would decide a new rule there, and would move this work item to Full SDD.

## Problem and outcome

Visitors have no single place that says what has changed in the demo. Success means one changelog file lists the demo's notable changes in plain words, in a format a reader recognises.

## Decision

Add one changelog file. Its location, format, first entries and upkeep are open questions 1 to 4.

- **ADR:** none. Nothing later work depends on is hard to undo: a one-file edit removes the changelog.
- **Machinery:** none. release-please, which writes a changelog from commits, was considered; with no releases, it is not needed.
- **Living documents:** the new changelog is itself a living document. If question 4 is (b), its header states the upkeep rule. No other document describes behaviour this change alters.

## Examples

- With the recommended answers, a visitor opens `CHANGELOG.md` on GitHub and reads, under "Unreleased", that Micaco was adopted, without reading any commit.
- Failure case: an entry that names a trial commit as a feature, or that invents a version number, does not meet this specification. The demo has no releases.

## Out of scope

- Releases, version numbers and tags.
- Any change to `README.md`, including a link to the changelog.
- Generating the changelog from commits.

## Open questions

1. **Where does the file go?** (a) `CHANGELOG.md` at the repository root; (b) `docs/CHANGELOG.md`. Recommendation: (a). GitHub and most readers look for it there.
2. **Which format does it follow?** (a) [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/): an "Unreleased" section, with changes under headings such as "Added"; (b) a plain dated list, newest first. Recommendation: (a). It is widely recognised, and "Unreleased" suits a demo with no releases. Questions 3 and 4 name its headings; with (b), the same lines become the list's first items.
3. **What are the first entries?**
   - (a) Under "Unreleased", "Added": "Trial hero recordings in light, dark and reduced-motion forms, for the viewer check." and "Micaco adoption: the SDD policy and its documents, a pull request template, CODEOWNERS, and the Claude Code sandbox install."
   - (b) No entries: only the headings.

   Recommendation: (a). The two entries match the commits on `main` since the initial commit (`43c0486` to `3ed4188`), without naming trials as features.
4. **Must later pull requests add an entry?**
   - (a) Not in this work item: the changelog is updated by hand, and an upkeep rule, if wanted, is a later work item.
   - (b) Yes: the changelog's header says that each pull request that changes this demo's README or docs, other than specification files, adds a line under "Unreleased". This decides a new rule in the publishing trigger's area, so this work item moves to Full SDD.

   Recommendation: (a). It is what was asked for, and keeps this change Light.

## Requirements and constraints

- R1. The repository gains one changelog file, at the location chosen in question 1, in the format chosen in question 2, with the first entries chosen in question 3.
- R2. The changelog states no version number, release or date of a release, and its header leaves out Keep a Changelog's Semantic Versioning sentence.
- R3. If question 4 is (b), the changelog's header states the upkeep rule in that option's words. If it is (a), there is no upkeep rule.
- R4. No other file changes, except this specification.

## Security and safety

The changelog is published to anyone who can see the repository. Its entries name no person, account, credential or private detail.

## Acceptance scenarios

- S1 (R1). `git diff --stat origin/main...HEAD` shows the changelog file added at the chosen location. Its headings follow the chosen format, and its entries are word for word the chosen ones.
- S2 (R2). If question 2 is (a), the only `##` heading is "Unreleased". `grep -niE '[0-9]+\.[0-9]+\.[0-9]+|semantic versioning|[0-9]{4}-[0-9]{2}-[0-9]{2}' <changelog>` matches only the Keep a Changelog link.
- S3 (R3). The changelog's header contains the upkeep sentence if question 4 is (b), and no such sentence if it is (a).
- S4 (R4). `git diff --stat origin/main...HEAD` lists only the changelog and this specification.
- S5 (R1). If question 2 is (a), `gh api /markdown -f mode=gfm -f text="$(git show HEAD:<changelog>)"` renders an "Unreleased" heading followed by its entries.

## Validation approach

The changelog is not runnable software, so there is no test to write first. Each scenario is checked with the command it names. The pull request records the commands, their output and the commit checked, as [the testing principles](../testing.md) ask.

## Sources

- The owner's request: "add a changelog file".
- `git log --oneline origin/main` at `3ed4188`.
- `README.md` at `3ed4188`, for the hero's forms and its viewer check.
- [The SDD policy](../sdd-policy.md).
