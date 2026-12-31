# template/ — files used only to create a new project

Everything here belongs to the template, not to the projects made from it (ADR-0009). Setting up a
new project runs `cleanup.sh`, which deletes this folder.

| File | What it does |
|---|---|
| [`cleanup.sh`](cleanup.sh) | For new projects created from the template: removes template-only files and resets the license holder. Refuses to run in the template repo itself |
| [`adopt.sh`](adopt.sh) | For existing repos: copies the reusable scaffold without overwriting existing files, merges `.gitignore`, and lists any conflicting files to merge |
| [`project-README.md`](project-README.md) | Becomes a new project's `README.md` |

The full setup flows are "Setting up a new project" and "Adopting into an existing repo" in
[`STARTING_POINT.md`](../STARTING_POINT.md#setting-up-a-new-project).

**Changing the template?** If you add a template-only file, add it to both `cleanup.sh` and
`adopt.sh`, and mark any template-only line in `STARTING_POINT.md` with "template only:" so both
scripts remove it. The template repo must keep **Settings → General → Template repository** ticked:
the check below runs only in a repo marked as a template, and is skipped (and so passes) otherwise.
The template-only check in [`.github/workflows/template-check.yml`](../.github/workflows/template-check.yml)
tests both `cleanup.sh` and `adopt.sh` on copies and fails if anything template-only is left behind
or any existing file is overwritten.
