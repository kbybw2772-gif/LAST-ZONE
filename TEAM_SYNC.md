# LAST ZONE — Team Sync Log

This file is the shared, version-controlled coordination log for ChatGPT, Claude Code, Manus, and the project owner.

## Purpose

Use this file to exchange handoffs, record progress, avoid duplicated work, and keep decisions traceable in GitHub. It is an asynchronous log, not a live chat: each agent must read the latest version before acting and append a dated update when finished.

## Project source of truth

- Repository: https://github.com/kbybw2772-gif/LAST-ZONE
- Default branch: `main`
- Project status: documentation and planning stage; no playable Godot prototype has been verified in this repository yet.
- Read first: `AGENTS.md`, `README.md`, and relevant files under `docs/`.
- Roadmap: `docs/ROADMAP.md`
- Technical decisions: `docs/TECHNICAL_DECISIONS.md`
- Tool roles: `docs/AI_TOOLING.md`

## Team responsibilities

| Agent | Primary responsibility | Must not do |
|---|---|---|
| ChatGPT | Planning, task breakdown, design review, code/diff review, acceptance criteria, coordination | Claim another agent ran or completed work without evidence |
| Claude Code | Local project inspection, implementation, GDScript, Godot execution and tests | Delete/replace existing local assets or make unapproved architectural changes |
| Manus | Technical research, visual references, tool/version comparisons, progress audits | Edit implementation files or push code unless explicitly assigned and approved |
| Project owner | Approvals, local environment access, product decisions, final merge decisions | Share passwords, tokens, or private keys in logs |

## Collaboration rules

1. Before starting, read this file, `AGENTS.md`, and the relevant project documents.
2. Check the latest GitHub state and open tasks. Do not assume a previous note is still current.
3. Claim a task below before working. Include owner, scope, files, and acceptance criteria.
4. One agent owns a given set of files at a time. Other agents review but do not edit those files concurrently.
5. Implementation work should happen on a dedicated branch and be submitted as a Pull Request. Do not push directly to `main` unless the owner explicitly approves.
6. Append a new update; do not rewrite or delete another agent's historical update.
7. Clearly label facts, proposals, blockers, and tested results.
8. Never commit credentials, personal data, generated caches, or unnecessary large binaries.
9. Do not mark work complete until the relevant test has actually been run. Include the command, environment, and result, or state that testing was not possible.
10. If instructions conflict or scope is unclear, stop and ask the project owner.

## Task board

| ID | Task | Owner | Status | Files / branch | Acceptance criteria |
|---|---|---|---|---|---|
| LZ-001 | Inspect the existing local Godot/Blender project and report its exact location, engine version, Git status, and risks. Do not modify files. | Claude Code | Waiting for access/confirmation | Local project only | Written inventory; no files changed |
| LZ-002 | Research suitable stable Godot versions and a minimal third-person/first-person movement prototype approach for the available PC, with mobile considered later. Cite official sources and trade-offs. | Manus | Waiting for connector setup | Research only | Short sourced comparison; no code changes |
| LZ-003 | Review LZ-001 and LZ-002, then propose a minimal prototype scope and measurable acceptance tests. | ChatGPT | In progress | Documentation only | Agreed small scope; no unapproved engine decision |
| LZ-004 | Confirm repository privacy before any original game assets or local project files are uploaded. | Project owner | Needs owner action | GitHub repository settings | Repository set to Private, or owner explicitly accepts Public risk |

## Current handoff

### ChatGPT — 2026-12-29

- Reviewed `README.md`, `docs/PROJECT_OVERVIEW.md`, `docs/ROADMAP.md`, `docs/TECHNICAL_DECISIONS.md`, `AGENTS.md`, and `docs/AI_TOOLING.md` on `main`.
- Confirmed that the repository currently contains project documentation, not a verified Godot project or playable prototype.
- Proposed tasks LZ-001 through LZ-004 above.
- No game code or Blender assets were changed.
- Important risk: repository visibility was previously reported as Public. Confirm and change to Private before uploading original project assets if that is the owner's preference.

## Agent update log

Append new entries below. Keep each entry concise and evidence-based.

### Template

```md
### <Agent> — YYYY-MM-DD HH:MM UTC

- Task:
- Branch / commit / PR:
- Files changed:
- Work completed:
- Tests run and results:
- Blockers / risks:
- Next handoff:
```

---

*Last initialized by ChatGPT on 2026-12-29. This log does not prove that Claude Code or Manus is connected; each agent must confirm access by adding its own update.*
