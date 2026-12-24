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
