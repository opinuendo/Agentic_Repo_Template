# Working with AI agents

AI agents can write code fast, which is great—and they can also break five files at once or
confidently invent something you didn't ask for. A few simple habits turn "vibe coding" into
reliable software.

## 1. Agree on a short plan before editing files

Before asking an agent to build a feature, ask it to write a 3-to-5 bullet plan first:

- What will change, and in which files?
- How will we know it works (tests or a quick manual check)?
- Are any new packages or secrets needed?

Catching a wrong assumption in a 5-line plan takes ten seconds. Undoing 400 lines of wrong code
takes twenty minutes.

## 2. Work in small steps on a branch

Always start a feature on its own **branch** (see [the basics](the-basics.md#3-a-branch-keeps-your-work-separate)).
Ask for one small feature or fix at a time—not "build the whole app." Smaller changes are easier
for you to review and easier to undo if something goes wrong.

## 3. How to review agent-written code when you're new

You don't need to understand every line of syntax to do a good **review**. Check four things:

1. **Does it do what you asked?** Run the app or the **tests** yourself, or ask the agent to show
   you the actual command output.
2. **Did it stay in bounds?** Look at the list of changed files (`git status` or the PR **diff**).
   If you asked for a button color change and the agent rewrote the login screen, ask why.
3. **Are any secrets in the diff?** Never let real API keys, passwords, or `.env` files into a
   **commit**. Only safe templates like `.env.example` belong in git.
4. **Did it cheat to make checks pass?** Watch out for agents deleting assertions, skipping tests,
   or adding lint-disable comments just to get a green checkmark.

For anything big or security-sensitive, ask for a **fresh-context review** (start a new chat or use
a reviewer subagent) so a second pair of eyes checks the diff without the writer's blind spots.

## 4. Spot when an agent is going off the rails

Stop the agent and reset if you see it:

- Retrying the exact same broken fix three times in a row.
- Installing extra packages for something simple.
- Editing files unrelated to your request.
- Claiming tests passed without showing the command output.

Tell it to stop, summarize what went wrong, and suggest a simpler approach—or switch to a more
capable model tier (see [`AGENTS_delegation.md`](../../AGENTS_delegation.md)).

## 5. How to undo safely

Because you work on a branch, nothing is permanent until it is **merged** into `main`:

- See what the agent changed: `git status` and `git diff`
- Discard uncommitted changes to one file: `git checkout -- <file>`
- Abandon a messy branch and start fresh from `main`: `git switch main` (then delete the old branch
  with `git branch -D <branch-name>`)

## 6. Turn on teaching mode

If you want your agent to explain what it did and why in plain words—and link you to the right
[glossary](../glossary.md) entry or ADR—turn on **teaching mode** as described in
[`AGENTS_teaching.md`](../../AGENTS_teaching.md#turning-it-on).
