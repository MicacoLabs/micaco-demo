# Spec-Driven Development Workflow Policy

Terms are defined in [the glossary](glossary.md).

## When SDD applies

Choose the tier by what a change can affect, never by what kind of change it is: *if it is wrong, who or what is harmed, and how hard is it to undo?*

| Trigger | Covers |
|---|---|
| Changes who can do or see what | permissions, access rules, credentials and secrets, isolation boundaries |
| Puts data at risk | personal or confidential data, the integrity of stored data, data that cannot be restored |
| Contacts or publishes to people outside the team | messages to users, customers or third parties; releases; published output. A change to what an existing product shows them is a change to behavior, not this trigger |
| Costs money or consumes limited resources | paid services, quotas, infrastructure spend |
| Breaks a commitment others rely on | interfaces, contracts, data formats, legal or regulatory obligations |
| Changes behavior stakeholders must agree on | rules or outcomes that someone outside engineering decides |
| Is hard to undo | migrations, deletions, irreversible releases |

| Tier | When | What is required |
|---|---|---|
| Full SDD | The change first has a trigger's effect, or decides something a trigger covers: a new or changed rule, permission, boundary or commitment, something hard to undo, or an outcome stakeholders must agree on. | `overview.md` and `spec.md`, sign-off, and the four commands. Each draft is reviewed until a pass finds nothing clearly wrong, or two passes have run. |
| Light SDD | Any other change to behavior, or a change in a trigger's area that decides nothing new there. | One short specification file, sign-off, and the four commands. Each draft gets one review pass, after which the assistant re-reads each fix it applied. |
| No SDD | No change to behavior and no trigger's effect, or a fix. | A reviewed PR with tests. Its Tier section names the triggers that could plausibly apply and why none does, or, for a fix, the sentence it follows and the test that fails before it. One line is enough when none could. |

A configuration change to what a build trusts is Full SDD unless it is a fix; a refactor of a permission check is at least Light SDD.

**Fixes.** A fix is No SDD, even in a trigger's area, when its PR names the approved specification or policy sentence the behavior should already follow, adds a test that fails before the fix and passes after it, and changes nothing else. A change that also allows anything that sentence does not, settles what an unclear sentence means, is hard to undo, or breaks a commitment others rely on is not a fix, and takes its tier as usual.

<!-- x-release-please-start-version -->
Examples: [Choosing the tier](https://github.com/MicacoLabs/micaco/blob/v0.1.0/docs/guides/sdd-flow.md#choosing-the-tier).
<!-- x-release-please-end -->

- **Who decides.** The PR author states the tier; the owner or a reviewer may raise it. When unsure which tier applies, choose the higher; when the solution is unclear or the people affected disagree, go one tier up. Uncertainty never lowers a tier. A reviewer confirms No SDD by merging, or raises it.
- **Moving up.** When the work shows it needs a higher tier than the one stated, stop implementing, state the new tier in the PR, and write that tier's specification and get its sign-off before continuing. Work already done stays on the branch, unmerged until then. A work item never moves down after approval, and a material change to approved requirements needs a new sign-off, whatever the change's own tier.
- **The urgent path.** When waiting for a specification would cause harm, such as an outage, an exposed secret or data loss, a person may merge a fix first, saying in the PR that it is urgent and naming the harm. The specification it would have needed is signed within two working days. If it is late or refused, the owner decides how to correct the change; a revert is never required when it would reopen the harm. An assistant may propose this path; only a person can take it.
- **Research.** Research memos and analyses need SDD only when explicitly asked for.

Follow the [testing principles](testing.md) and [secure development principles](secure-development.md); before sign-off, the specification's validation approach shows how each acceptance scenario and safety boundary is demonstrated, with material validation and security decisions resolved.

## This project's cases

Where the triggers' effects occur in this project. It adds no trigger. Replace the example rows with this project's own.

| Where | Trigger |
|---|---|
| This demo's README and docs, published on GitHub | Contacts or publishes to people outside the team |

**Standard changes** are recurring changes the owner pre-approves as No SDD, each with its conditions, either directly or after that kind of change has passed several times as No SDD without a missed effect; the decision or evidence is recorded here. A standard change's PR names its entry and shows that each condition holds. A change that meets a trigger in any way its entry does not allow, or fails a condition, takes its tier as usual. There are none yet.

## Specification files

Specifications live in `docs/specs/`, the `<specs folder>`, unless the project names another. A Full SDD work item has a folder, `<specs folder>/<work-item-id>/`, with two files:

| File | Readers | Contents | Size |
|---|---|---|---|
| `overview.md` | Everyone, including business colleagues | The problem, the decision and why, worked examples, what is out of scope, and open questions. | About 400 words |
| `spec.md` | Engineers | Requirements, interfaces, data, security and safety rules, acceptance scenarios, and the validation approach. | About 600 words |

Decisions and their reasons belong in `overview.md`. Rewrite each file in place, without history or narrative.

**The plan and the evidence** go in the pull request description for every tier, never in the specification's files: the plan, written after sign-off, is a checklist of ordered tasks, the check for each, and progress; the evidence is the commands run, their results and each criterion's verification.

A Light SDD work item is one file, `<specs folder>/<work-item-id>.md`, with the sections of `overview.md` and `spec.md`. Where the skills name `overview.md` and `spec.md`, they mean its sections.

**The branch.** Each work item has its own branch, `<type>/<work-item-id>`, where `<type>` is the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) type its pull request's title uses. After the slash, the name uses only lowercase letters, digits and hyphens. If the title's type changes, the branch keeps its name.

