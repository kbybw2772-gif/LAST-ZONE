# Godot version review — LAST ZONE

Date: 2026-12-29

## Recommendation

Use **Godot 4.8-stable, Standard build, Windows x86_64** for the first prototype, subject to a successful local launch test on the project owner's computer.

## Evidence from official Godot sources

- Godot's official release archive lists **4.8-stable**, released on **2026-12-10**, as the current stable release. The next version, 4.9-dev1, is a development preview and is not the stable choice.
- The official release policy recommends the newest stable Godot 4 version for new projects.
- The official Windows download page provides a Windows x86_64 Standard build. The .NET build is for projects that specifically need C#.

Sources:
- https://godotengine.org/download/archive/
- https://godotengine.org/download/archive/4.8-stable/
- https://docs.godotengine.org/en/stable/about/release_policy.html
- https://godotengine.org/download/windows/

## Why Standard, not .NET

The current prototype plan uses GDScript and does not require C#. The Standard build avoids introducing a .NET SDK dependency. If the project later adopts C#, reassess the .NET build then.

## Compatibility and test boundary

The project owner previously reported having Godot 4.8 installed. That makes 4.8-stable the lowest-friction candidate, but it does **not** prove the local editor opens the project or that the computer meets the renderer requirements.

Before marking LZ-MOVE-01 complete, run this check on the target computer:
1. Launch Godot 4.8-stable Standard (Windows x86_64).
2. Create/open a temporary empty project in a safe test folder.
3. Confirm the editor opens without setup errors.
4. Record the exact editor version and renderer.
5. Only then initialize the repository project on a dedicated branch.

Do not create a second project over the owner's existing local Godot/Blender work. Do not upload original assets while repository visibility remains Public.

## Decision status

- Official version recommendation: **complete (research only)**.
- Local compatibility test: **not run; requires the owner's computer**.
- Project initialization: **not started**.
- Game code / playable prototype: **not created or tested**.

## Handoff

Manus should independently review the official release policy and any relevant 4.8 known issues, then append corrections or supporting evidence to the coordination log. Claude Code should wait for the local compatibility check and confirmed project path before initializing files.