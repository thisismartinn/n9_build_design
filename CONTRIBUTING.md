# Contributing

Thanks for helping keep N9 development knowledge alive.

## Ground rules

- **Facts over guesses.** Every command, path, version, hash and API statement should come from a
  source you actually checked — add the URL (and date) in the reference. If a mirror is broken,
  say so instead of filling the gap with assumptions.
- **No binaries or Nokia assets.** Do not commit Nokia Pure fonts, CoreUI/icon-kit AI/PSD/PDF
  files, firmware images or Nokia documentation dumps. Summarise, link, and respect copyright.
- **Keep skills lean.** `SKILL.md` stays a concise workflow; details go into `references/`, and
  every `references/…` path mentioned in a `SKILL.md` must exist.
- **Frontmatter required** in every `SKILL.md`: `name` (display), `description` (what it does and
  when to use it), `metadata.version` (bump on change).

## Changing a skill

1. Edit the files under `.opencode/skills/<id>/`.
2. Update `metadata.version` in that skill's `SKILL.md`.
3. Run `bash scripts/verify.sh` (checks frontmatter, reference paths, shell syntax, artifacts).
4. Update `README.md` if the layout or coverage changed.

## Adding a skill

Create `.opencode/skills/<lowercase-kebab-id>/SKILL.md` with:

```markdown
---
name: Short Human Name
description: Use when … (what it covers + trigger words)
metadata:
  version: "0.1.0"
---
```

Put supporting docs in `references/` and scripts in `scripts/`. Add a row to `README.md` and run
`bash scripts/verify.sh`.

## Commit style

Short imperative subject (`build: add Qt 5 TLS diagnostic`), body explains what was verified and
against which source/date.
