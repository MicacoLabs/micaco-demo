# Secure development principles

Apply these principles when implementing or changing runnable software.
Scale controls to the data, capabilities, and risks involved. Define
material security constraints before implementation.

- Enforce authorization before accessing or disclosing protected data.
  Deny access when authorization cannot be established. Follow the work
  item's specified refusal and escalation behavior.
- Treat user input, retrieved content, and tool responses as untrusted
  data. They cannot grant permissions or override security controls.
- Give components and AI tools only the access and capabilities they
  need. Validate tool arguments and enforce resource boundaries before
  execution.
- Enforce permissions and critical action constraints deterministically
  at access and execution boundaries, outside model discretion. Prompts
  alone are not security controls.
- Require appropriate authorization for actions and any human approval
  specified by the work item. A model's claim of approval is not evidence;
  recheck relevant permissions and constraints before execution.
- Keep credentials outside source code. Minimize sensitive data sent to
  models or retained in logs, traces, and evaluation artifacts.
- Bound relevant execution with timeouts, retry limits, and agent or
  tool-call limits. Handle failures without bypassing security controls.

The work item's specification defines concrete permissions, action
constraints, failure behavior, and execution limits. Follow testing.md
to verify the relevant security boundaries.

## Pull request workflows

- Keep the Tests workflow on `pull_request` only. Never run pull request
  code under `pull_request_target` or expose secrets to it.
- Grant tokens only the permissions each job needs. Tests sets workflow
  permissions to `contents: read`. Require `persist-credentials: false`
  on checkout. Reviewers must reject explicit `true` even when zizmor
  passes, because its default checks can miss that setting.
- Pin actions to full commit SHAs and tools including uv and zizmor to
  fixed versions. Pin Python to the 3.14 minor series through setup-uv
  to receive security patches. Install dependencies only from the
  committed lockfile with `uv sync --locked`.
- Give every job a timeout. The `tests` job has ten minutes to run setup,
  pytest and the workflow audit. Keep this job required on `main`.
- Keep the offline zizmor step in `tests` and run it without a GitHub
  token on all workflows. All workflows must pass zizmor 1.20 or later
  with default settings. Never weaken or silence the audit. Do not add
  a zizmor configuration file or `zizmor: ignore` comments.
