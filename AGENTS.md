# Repository Notes For Agents

This private repo stores shell setup instructions and reusable config snippets.

Current source machine:

- `us1`

Working rules:

- Keep secrets out of this repo.
- Prefer small reusable snippets over copying an entire dotfile.
- Put reusable shell pieces in `bash/`.
- Put machine-specific notes in `machines/<machine-name>/`.
- When changing behavior, update both the reusable snippet and the matching machine note.

Current setup target:

- Bash prompt only

The prompt for `us1` should render like:

```text
us1@ [03:34] ~ $
```

It should also show git branch and working tree state colors when inside a git repository.
