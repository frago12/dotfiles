---
name: handoff
description: Write a handoff doc so a fresh agent session can continue this work. Use when the user asks for a handoff or wants to move the current work to a new session.
argument-hint: "[topic]"
---

Write a handoff doc for a fresh agent session that has zero context and may run in a different directory.

Topic: use the one the user gave. If they gave none, derive a short kebab-case topic from this conversation.

Save it to `~/dev/handoff/<YYYY-MM-DD>-<topic>.md`. If that file already exists, update it instead of creating a new one.

Include only:

- **Goal**: what we are trying to achieve, and the current status
- **Decisions**: what was decided and why, including approaches we rejected
- **Next steps**: what is left, in order
- **Pointers**: relevant files as absolute `path:line`, plus repo, branch and commits that hold the work
- **Gotchas**: non-obvious constraints, and the commands needed to verify the work

Rules:

- Use absolute paths everywhere
- Point to files, never paste their contents
- Leave out anything the new session can re-derive from the code or git history
- Keep it under 100 lines

When done, print the prompt to start the new session with:

`read <absolute path to the handoff file> and continue`
