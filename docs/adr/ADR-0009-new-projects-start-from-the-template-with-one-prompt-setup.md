# ADR-0009: New projects start from the GitHub template, set up with one prompt

- **Status:** Proposed
- **Date:** YYYY-MM-DD
- **Deciders:** <names>

## Context

This repo is both a template and a project in its own right. Copied as is, a new project would
inherit things that belong only to the template: a README describing the template, the template's
own proposals and license holder, and a CI check that only makes sense in the template. Setup was a
long manual checklist, which suits neither beginners nor an agent-first repo.

## Decision

- **Starting a project** uses GitHub's template feature (the **Use this template** button, or
  `gh repo create --template`), so each project begins with a clean history.
- **Template-only files live in `template/`**, plus the few files the cleanup script
  names. The top-level `README.md` describes the template; the project README waits in
  `template/project-README.md`.
- **Setup is one prompt with two profiles.** A person asks their agent to follow "Setting up a new
  project" in [`STARTING_POINT.md`](../../STARTING_POINT.md). The agent asks which profile fits:
  - **Solo / Vibe Coder (lightweight):** Keeps the essential guardrails (feature branches, PRs,
    Conventional Commits, CI checks, security baseline, `docs/next-steps.md`, and agreeing on a
    short plan before coding), while relaxing mandatory multi-layer `git add -p` commits and formal
    proposals so a newcomer can start building in minutes.
  - **Team / Production (full):** Keeps full layered commits (ADR-0002), merge-only PRs, formal
    proposals (`docs/proposals/`), and all nine starter ADRs.
  A Solo / Vibe Coder project can graduate to Team / Production later without restructuring.
- **The agent runs `template/cleanup.sh`** for new projects (removing template-only files) or
  **`template/adopt.sh <target-repo>`** for existing repos (a non-destructive, no-clobber overlay
  that merges `.gitignore`, skips template-only files, and lists any existing files to merge without
  refactoring app code in the adoption PR). A person can follow the same steps by hand.
- **Both scripts refuse to run against the template repo itself**, so the template can't be wiped
  by accident.
- **A template-only CI check** tests both `cleanup.sh` (new project) and `adopt.sh` (mock existing
  repo) on copies in the template repo, so a change that breaks either path is caught before anyone
  uses it.
- New projects keep ADR-0001 to ADR-0009 as `Proposed` (or adopt the lightweight subset in Solo /
  Vibe Coder mode), and record their own decisions from ADR-0010 onward. This ADR stays as the
  record of how the project was created.

## Consequences

### Positive

- A new project is ready in minutes, with nothing left over from the template.
- Beginners and solo vibe coders get strong guardrails without high upfront ceremony, while teams
  still get full layered commits and formal ADR/proposal discipline.
- Setup works the same whichever AI tool a person uses, or none.

### Negative

- Changes to the template must keep `template/cleanup.sh` in step. The template-only CI check
  catches most breaks.
- Supporting two setup profiles adds a few extra lines to the setup instructions.
- Projects created earlier don't receive later template improvements; GitHub templates copy once.

## Alternatives considered

- **One strict process for everyone.** Rejected: mandatory layered commits (`git add -p`), formal
  proposals, and nine ADRs before line 1 of code make beginners abandon the guardrails altogether.
- **A copy-and-edit checklist only.** Rejected: slow and easy to get wrong, especially for beginners.
- **A setup script that asks every question itself.** Rejected: answers such as the project's
  commands need judgment an agent or person brings; the script does only the mechanical part.
- **A separate "template" branch.** Rejected: GitHub templates copy the default branch, and two
  branches drift.

## Related

- ADR-0005 (beginners use the template too), ADR-0007 (GitHub's template feature), ADR-0008
