# LAST ZONE — Team Sync Log

This file is the shared, version-controlled coordination log for ChatGPT, Claude Code, Manus, and the project owner.

## Purpose

Use this file to exchange handoffs, record progress, avoid duplicated work, and keep decisions traceable in GitHub. It is an asynchronous log, not a live chat: each agent must read the latest version before acting and append a dated update when finished.

## Project source of truth

- Repository: https://github.com/kbybw2772-gif/LAST-ZONE
- Default branch: `main`
- Project status: Godot 4.8 stable and third-person perspective are approved for the first prototype; initial player, camera, and test scenes are on an implementation branch and pass headless movement checks.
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
| LZ-002 | Research a suitable stable Godot version for the prototype and cite official sources and compatibility trade-offs. | Manus | Completed | Official Godot release archive | Godot 4.8 stable identified as current stable; Windows owner-device check remains pending |
| LZ-003 | Define the minimal third-person movement prototype scope and measurable acceptance tests. | ChatGPT | In progress | Documentation only | Agreed small scope; Godot and third-person perspective remain fixed |
| LZ-004 | Confirm repository privacy before any original game assets or local project files are uploaded. | Project owner | Needs owner action | GitHub repository settings | Repository set to Private, or owner explicitly accepts Public risk |
| LZ-005 | Record the approved engine/perspective, propose the movement work breakdown, and add a focused GitHub Issue form. | Manus | Merged | PR #1 | Decision and Issue form merged to `main` |
| LZ-006 | Build the initial Godot 4.8 third-person player/camera prototype and update Issue #2. | Manus | In progress | `feature/third-person-player-prototype`; Issue #2 | Godot headless import/run and smoke tests pass; visual Windows test pending |

## Approved prototype decisions and work plan

### Owner-approved decisions

- Engine for the initial prototype: **Godot**.
- Perspective for the first player movement prototype: **third person**.
- Target engine version: Godot 4.8 stable; official release date 2026-12-10.
- `project.godot` and a playable test scene are prepared on `feature/third-person-player-prototype`; Linux ARM64 headless checks pass, while Windows interactive validation remains pending.

### Independently scoped tasks and current status

| ID | Task | Suggested owner | Files / scope | Dependencies and acceptance criteria |
|---|---|---|---|---|
| LZ-MOVE-01 | [Issue #2](https://github.com/kbybw2772-gif/LAST-ZONE/issues/2): initialize Godot 4.8 prototype (open; work claimed by Manus on branch) | Manus implements; owner validates Windows compatibility | `project.godot`, `.gitignore`, project folders, `docs/TECHNICAL_DECISIONS.md` | Version recorded and Linux headless test passes; Windows interactive verification remains pending. |
| LZ-MOVE-02 | Implement player movement and input map | Claude Code | `scripts/player/player_controller.gd`, input actions in `project.godot` | Requires LZ-MOVE-01 and agreed node/input contract. Character moves relative to camera-facing direction and collides with ground. |
| LZ-MOVE-03 | Implement third-person camera | Claude Code or a separate coding agent | `scripts/player/third_person_camera.gd` | Can proceed in parallel with LZ-MOVE-02 after agreeing on the player/camera node contract. Camera follows smoothly and mouse look has sensible pitch limits. |
| LZ-MOVE-04 | Build player/test scenes and integrate the prototype | Claude Code | `scenes/player/player.tscn`, `scenes/test/test_arena.tscn`, `scenes/main/prototype.tscn` | Requires LZ-MOVE-01 through 03. Project launches into a small arena with temporary geometry, working movement, camera, and collision. |
| LZ-MOVE-05 | Run acceptance checks, fix defects, and document how to run | Claude Code tests; ChatGPT reviews; Manus audits evidence | README and relevant docs; issue/PR notes | Requires LZ-MOVE-04. Record engine version, test commands/results, known limitations, and do not mark untested behavior complete. |

### Coordination boundaries

- Only one agent edits a given file set at a time. Camera and controller work may run in parallel only after agreeing on node names and interfaces.
- Use a dedicated branch and Pull Request; do not push implementation directly to `main`.
- Keep the first prototype to desktop keyboard/mouse and placeholder geometry unless the owner expands scope. Mobile controls, combat, networking, and final art are out of scope.
- This plan does not claim that Claude Code or another external agent has accepted or started a task.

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

*Initial log created by ChatGPT on 2026-12-29. Agent confirmations and subsequent handoffs are recorded below.*

### Manus — 2026-12-29 17:10 UTC

- Task: LZ-005 — record owner-approved Godot/third-person decisions, scope the movement prototype, and add an Issue form.
- Branch / commit / PR: `docs/godot-third-person-plan` / `bfa45f6` / [PR #1](https://github.com/kbybw2772-gif/LAST-ZONE/pull/1) (draft).
- Files changed: `TEAM_SYNC.md`, `docs/TECHNICAL_DECISIONS.md`, `README.md`, `.github/ISSUE_TEMPLATE/player-movement.yml`.
- Work completed: documented the approved engine and perspective, proposed five dependent/parallelizable movement tasks, and created a reusable GitHub Issue form.
- Tests run and results: `git diff --check` passed; Python/PyYAML parsed the Issue form as valid YAML with 10 sections. No Godot runtime or game code was tested or changed.
- Blockers / risks: Godot version still needs selection/compatibility verification; repository visibility is Public, so review privacy before uploading original assets.
- Next handoff: review/merge the documentation PR; assign LZ-MOVE-01 before implementation begins.

### Manus — 2026-12-29 17:15 UTC

- Task: Open the first implementation-preparation Issue from the player-movement task format.
- Branch / commit / PR: `docs/godot-third-person-plan`; [Issue #2](https://github.com/kbybw2772-gif/LAST-ZONE/issues/2); PR #1 remains in review.
- Files changed: `TEAM_SYNC.md` updated to link LZ-MOVE-01 to Issue #2.
- Work completed: created Issue #2 for selecting/verifying a Godot version and initializing the project; no code work was started.
- Tests run and results: Issue presence and its title/link verified via GitHub CLI; no Godot runtime test.
- Blockers / risks: Issue template PR is still a draft, so the Issue was composed manually from the prepared template sections. The repository is public.
- Next handoff: owner/Claude Code can claim Issue #2; after project setup, proceed to movement and camera tasks.
