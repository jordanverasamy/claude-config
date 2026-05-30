#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="$HOME/.claude"
skills_dir="$claude_dir/skills"
ts="$(date +%Y%m%d-%H%M%S)"
backup_dir="$claude_dir/backups/bootstrap-$ts"

mkdir -p "$claude_dir" "$skills_dir"

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" && ! -L "$target" ]]; then
    mkdir -p "$backup_dir"
    mv "$target" "$backup_dir/"
    echo "backed up $target -> $backup_dir/"
  elif [[ -L "$target" ]]; then
    rm "$target"
  fi
}

link() {
  local src="$1" dst="$2"
  backup_if_exists "$dst"
  ln -s "$src" "$dst"
  echo "linked $dst -> $src"
}

link "$repo_dir/CLAUDE.md"     "$claude_dir/CLAUDE.md"
link "$repo_dir/settings.json" "$claude_dir/settings.json"

for skill in "$repo_dir"/skills/*/; do
  name="$(basename "$skill")"
  link "$skill" "$skills_dir/$name"
done

echo
echo "done. manual follow-ups:"
echo "  - run claude code once and complete auth (claude /login)"
echo "  - install any MCP servers you want (claude mcp add ...)"
echo "  - review ~/.claude/settings.json — add machine-specific permissions in ~/.claude/settings.local.json (gitignored)"