## Living documents

A living document states what is true now, such as this policy, the testing principles or the README, unlike a specification, which records one change, or an ADR, which records why.

- **Nothing points into a specification.** Code and living documents state the behavior, or link the living document or ADR that holds the rule, never a specification's path or its requirement or scenario numbers; `/micaco:build` checks each line the pull request adds or changes. An ADR may cite the specification that prompted it.
- **One-off checklists go in issues or the pull request description,** so a living document holds only what stays true.
- **Each lasting rule lands with its change.** A lasting rule is one later work must follow that no failing test or check would catch if it were broken. The Decision section names the living document or ADR that will state each one, and each living document that describes behavior the change alters; the same pull request updates them. The review checks the names before sign-off; `/micaco:build` checks the named files and searches for the names the diff removes or renames.

A later work item that changes an earlier specification's requirement updates those living documents and says so in its Decision; its own sign-off is the amendment's, and the earlier specification is not edited.

## Writing rules

For every file the SDD commands write:

- **Short but complete.** What a reader needs to decide, build or check the work, and nothing else. The review reports a file over its size as a finding, which the command fixes or the pull request explains.
- **Each fact once.** `overview.md` says what and why, `spec.md` adds what an engineer also needs and links the overview instead of repeating it, the plan says how.
- **Plain language.** Full sentences a non-specialist can follow. Each term particular to this project is defined once, in the glossary, which each document links once, near its top. Standard terms are left to their own documentation. Use identifiers only where another document refers to them. Refer to a decision, rule or document by a descriptive name, or a link whose text is that name, never by an internal code.
- **Machinery earns its place.** Machinery is the code, scripts, workflows, configuration, dependencies, checks and tests a work item adds or changes. For each new script, workflow, dependency or check (a CI job, hook or gate, not a test), the Decision section names the tool considered and why it does not cover the need. All machinery meets these tests:
  - **Reuse before build.** Use a mature, widely adopted tool, library or platform feature when it covers the need and costs less overall than building, and do what well-known projects do, stating each deviation and its reason. Count each dependency as a cost: code to run and update, and attack surface where it can reach a credential.
  - **Each control names what it stops.** Next to each safeguard, permission, condition or check the specification adds or changes, its Decision section names the mistake or attack it stops. One that only repeats another in every case goes; a second layer kept because the first can be bypassed says so. Code, options and features nothing uses go too.
  - **Automate.** A manual step stays only when it is a deliberate human decision or no tool can do it.
- **Implementation details belong in the plan**, unless they are constraints people must approve.
- **Reviewed adversarially.** The commands that write the specification have it reviewed adversarially, as often as the tier table says, before committing. A review returns findings of substance: contradictions, claims the sources do not support, requirements without scenarios and rules that could be evaded. It changes no file and leaves style alone unless the text misleads; the command that called it fixes what is clearly wrong and asks about the rest.

## Human approval

The owner signs a specification with this exact comment, in the pull request that changes the specification:

```
SDD_SIGNOFF: approved
```

- **It is authoritative.** No status field, assistant or check replaces it. Planning and implementation wait while it is missing, unclear or stale. The owner's answers and sign-off count only from the owner's own comments: a comment that starts with `🙊 Posted by Micaco Assistant` never counts. An answer counts only from a pull request comment posted after the questions by an owner of the specification's files in `CODEOWNERS`.
- **What it covers.** Sign-off covers the specification's files and the [ADRs](decision-records.md) and glossary they link. After sign-off, an ADR may only be accepted and the glossary may only gain entries. The sign-off checker compares only the specification's files, so the owner checks before merging that the linked ADRs and glossary changed only so, and that each linked ADR's acceptance line names a sign-off by one of the ADR's own owners.
- **What the owner signs stays put.** Sign-off is requested once the specification is complete, naming the commit to sign. After that, the covered files change only when the owner asks or a review shows one is wrong. A change to a covered file after the request, or after sign-off, starts a new round: a new request and a new sign-off comment. No request is edited: each round posts a new one. A sign-off comment is never edited; an edited one does not count.
- **A reviewed request comes first.** A sign-off counts only after an unedited request, posted directly by the PR author or a file's owner, ending with a [review stamp](glossary.md#review-stamp) that matches the signed text.
- **The checker.** `/micaco:build` verifies it with the sign-off checker before it builds and again before it marks the pull request ready. It checks facts: the exact text, an owner's account from `CODEOWNERS`, no edits, and no change to the specification's files since the last push before the comment. It cannot prove a person typed the comment. A merged pull request keeps the evidence recorded then.

## The commands

`/micaco:spec` drafts the specification, has it reviewed, opens a Draft PR and posts the open questions, or, with none, requests sign-off. `/micaco:answer` applies the owner's answers, then posts new questions, or checks the specification is complete and requests sign-off. Both stop after posting. `/micaco:build`, after a verified sign-off, plans, implements test-first, verifies and marks the PR ready, stopping there or on a blocker; it never merges. `/micaco:merge` watches the PR until its checks and reviewers are done and merges it when every condition holds, stopping when merged or blocked. Running it is the owner's request to merge.

Open questions are posted on the PR, and the owner answers them in a later comment. Decisions and requirements live only in the specification's files, never only in a comment.

Each command runs to its end and stops early only where the owner must act or a check fails. A blocker in `/micaco:build` that needs the owner is posted as a question. When the owner says to go on without naming a command, the assistant runs `/micaco:answer` if answers follow the last questions and `/micaco:build` if a sign-off follows the request, never `/micaco:merge`.
