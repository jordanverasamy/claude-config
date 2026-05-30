# claude-config

my personal claude code config — voice, settings, skills. portable across machines, no work-specific stuff.

## install

```sh
git clone https://github.com/JordanVerasamy/claude-config.git ~/src/github.com/JordanVerasamy/claude-config
~/src/github.com/JordanVerasamy/claude-config/bootstrap.sh
```

bootstrap symlinks `CLAUDE.md`, `settings.json`, and each `skills/*/` into `~/.claude/`. existing files get backed up to `~/.claude/backups/bootstrap-<timestamp>/`.

after running:
- launch claude code and `/login` to auth
- add any MCP servers you want (`claude mcp add ...`)
- machine-specific permissions go in `~/.claude/settings.local.json` (not tracked)

## what's here

- `CLAUDE.md` — global instructions (voice, writing, thinking habits, tool hygiene)
- `settings.json` — model, verbosity, and generic bash/git/gh permissions
- `skills/` — reusable skills

## updating

edit files in the repo. since `~/.claude/` entries are symlinks, changes are live. commit and push when ready.
