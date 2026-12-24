# Glossary

Terms particular to this project, each defined once. Standard terms are left to their own documentation. Each document the SDD commands write links this glossary once, near its top.

Each entry is a `##` heading naming the term, followed by its definition, up to the next `##` heading. What a sign-off allows here is in the SDD policy's [Human approval](sdd-policy.md#human-approval). Replace the example entries with this project's own terms.

## ADR

*Example:* An architecture decision record: a short file that records one decision later work depends on, the options considered and why one was chosen. See [decision records](decision-records.md).

## SDD commands

*Example:* The four commands of a work item: `/micaco:spec` drafts the specification and posts its questions, `/micaco:answer` applies the owner's answers and requests sign-off, `/micaco:build` plans, implements, verifies and marks the pull request ready after a verified sign-off, and `/micaco:merge` merges it when the owner asks.

## Review record

*Example:* What `/micaco:spec` and `/micaco:answer` write after the specification review, its fixes and the completeness corrections, in the checkout's Git folder, never committed: the specification's files and the files they link, as Git blob ids, a digest of the specification's files, the passes run, the findings neither fixed nor asked about, and the reviewer's model and effort as the assistant reports them.

## Review stamp

*Example:* The last line of a sign-off request, from the [review record](#review-record): "Reviewed: 2 passes, 0 open findings, at `<digest>`, by `<model>` at `<effort>` effort (as reported by the assistant)". A sign-off counts only after a stamp whose digest matches the signed text.

## Sign-off

*Example:* The owner's pull request comment `SDD_SIGNOFF: approved`. It approves each file the specification covers as it was when the owner signed.
