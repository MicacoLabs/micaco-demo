# Testing principles

Apply these whenever runnable software is implemented or changed, whatever the workflow: read them before implementing and apply them throughout. Tests exist to catch regressions and show the behavior works. Follow [Shift-Left](https://sei.cmu.edu/blog/four-types-of-shift-left-testing/): the people who write the code write its tests, before or with each slice ([DORA](https://dora.dev/capabilities/test-automation/)), and run them locally and in CI on every change; later testing still happens. Scale the effort to the change's behavior, risks and scope.

## Before and during the change

- Define observable acceptance scenarios, and how to verify them, before implementation; resolve material validation decisions early.
- For new or corrected behavior, show the test fails for the expected reason first. Reuse valid coverage for unchanged behavior; add no artificial failures. Turn defects into regression tests where practical.
- Use controlled dependencies for reproducible tests, and check the real integration boundaries too; a passing substitute does not prove them.

## What a test is worth

- **Behavior, not structure.** Test through public interfaces, asserting outputs, actions and state; a test should change only when requirements do ([SWE 12](https://abseil.io/resources/swe-book/html/ch12.html)). Assert no wording or internal structure unless it is the contract ([change-detector tests](https://testing.googleblog.com/2015/01/testing-on-toilet-change-detector-tests.html)).
- **The cheapest level that catches it,** keeping few end-to-end tests ([test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html), [test shapes](https://martinfowler.com/articles/2021-test-shapes.html)).
- **Every test earns its place.** Delete or merge repeats; add a case only for a distinct behavior ([test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html), [DORA](https://dora.dev/capabilities/test-automation/)).
- **Mutation testing, selectively,** on changed code or high-risk modules ([mutation testing at scale](https://arxiv.org/abs/2102.11378)).

## A fast, trusted suite

- The project sets a time budget for pull request tests; run only the affected tests, fast ones first ([DORA](https://dora.dev/capabilities/test-automation/), [SWE 23](https://abseil.io/resources/swe-book/html/ch23.html)). A safety rule's test stays even if it alone breaks the budget.
- A flaky test is a bug: take it out of the blocking path and fix its cause, rather than retrying ([SWE 11](https://abseil.io/resources/swe-book/html/ch11.html), [SWE 23](https://abseil.io/resources/swe-book/html/ch23.html)).
- Record the checked revision, commands or evaluation configuration, results and limitations.

## Model behavior

Evaluate it with the real model over several representative, graded runs, including failure and adversarial cases; state proportionate repetitions, expectations and cost, call, token or time limits in the work item's validation approach first, and ask when missing limits matter ([evals for agents](https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents)). Run evaluations explicitly, and again when changes invalidate their evidence. Test the code around the model deterministically, and keep deterministic checks free of model credentials. Verify safety boundaries independently of the model's statements, and enforce permissions and critical actions deterministically at the access or execution boundary.

Choose tools and checks for the work item; no fixed test ratios, coverage percentages or frameworks are prescribed.

## Pull request budget

The pytest step on each pull request must finish in under one minute.
