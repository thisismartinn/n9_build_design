# AGENTS.md — guide for AI agents opening this repo

This repository ships two agent skills for the **Nokia N9 / N950 (MeeGo 1.2 Harmattan PR1.3)**.

- Building / packaging / deploying / Qt 5 + TLS: `.opencode/skills/n9-build/SKILL.md`
- Designing / reviewing UI/UX: `.opencode/skills/n9-design/SKILL.md`

## How to load

- **OpenCode:** the skills are auto-discovered (IDs `n9-build`, `n9-design`). Use the `skill` tool
  with those IDs, or just follow the task hint in each skill's `description`.
- **Other agents (Claude Code, Codex, Cursor, …):** read the relevant `SKILL.md` first; its
  `references/…` paths are relative to that skill directory. `CLAUDE.md`/`.claude/skills`
  compatibility is provided via symlink.

## Rules when using these skills

1. **Verify before claiming.** Use the bundled `references/` and the dated links inside them. If a
   Qt 5 runtime module or API is not listed in `n9-build`'s API map, test it in the SDK before
   relying on it; otherwise choose the documented fallback.
2. **Default stack is Qt 5.15 Harmattan** (`zsavajji/qt5-harmattan`, `/opt/qt5`,
   `com.nokia.meego 2.0`). Qt 4.7.4 is a legacy fallback only.
3. **TLS 1.3 is built into the Qt 5 runtime** (OpenSSL 3.5). Never bundle Qt 4's OpenSSL 1.0.2u /
   `libQtNetwork.so.4` into a Qt 5 app. The device-wide TLS 1.2 patch is optional and only with
   explicit user consent.
4. **Design review before coding:** produce a screen spec (`n9-design/references/checklists.md`)
   and run the 31-point checklist. Respect the Swipe model, status bar, Back bottom-left /
   Menu bottom-right.
5. **Never flash, erase or install system patches on a phone without approval.** Keep device
   commands clearly separated.
6. **Do not add Nokia binaries, fonts (Nokia Pure), AI/PSD files or PDFs to this repo.** Notes and
   links only.
7. **Run `scripts/verify.sh` after editing skills** (also runs in CI).

## Source of truth

- `docs/n9-meego-development-guide.md` — toolchains, docs mirrors, packaging, skills overview
- `docs/n9-2026-resources.md` — ecosystem links, TLS, file transfer, Wi-Fi, community
- `docs/n9-porting-assessment-prompt.md` — general prompt to read any app and assess bringing it
  to the N9 with Qt 5.15 + these skills
- `docs/meego-bb7-porting-prompt.md` — full prompt for porting a BlackBerry OS 7 app
- Upstream: <https://n9.mpw.sh/developers/> · <https://github.com/zsavajji/qt5-harmattan> ·
  <https://github.com/zsavajji/mt-components> · <https://wunderwungiel.pl/MeeGo>
