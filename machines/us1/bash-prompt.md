# us1 Bash Prompt

This note captures the current bash prompt used on machine `us1`.

Prompt shape:

```text
us1@ [03:34] ~ $
```

Prompt behavior:

- `us1@` is pale blue
- `[HH:MM]` is gray
- current directory is cyan
- git branch text appears only inside a git repository
- git color is red for unstaged changes, yellow for staged changes, green when clean and in sync, blue when ahead or missing upstream, and magenta when behind upstream

Recommended install on a new machine:

1. Clone this repo to `$HOME/shell-configs`.
2. Add this line near the end of `~/.bashrc`:

```bash
[ -f "$HOME/shell-configs/bash/prompt.sh" ] && . "$HOME/shell-configs/bash/prompt.sh"
```

3. Open a new shell or run `source ~/.bashrc`.

The reusable implementation lives in `bash/prompt.sh`.
