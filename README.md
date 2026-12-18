# Antigravity Skills Manager (`manage-skills-script`)

A lightweight command-line management system and transaction engine for **Google Antigravity & Gemini Skills** on Windows.

Enables instant global activation, archiving, skill library installation (from GitHub URLs or local folders), automatic reference summaries, and transactional Undo / Redo across all projects.

---

## Features

- **Global NTFS Junction Linking**: Self-heals `%USERPROFILE%\.gemini\config\skills` as an NTFS junction pointing directly to `active\`, so enabled skills are immediately active across every project on your machine.
- **Auto-Maximized Console**: Launches maximized on double-click for a clean view of menus, paths, and diagnostics.
- **Scaffolded Menu Layout**:
  - **Quick Actions (`[1]`-`[4]`)**: List skills, inspect one-line details from `SKILLS_SUMMARY.txt`, disable (archive), or enable a skill.
  - **`[5] Skill Library`**:
    - `[A]` Add New Skill from a GitHub repo URL (`git clone --depth 1` with automatic temp cleanup) or a local folder (`add_skill.ps1`).
    - `[N]` Rename an active or archived skill folder (`manage_skill_ops.ps1`).
    - `[D]` Permanently delete an active or archived skill folder (`manage_skill_ops.ps1`).
    - `[O]` Open the skills directory in File Explorer.
  - **`[6] Enable All Skills`**: Move all archived skills to `active\` in one batch.
  - **`[7] Summary & Config`**:
    - `[1]` Open `SKILLS_SUMMARY.txt` in your default text editor.
    - `[2]` Auto-Generate Summary by parsing `SKILL.md` frontmatter and fallback prose (`generate_summary.ps1`).
    - `[3]` Verify / Repair Global Link (`~/.gemini/config/skills` junction diagnostics and `~/.agents/skills` status).
    - `[4]` Open Global Config Folder (`~/.gemini/config/`) in File Explorer.
  - **`[8] Backup & Logs`**:
    - `[1]` Run Robocopy mirror backup of `active\` to `BACKUP\`.
    - `[2]` Open the rolling transaction log (`skills_transactions.txt`, last 100 events).
  - **History (`[U]` / `[R]`)**: Atomic Undo / Redo stack for move and toggle transactions (`skills_history.ps1`).
- **Zero-Dependency Portability**: Built using native Windows Batch (`cmd.exe`) and PowerShell (`powershell.exe`). No Node.js or Python runtime required. (`git` is only needed when installing skills from a GitHub URL.)

---

## Repository Structure

```text
manage-skills-script/
├── manage_skills.bat       # Interactive Terminal Manager CLI
├── add_skill.ps1           # Install skills from GitHub URL or local folder
├── manage_skill_ops.ps1    # Rename and remove skill folders safely
├── backup_skills.bat       # Mirror backup utility (Robocopy)
├── generate_summary.bat    # Batch launcher for summary generation
├── generate_summary.ps1    # Parser for SKILL.md YAML frontmatter & prose
├── skills_history.ps1      # Transaction state engine (Undo / Redo)
├── .gitignore              # Ignores runtime skills, states, logs, and summaries
└── README.md               # Documentation
```

---

## Quick Start

1. Clone or download this repository:
   ```bash
   git clone https://github.com/omrzgit/manage-skills-script.git
   cd manage-skills-script
   ```

2. Launch the manager:
   ```cmd
   manage_skills.bat
   ```

3. On startup, the script creates `active\` and `archived\` if missing and links `%USERPROFILE%\.gemini\config\skills` to `active\` via an NTFS junction (`mklink /J`).

4. Add skills by placing folders with `SKILL.md` into `active\`, or use `[5] Skill Library` -> `[A] Add New Skill` to import from a GitHub repository URL or local folder.

---

## Menu Overview

```text
==============================================================================
              ANTIGRAVITY GLOBAL SKILLS MANAGER (Enable / Disable)
==============================================================================
  Active (GLOBAL) : active\            [N active across ALL projects]
  Archived (OFF)  : archived\          [N disabled / 0 context tokens]
  Global Junction : ~/.gemini/config/skills -> active\ [JUNCTION LINKED]
  Log File        : skills_transactions.txt
==============================================================================

  -- [ QUICK ACTIONS ] -------------------------------------------------------
  [1] List All Skills              View active vs archived skills
  [2] Inspect Skill Details        Look up what any skill does
  [3] Disable a Skill              Move: Active   -> Archived
  [4] Enable a Skill               Move: Archived -> Active

  -- [ MANAGE & TOOLS ] ------------------------------------------------------
  [5] Skill Library                Add, rename, or remove skills         [>]
  [6] Enable All Skills            Move all archived skills to active
  [7] Summary & Config             Summary guide, rebuild, global link   [>]
  [8] Backup & Logs                Mirror backup or transaction log      [>]

  -- [ HISTORY & SYSTEM ] ----------------------------------------------------
  [U] Undo   [R] Redo              Revert or re-apply last transaction
  [0] Exit Manager
==============================================================================
```

---

## How Global Antigravity Linking Works

`manage_skills.bat` connects your `active\` folder to Google Antigravity's global discovery path using a Windows NTFS directory junction:

```text
%USERPROFILE%\.gemini\config\skills  --(NTFS Junction)-->  <repo>\active\
```

- Because it is an NTFS junction, moving a skill between `active\` and `archived\` immediately updates what Antigravity discovers globally without copying files.
- Use `[7] Summary & Config` -> `[3] Verify / Repair Global Link` at any time to check or repair the junction and see how many standalone skills exist in `%USERPROFILE%\.agents\skills`.

---

## License

MIT License. See `LICENSE` for details.
