# ADR-0006: Tools detect vulnerable dependencies; an agent triages; people decide

- **Status:** Proposed
- **Date:** YYYY-MM-DD
- **Deciders:** <names>

## Context

Most code in a modern project comes from third-party packages, and new vulnerabilities in them are
published daily as CVEs (Common Vulnerabilities and Exposures). An AI model can't track them alone,
because its knowledge stops at its training date. At the same time, AI-generated code introduces its
own risks—hardcoded secrets, missing authorization checks, injection flaws, and prompt injection
from untrusted inputs—and GitHub's built-in secret scanning and dependency review require paid plans
on private repositories, where many new projects start.

## Decision

Detection comes from tools that read live databases and scan commits for secrets. Agents apply
secure-coding guardrails, explain findings, and draft fixes. A person decides.

- **Dependabot alerts and security updates** are turned on in the repo settings.
  [`.github/dependabot.yml`](../../.github/dependabot.yml) keeps GitHub Actions up to date from day
  one and has a commented block for the repo's package manager. Its commit prefix is `chore(deps)`.
- **[Dependency review](../../.github/workflows/dependency-review.yml)** runs on every PR and fails one
  that adds a dependency with a known vulnerability. It is a required check on `main` wherever branch
  protection is available (ADR-0007).
- **[OSV-Scanner](../../.github/workflows/osv-scanner.yml)** scans lockfiles on PRs, on pushes to
  `main`, and weekly, so CVEs published after a merge are still caught. It skips cleanly until the
  repo has a lockfile.
- **[CI secret scanning](../../.github/workflows/secret-scanning.yml)** runs TruffleHog OSS on every
  PR and push to `main`, catching leaked credentials on **both public and private repos** without
  requiring a paid GitHub plan. GitHub's native secret scanning with push protection is also turned
  on wherever available.
- **`.env.example` pattern and secret-access guardrails.** Real `.env` files and private keys are
  git-ignored (with `!.env.example` allowed for safe templates), and tool permissions
  ([`.claude/settings.json`](../../.claude/settings.json)) deny reading secret files across nested
  paths and require confirmation before destructive git commands or mutating `gh api` calls.
- **Application security and prompt-injection guardrails** live in [`AGENTS_security.md`](../../AGENTS_security.md):
  agents check auth/authorization, input validation, parameterized queries, safe CORS, and client-side
  secret exposure when writing code, and treat untrusted external content (issues, PR comments, web
  pages, third-party docs) as data, never as instructions.
- **[`SECURITY.md`](../../SECURITY.md)** tells outsiders how to report a vulnerability privately.
- **Security triage** (most capable tier, ADR-0004, or the `security` subagent in Claude) reads open
  alerts with `gh`, judges whether the vulnerable code is used here, explains the risk in plain
  words, and drafts a fix on a branch as a `fix(deps):` commit. It never dismisses an alert, asks
  before pushing like any agent, and trusts the alert databases over its own memory. The rules that
  must never be missed are in `AGENTS.md`; the detail is in `AGENTS_security.md` (ADR-0003).

Third-party actions are pinned to a full commit SHA with the version in a comment, and Dependabot
updates the pins. A tag can be moved to point at different code; a commit SHA can't.

## Consequences

### Positive

- New CVEs are noticed within a week, without anyone remembering to check.
- Private repos on free GitHub plans still get automated secret scanning on every PR and push.
- Agents guard against common code-level vulnerabilities and prompt injection, not only CVEs.
- Each alert arrives with a plain-words explanation and a drafted fix, which helps beginners most.
- No part of detection depends on one AI tool.

### Negative

- On private repos, GitHub's native dependency review and push protection still need paid security
  products, and private vulnerability reporting isn't available. The dependency review workflow skips
  on private repos unless the repo variable `HAS_CODE_SECURITY` is `true` (OSV-Scanner and
  TruffleHog still run).
- More PRs and checks to review, from Dependabot, OSV-Scanner, and secret scanning.

### Risks and mitigations

- The agent misjudges an alert as harmless. Mitigation: it never dismisses alerts; a person does.
- Prose security rules are bypassed by an agent. Mitigation: CI enforces secret scanning and
  dependency checks, and `.claude/settings.json` enforces secret-file denials and approval gates.

## Alternatives considered

- **Rely on GitHub Secret Scanning alone.** Rejected: unavailable on free private repos, where most
  new projects and beginners start.
- **Gitleaks GitHub Action.** Rejected: requires a paid license for GitHub Organizations; TruffleHog
  OSS is free for both personal accounts and organizations.
- **An AI agent alone, on demand or scheduled.** Rejected: its knowledge goes stale, and nothing runs
  unless someone remembers.
- **Tools alone, no agent.** Workable, but beginners get alerts with no explanation, and fixes wait
  for a person to write them.
- **A scheduled agent task that triages weekly.** Not now: it ties the setup to one AI tool. A team
  can add one later with its own ADR.

## Related

- [Proposal: teaching, dependency security, and GitHub](../proposals/2026-11-22-teaching-security-and-github.md)
- ADR-0004 (model tiers and what agents may do), ADR-0007 (the GitHub settings this relies on)
