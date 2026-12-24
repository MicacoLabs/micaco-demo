# Decision records

Write each decision's reasons once, in the smallest place that serves the next reader. An architecture decision record (ADR) is for the few decisions that later work depends on. It is not routine paperwork. Terms are defined in [the glossary](glossary.md).

## Where a decision's reasons go

```mermaid
flowchart TD
    d["A decision"] --> t1{"Does work beyond this item depend on it?"}
    t1 -- no --> local{"Is the change Light or Full SDD?"}
    t1 -- yes --> t2{"Is it hard to undo?"}
    t2 -- no --> local
    t2 -- yes --> t3{"Was a real alternative considered and rejected?"}
    t3 -- no --> local
    t3 -- yes --> adr["An ADR, linked from the spec or pull request"]
    local -- yes --> spec["The specification's Decision section"]
    local -- no --> pr["The pull request description"]
```

- **The pull request description:** the reasons for a No SDD change.
- **The specification:** a decision that matters only to its work item. Its Decision section says whether the decision needs an ADR.
- **An ADR:** a decision that passes all three tests:
  1. **Later work depends on it.** It sets structure, an interface, a dependency or a quality attribute that work beyond this item must follow.
  2. **It is hard to undo.** Reversing it would take a migration, a rewrite or a broken commitment, not a local edit.
  3. **A real alternative was rejected.** Someone considered another option and chose against it. A decision imposed with no choice, such as a company mandate, goes in the specification with a link to the mandate.

If any test fails, the reasons stay in the specification or the pull request.

A choice still listed as an open question needs no ADR yet; write it, as `proposed`, once the choice is made, and the sign-off approves it.

## How ADRs work

- **Format.** ADRs follow [MADR 4.0.0](https://adr.github.io/madr/), using the template below.
- **Location.** `<decisions folder>/NNNN-title-with-dashes.md`, numbered in order. If the project keeps a decision log, each new ADR adds a row to it that links to the ADR.
- **Proposed with its specification.** When a specification's Decision section says a decision needs an ADR, the ADR is written with the specification, as `status: proposed`, and linked from the specification. The specification's sign-off covers it.
- **Accepted after sign-off.** After the sign-off, the ADR's `status` becomes `accepted` and its More Information section gains one line, `Sign-off: <comment URL>, covering commit <SHA>`, for that sign-off. Both changes are made together; either alone is a change to a signed file. An assistant never accepts an ADR without the owner's decision. Outside SDD, More Information links that decision instead: a comment or a merged pull request. An ADR is not an approval: the SDD sign-off comment remains the only approval for SDD work.
- **Dates.** Unlike MADR, `date` is when the ADR was written, and acceptance does not change it.
- **A defect before merge.** Until its pull request merges, a defect in an accepted ADR is fixed in a new sign-off round: the ADR goes back to `proposed`, without its `Sign-off:` line, is fixed, and is accepted again after the new sign-off.
- **Changing a decision.** Once its pull request has merged, an ADR is edited only for an editorial fix: a reviewed pull request may, without a new sign-off, fix a typo in it, or repair a link so it points to the same content at its new address or, where none exists, replace the link with plain text naming its target. The pull request names each old and new target. A change to the front matter, a `Sign-off:` line or what any section means is not editorial. The decision and its reasons are only ever superseded: a new specification links a new ADR and the old one, whose `status` becomes `superseded by ADR-NNNN`, so one sign-off covers both. The new ADR names the old one in More Information.
- **Past decisions.** Write an ADR for an earlier decision only when its reasons are hard to recover and still matter. Give the original decision date in More Information, separately from `date`.

## Template

Copy this into a new file, keep every section, and keep it to one page.

```markdown
---
status: proposed | rejected | accepted | deprecated | superseded by ADR-NNNN
date: YYYY-MM-DD when the ADR was written
decision-makers: everyone who took the decision
---

# <Short title of the problem and the chosen solution>

## Context and Problem Statement

<The problem and the forces that shaped the choice, in two or three sentences, with links to evidence.>

## Decision Drivers

* <A force or concern the decision must answer>

## Considered Options

* <Title of option 1>
* <Title of option 2>

## Decision Outcome

Chosen option: "<title of option 1>", because <justification>.

### Consequences

* Good, because <positive consequence>
* Bad, because <negative consequence>

### Confirmation

<The review or check that confirms the implementation follows this decision.>

## Pros and Cons of the Options

### <Title of option 1>

* Good, because <argument>
* Bad, because <argument>

### <Title of option 2>

* Good, because <argument>
* Bad, because <argument>

## More Information

<Related decisions, and when to revisit this one. Once accepted, the `Sign-off:` line.>
```

This follows [MADR 4.0.0](https://adr.github.io/madr/), which builds on [Nygard's ADRs](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions).
