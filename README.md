# Antigravity Skills Manager (`manage-skills-script`)

A lightweight, robust command-line management system and transaction engine for **Google Antigravity & Gemini Skills**.

Enables instant global activation, archiving, skill library management, automatic reference summaries, and transactional Undo / Redo for agent skills across all projects on Windows.

---

## Features

- **Global Antigravity Integration:** Automatically wires into `~/.gemini/config/skills.json` so enabled skills are immediately active across every project on your machine.
- **Auto-Maximized Console:** Launches maximized on double-click for a spacious view of menus, paths, and transaction logs.
- **Skill Library Management (`[6]`):** Install new skills from a GitHub repo URL (`git clone --depth 1`) or local folder (`[A]`), rename skills (`[N]`), permanently remove skills (`[D]`), or open the skills directory in File Explorer (`[O]`).
- **Transactional State Engine:** Push / Pop history stack with atomic `Undo` (`[U]`) and `Redo` (`[R]`) across move and toggle operations.
- **Quick Discovery & Inspection:**
  - `[1]` List all active vs. archived skills.
  - `[2]` Look up one-line summaries of any skill directly from `SKILLS_SUMMARY.txt`.
  - `[7]` Open `SKILLS_SUMMARY.txt`, rebuild it from `SKILL.md` frontmatter, or open `~/.gemini/config/skills.json`.
- **Robocopy Mirror Backup (`[8]`):** Fast 1-click delta mirror of active skills to `BACKUP\`, plus rolling transaction log viewer (`skills_transactions.txt`, capped at the last 100 events).
- **Zero-Dependency Portability:** Built using native Windows Batch (`cmd.exe`) and PowerShell (`powershell.exe`). No Node.js or Python runtime required.

---

## Repository Structure

```text
manage-skills-script/
+-- manage_skills.bat       # Interactive Terminal Manager CLI
+-- add_skill.ps1           # Helper for installing skills from GitHub or local folder
+-- manage_skill_ops.ps1    # Helper for renaming and permanently removing skills
+-- backup_skills.bat       # Mirror backup utility (Robocopy)
+-- generate_summary.bat    # Batch launcher for summary generation
+-- generate_summary.ps1    # Parser for SKILL.md YAML frontmatter
+-- skills_history.ps1      # Transaction state engine (Undo / Redo)
+-- .gitignore              # Ignores runtime states, logs, and skill files
+-- README.md               # Documentation
```

---

## Quick Start

1. Clone or download this repository:
   ```bash
   git clone https://github.com/omrzgit/manage-skills-script.git
   cd manage-skills-script
   ```

2. Place your custom skill folders into the `active/` directory (or use `[6] Skill Library` -> `[A] Add New Skill`):
   ```text
   active/
   +-- my-custom-skill/
   |   +-- SKILL.md
   +-- another-skill/
       +-- SKILL.md
   ```

3. Launch the manager:
   ```cmd
   manage_skills.bat
   ```

4. The script automatically verifies and connects your `active/` directory to Google Antigravity globally via `~/.gemini/config/skills.json`.
