@echo off
:: Auto-maximize console window on launch
if not "%~1"=="--maximized" (
    start "" /max cmd.exe /c ""%~f0" --maximized %*"
    exit /b
)
shift

setlocal EnableDelayedExpansion

title Antigravity Global Skills Manager (Enable / Disable)

:: -----------------------------------------------------------------------------
:: PATH CONFIGURATION (Auto-detected relative to script directory)
:: -----------------------------------------------------------------------------
set "SCRIPT_DIR=%~dp0"
set "ACTIVE_DIR=%SCRIPT_DIR%active"
set "DISABLED_DIR=%SCRIPT_DIR%archived"
set "LOG_FILE=%SCRIPT_DIR%skills_transactions.txt"
set "SUMMARY_FILE=%SCRIPT_DIR%SKILLS_SUMMARY.txt"
set "GLOBAL_CONFIG_DIR=%USERPROFILE%\.gemini\config"
set "GLOBAL_SKILLS_LINK=%GLOBAL_CONFIG_DIR%\skills"
set "GLOBAL_AGENTS_DIR=%USERPROFILE%\.agents\skills"

:: Ensure base directories exist
if not exist "%ACTIVE_DIR%" mkdir "%ACTIVE_DIR%"
if not exist "%DISABLED_DIR%" mkdir "%DISABLED_DIR%"
if not exist "%GLOBAL_CONFIG_DIR%" mkdir "%GLOBAL_CONFIG_DIR%"

:: Self-healing: Ensure ~/.gemini/config/skills is an NTFS junction to active\
if not exist "%GLOBAL_SKILLS_LINK%" (
    mklink /J "%GLOBAL_SKILLS_LINK%" "%ACTIVE_DIR%" >nul 2>&1
)

:menu
cls
set act_cnt=0
for /d %%D in ("%ACTIVE_DIR%\*") do (
    if exist "%%~fD\SKILL.md" set /a act_cnt+=1
)
set dis_cnt=0
for /d %%D in ("%DISABLED_DIR%\*") do (
    if exist "%%~fD\SKILL.md" set /a dis_cnt+=1
)
set "LINK_STATUS=NOT LINKED"
fsutil reparsepoint query "%GLOBAL_SKILLS_LINK%" >nul 2>&1
if not errorlevel 1 (
    set "LINK_STATUS=JUNCTION LINKED"
) else (
    if exist "%GLOBAL_SKILLS_LINK%" set "LINK_STATUS=PLAIN DIR - CHECK [7]->[3]"
)

echo ==============================================================================
echo               ANTIGRAVITY GLOBAL SKILLS MANAGER (Enable / Disable)
echo ==============================================================================
echo   Active (GLOBAL) : active\            [!act_cnt! active across ALL projects]
echo   Archived (OFF)  : archived\          [!dis_cnt! disabled / 0 context tokens]
echo   Global Junction : ~/.gemini/config/skills -^> active\ [!LINK_STATUS!]
echo   Log File        : skills_transactions.txt
echo ==============================================================================
echo.
echo   -- [ QUICK ACTIONS ] -------------------------------------------------------
echo   [1] List All Skills              View active vs archived skills
echo   [2] Inspect Skill Details        Look up what any skill does
echo   [3] Disable a Skill              Move: Active   -^> Archived
echo   [4] Enable a Skill               Move: Archived -^> Active
echo.
echo   -- [ MANAGE ^& TOOLS ] ------------------------------------------------------
echo   [5] Skill Library                Add, rename, or remove skills         [^>]
echo   [6] Enable All Skills            Move all archived skills to active
echo   [7] Summary ^& Config             Summary guide, rebuild, global link   [^>]
echo   [8] Backup ^& Logs                Mirror backup or transaction log      [^>]
echo.
echo   -- [ HISTORY ^& SYSTEM ] ----------------------------------------------------
echo   [U] Undo   [R] Redo              Revert or re-apply last transaction
echo   [0] Exit Manager
echo ==============================================================================
echo.
set "CHOICE="
set /p "CHOICE=Select an option [0-8, U, R]: "
if not defined CHOICE goto :menu
set "CHOICE=!CHOICE: =!"

if /i "!CHOICE!"=="U" goto :undo_action
if /i "!CHOICE!"=="R" goto :redo_action
if "!CHOICE!"=="1" goto :list_skills
if "!CHOICE!"=="2" goto :inspect_skill
if "!CHOICE!"=="3" goto :disable_single
if "!CHOICE!"=="4" goto :enable_single
if "!CHOICE!"=="5" goto :submenu_library
if "!CHOICE!"=="6" goto :enable_all
if "!CHOICE!"=="7" goto :submenu_summary
if "!CHOICE!"=="8" goto :submenu_backup
if "!CHOICE!"=="0" exit /b
goto :menu

:submenu_library
cls
echo ==============================================================================
echo                            SKILL LIBRARY MANAGEMENT
echo ==============================================================================
echo   [A] Add New Skill                Install skill(s) from GitHub URL or folder
echo   [N] Rename a Skill               Rename an active or archived skill folder
echo   [D] Remove a Skill               Permanently delete a skill folder
echo   [O] Open Skills Folder           Open skills directory in File Explorer
echo   [0] Back to Main Menu
echo ==============================================================================
echo.
set "SUB="
set /p "SUB=Select an option [A, N, D, O, 0]: "
if not defined SUB goto :submenu_library
set "SUB=!SUB: =!"
if /i "!SUB!"=="A" goto :add_skill
if /i "!SUB!"=="N" goto :rename_skill
if /i "!SUB!"=="D" goto :remove_skill
if /i "!SUB!"=="O" goto :open_skills_folder
if "!SUB!"=="0" goto :menu
goto :submenu_library

:open_skills_folder
start "" "%SCRIPT_DIR%"
goto :submenu_library

:submenu_summary
cls
echo ==============================================================================
echo                          SUMMARY ^& GLOBAL CONFIG
echo ==============================================================================
echo   [1] Open Summary Guide           Open full SKILLS_SUMMARY.txt in editor
echo   [2] Auto-Generate Summary        Rebuild SKILLS_SUMMARY.txt from SKILL.md
echo   [3] Verify / Repair Global Link  Check ~/.gemini/config/skills junction
echo   [4] Open Global Config Folder    Open ~/.gemini/config/ in Explorer
echo   [0] Back to Main Menu
echo ==============================================================================
echo.
set "SUB="
set /p "SUB=Select an option [1-4, 0]: "
if not defined SUB goto :submenu_summary
set "SUB=!SUB: =!"
if "!SUB!"=="1" goto :view_summary
if "!SUB!"=="2" goto :generate_summary
if "!SUB!"=="3" goto :verify_global_link
if "!SUB!"=="4" goto :open_global_config
if "!SUB!"=="0" goto :menu
goto :submenu_summary

:submenu_backup
cls
echo ==============================================================================
echo                               BACKUP ^& LOGS
echo ==============================================================================
echo   [1] Run Backup Utility           Mirror active skills to BACKUP\
echo   [2] Open Transaction Log         View last 100 events in text editor
echo   [0] Back to Main Menu
echo ==============================================================================
echo.
set "SUB="
set /p "SUB=Select an option [1, 2, 0]: "
if not defined SUB goto :submenu_backup
set "SUB=!SUB: =!"
if "!SUB!"=="1" goto :backup_skills
if "!SUB!"=="2" goto :view_log
if "!SUB!"=="0" goto :menu
goto :submenu_backup

:open_global_config
start "" "%GLOBAL_CONFIG_DIR%"
goto :submenu_summary

:verify_global_link
cls
echo ==============================================================================
echo                   GLOBAL SKILL DISCOVERY DIAGNOSTICS
echo ==============================================================================
echo Target Active Pool  : %ACTIVE_DIR%
echo Global Discovery    : %GLOBAL_SKILLS_LINK%
echo Home Agents Skills  : %GLOBAL_AGENTS_DIR%
echo ------------------------------------------------------------------------------
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$link = '%GLOBAL_SKILLS_LINK%'; $target = '%ACTIVE_DIR%'; $agents = '%GLOBAL_AGENTS_DIR%'; if (Test-Path -LiteralPath $link) { $item = Get-Item -LiteralPath $link -Force; if ($item.LinkType -eq 'Junction') { $resolved = ($item.Target -join ', '); if ($item.Target -contains $target) { Write-Host ('[PASS] ~/.gemini/config/skills is a Junction -> ' + $resolved) -ForegroundColor Green } else { Write-Host ('[WARN] ~/.gemini/config/skills points elsewhere: ' + $resolved) -ForegroundColor Yellow; $ans = Read-Host 'Re-point junction to active\? [Y/N]'; if ($ans -match '^(y|yes)$') { cmd /c rmdir \"$link\" | Out-Null; cmd /c mklink /J \"$link\" \"$target\" } } } else { Write-Host '[WARN] ~/.gemini/config/skills is a plain directory, not a junction.' -ForegroundColor Yellow } } else { Write-Host '[MISSING] ~/.gemini/config/skills does not exist. Creating junction...' -ForegroundColor Yellow; cmd /c mklink /J \"$link\" \"$target\" }; Write-Host ''; if (Test-Path -LiteralPath $agents) { $aCount = @(Get-ChildItem -LiteralPath $agents -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }).Count; Write-Host ('[INFO] ~/.agents/skills (standalone global dir): ' + $aCount + ' skill(s) installed.') -ForegroundColor Cyan }"
echo.
echo ==============================================================================
pause
goto :menu

:undo_action
cls
echo ==============================================================================
echo                         UNDO LAST TRANSACTION
echo ==============================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%skills_history.ps1" -Action Undo -ActiveDir "%ACTIVE_DIR%" -DisabledDir "%DISABLED_DIR%" -LogFile "%LOG_FILE%" <nul
echo.
echo ==============================================================================
pause
goto :menu

:redo_action
cls
echo ==============================================================================
echo                         REDO LAST TRANSACTION
echo ==============================================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%skills_history.ps1" -Action Redo -ActiveDir "%ACTIVE_DIR%" -DisabledDir "%DISABLED_DIR%" -LogFile "%LOG_FILE%" <nul
echo.
echo ==============================================================================
pause
goto :menu

:list_skills
cls
echo ==============================================================================
echo                      CURRENT SKILLS STATUS & OVERVIEW
echo ==============================================================================
echo ACTIVE SKILLS [Loaded globally across all projects]:
echo ------------------------------------------------------------------------------
set count=0
for /d %%D in ("%ACTIVE_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        echo   [!count!] %%~nxD
    )
)
if !count!==0 echo   (No active skills found)
echo.
echo ARCHIVED SKILLS [Archived - Consuming 0 tokens]:
echo ------------------------------------------------------------------------------
set count=0
for /d %%D in ("%DISABLED_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        echo   [!count!] %%~nxD
    )
)
if !count!==0 echo   (No archived skills found)
echo ==============================================================================
echo.
pause
goto :menu

:inspect_skill
cls
echo ==============================================================================
echo                         SKILL INFORMATION LOOKUP
echo Source: SKILLS_SUMMARY.txt
echo ==============================================================================
echo Available Skills:
echo ------------------------------------------------------------------------------
set count=0
for /d %%D in ("%ACTIVE_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        set "ALL_!count!=%%~nxD"
        echo   [!count!] %%~nxD  [Active]
    )
)
for /d %%D in ("%DISABLED_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        set "ALL_!count!=%%~nxD"
        echo   [!count!] %%~nxD  [Archived]
    )
)
echo ------------------------------------------------------------------------------
echo.
set "SEL="
set /p "SEL=Enter skill number or type skill name [or 0 to cancel]: "
if not defined SEL goto :inspect_skill
set "SEL=!SEL: =!"
if "!SEL!"=="0" goto :menu

set "QUERY="
for /f "delims=" %%A in ("!SEL!") do (
    set "QUERY=!ALL_%%A!"
)
if "!QUERY!"=="" set "QUERY=!SEL!"

cls
echo ==============================================================================
echo SKILL DETAILS: !QUERY!
echo ==============================================================================
echo.
if not exist "%SUMMARY_FILE%" (
    echo [ERROR] %SUMMARY_FILE% does not exist. Open Summary ^& Config [7] -^> [2] to generate it.
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$q = [regex]::Escape('!QUERY!'); $lines = Get-Content -LiteralPath '%SUMMARY_FILE%' -Encoding UTF8; $hits = $lines | Where-Object { $_ -match ('(?i)^(?:\W|\*|-)?\s*' + $q + '(?:\s*\[(?:Active|Archived)\])?\s*:') }; if ($hits) { $hits | ForEach-Object { Write-Host $_ } } else { Write-Host '[NOT FOUND] That skill is not listed in SKILLS_SUMMARY.txt.' -ForegroundColor Yellow }" <nul
)
echo.
echo ==============================================================================
pause
goto :menu

:disable_single
cls
echo ==============================================================================
echo                       SELECT AN ACTIVE SKILL TO ARCHIVE
echo ==============================================================================
set count=0
for /d %%D in ("%ACTIVE_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        set "ACT_!count!=%%~nxD"
        echo   [!count!] %%~nxD
    )
)
if !count!==0 (
    echo No active skills to archive.
    echo ==============================================================================
    pause
    goto :menu
)
echo ==============================================================================
echo.
set "SEL="
set /p "SEL=Enter skill number to archive [or 0 to cancel]: "
if not defined SEL goto :disable_single
set "SEL=!SEL: =!"
if "!SEL!"=="0" goto :menu

set "TARGET="
for /f "delims=" %%A in ("!SEL!") do (
    set "TARGET=!ACT_%%A!"
)
if "!TARGET!"=="" (
    echo Invalid selection.
    pause
    goto :disable_single
)

echo.
echo Moving "!TARGET!" to Archived folder...

if exist "%DISABLED_DIR%\!TARGET!" (
    echo [WARNING] "!TARGET!" already exists in Archived folder.
    set "REPLACE="
    set /p "REPLACE=Overwrite / replace it? [Y/N]: "
    if /i not "!REPLACE!"=="Y" (
        echo [CANCELLED] Move cancelled.
        call :log_transaction "DISABLE" "Move of '!TARGET!' cancelled by user" "CANCELLED"
        pause
        goto :menu
    )
    rd /s /q "%DISABLED_DIR%\!TARGET!"
)

move "%ACTIVE_DIR%\!TARGET!" "%DISABLED_DIR%\" >nul
if exist "%DISABLED_DIR%\!TARGET!" (
    echo [SUCCESS] "!TARGET!" is now archived [0 context tokens].
    call :log_transaction "DISABLE" "Moved '!TARGET!' from active to archive" "SUCCESS"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%skills_history.ps1" -Action Record -Type DISABLE -Skills "!TARGET!" <nul
) else (
    echo [ERROR] Failed to move "!TARGET!".
    call :log_transaction "DISABLE" "Failed to move '!TARGET!' from active to archive" "FAILED"
)
pause
goto :menu

:enable_single
cls
echo ==============================================================================
echo                      SELECT AN ARCHIVED SKILL TO ACTIVATE
echo ==============================================================================
set count=0
for /d %%D in ("%DISABLED_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set /a count+=1
        set "DIS_!count!=%%~nxD"
        echo   [!count!] %%~nxD
    )
)
if !count!==0 (
    echo No archived skills to activate.
    echo ==============================================================================
    pause
    goto :menu
)
echo ==============================================================================
echo.
set "SEL="
set /p "SEL=Enter skill number to activate [or 0 to cancel]: "
if not defined SEL goto :enable_single
set "SEL=!SEL: =!"
if "!SEL!"=="0" goto :menu

set "TARGET="
for /f "delims=" %%A in ("!SEL!") do (
    set "TARGET=!DIS_%%A!"
)
if "!TARGET!"=="" (
    echo Invalid selection.
    pause
    goto :enable_single
)

echo.
echo Moving "!TARGET!" to Active folder...

if exist "%ACTIVE_DIR%\!TARGET!" (
    echo [WARNING] "!TARGET!" already exists in Active folder.
    set "REPLACE="
    set /p "REPLACE=Overwrite / replace it? [Y/N]: "
    if /i not "!REPLACE!"=="Y" (
        echo [CANCELLED] Move cancelled.
        call :log_transaction "ENABLE" "Move of '!TARGET!' cancelled by user" "CANCELLED"
        pause
        goto :menu
    )
    rd /s /q "%ACTIVE_DIR%\!TARGET!"
)

move "%DISABLED_DIR%\!TARGET!" "%ACTIVE_DIR%\" >nul
if exist "%ACTIVE_DIR%\!TARGET!" (
    echo [SUCCESS] "!TARGET!" is now active.
    call :log_transaction "ENABLE" "Moved '!TARGET!' from archive to active" "SUCCESS"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%skills_history.ps1" -Action Record -Type ENABLE -Skills "!TARGET!" <nul
) else (
    echo [ERROR] Failed to move "!TARGET!".
    call :log_transaction "ENABLE" "Failed to move '!TARGET!' from archive to active" "FAILED"
)
pause
goto :menu

:enable_all
cls
echo ==============================================================================
echo                          ACTIVATE ALL ARCHIVED SKILLS
echo ==============================================================================
set count=0
set "moved_list="
for /d %%D in ("%DISABLED_DIR%\*") do (
    if exist "%%~fD\SKILL.md" (
        set "SKILLNAME=%%~nxD"
        if exist "%ACTIVE_DIR%\!SKILLNAME!" (
            rd /s /q "%ACTIVE_DIR%\!SKILLNAME!"
        )
        move "%%~fD" "%ACTIVE_DIR%\" >nul
        if exist "%ACTIVE_DIR%\!SKILLNAME!" (
            echo   [+] Activated: !SKILLNAME!
            call :log_transaction "ENABLE_ALL" "Moved '!SKILLNAME!' from archive to active" "SUCCESS"
            set /a count+=1
            if defined moved_list (set "moved_list=!moved_list!,!SKILLNAME!") else (set "moved_list=!SKILLNAME!")
        ) else (
            echo   [!] Error moving: !SKILLNAME!
            call :log_transaction "ENABLE_ALL" "Failed moving '!SKILLNAME!' to active" "FAILED"
        )
    )
)
if !count! gtr 0 (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%skills_history.ps1" -Action Record -Type ENABLE_BATCH -Skills "!moved_list!" <nul
)
echo.
echo ==============================================================================
if !count!==0 echo No archived skills found.
echo [DONE] All skills moved to Active folder [active\] - !count! activated
echo ==============================================================================
pause
goto :menu

:backup_skills
cls
echo ==============================================================================
echo                     BACKUP ACTIVE SKILLS (Robocopy Mirror)
echo ==============================================================================
set "BACKUP_SCRIPT=%SCRIPT_DIR%backup_skills.bat"
if exist "%BACKUP_SCRIPT%" (
    call "%BACKUP_SCRIPT%" nopause
) else (
    echo [ERROR] Backup script not found: "%BACKUP_SCRIPT%"
    call :log_transaction "BACKUP" "Backup script not found at %BACKUP_SCRIPT%" "FAILED"
)
echo.
echo ==============================================================================
pause
goto :menu

:view_log
cls
echo ==============================================================================
echo                         OPENING TRANSACTION LOG
echo Log file: %LOG_FILE%
echo ==============================================================================
if not exist "%LOG_FILE%" (
    echo [INFO] Log file does not exist yet. Creating empty log file...
    type nul > "%LOG_FILE%"
)
echo Opening skills_transactions.txt in default text editor...
start "" "%LOG_FILE%"
goto :menu

:generate_summary
cls
echo ==============================================================================
echo              AUTO-GENERATE SKILLS SUMMARY [from SKILL.md files]
echo ==============================================================================
set "GEN_SCRIPT=%SCRIPT_DIR%generate_summary.bat"
if exist "%GEN_SCRIPT%" (
    call "%GEN_SCRIPT%" nopause
) else (
    echo [ERROR] Generator script not found: "%GEN_SCRIPT%"
)
echo.
echo ==============================================================================
pause
goto :menu

:view_summary
cls
echo ==============================================================================
echo                         OPENING SKILLS SUMMARY GUIDE
echo File: %SUMMARY_FILE%
echo ==============================================================================
if not exist "%SUMMARY_FILE%" (
    echo [ERROR] %SUMMARY_FILE% not found. Run [G] to generate it first.
    pause
    goto :menu
)
echo Opening SKILLS_SUMMARY.txt in default text editor...
start "" "%SUMMARY_FILE%"
goto :menu

:add_skill
cls
echo ==============================================================================
echo                       ADD NEW SKILL [GitHub / Local]
echo ==============================================================================
set "ADD_SCRIPT=%SCRIPT_DIR%add_skill.ps1"
if not exist "%ADD_SCRIPT%" (
    echo [ERROR] Helper script not found: "%ADD_SCRIPT%"
    pause
    goto :menu
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%ADD_SCRIPT%" -ActiveDir "%ACTIVE_DIR%" -DisabledDir "%DISABLED_DIR%" -LogFile "%LOG_FILE%"
if !errorlevel!==0 call :offer_summary_update
echo.
echo ==============================================================================
pause
goto :menu

:rename_skill
cls
echo ==============================================================================
echo                               RENAME A SKILL
echo ==============================================================================
set "OPS_SCRIPT=%SCRIPT_DIR%manage_skill_ops.ps1"
if not exist "%OPS_SCRIPT%" (
    echo [ERROR] Helper script not found: "%OPS_SCRIPT%"
    pause
    goto :menu
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%OPS_SCRIPT%" -Action Rename -ActiveDir "%ACTIVE_DIR%" -DisabledDir "%DISABLED_DIR%" -LogFile "%LOG_FILE%"
if !errorlevel!==0 call :offer_summary_update
echo.
echo ==============================================================================
pause
goto :menu

:remove_skill
cls
echo ==============================================================================
echo                               REMOVE A SKILL
echo ==============================================================================
set "OPS_SCRIPT=%SCRIPT_DIR%manage_skill_ops.ps1"
if not exist "%OPS_SCRIPT%" (
    echo [ERROR] Helper script not found: "%OPS_SCRIPT%"
    pause
    goto :menu
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%OPS_SCRIPT%" -Action Remove -ActiveDir "%ACTIVE_DIR%" -DisabledDir "%DISABLED_DIR%" -LogFile "%LOG_FILE%"
if !errorlevel!==0 call :offer_summary_update
echo.
echo ==============================================================================
pause
goto :menu

:offer_summary_update
echo.
set "UPD_SUM="
set /p "UPD_SUM=Update SKILLS_SUMMARY.txt now? [Y/N]: "
if /i "!UPD_SUM!"=="Y" (
    if exist "%SCRIPT_DIR%generate_summary.bat" (
        echo.
        call "%SCRIPT_DIR%generate_summary.bat" nopause
    ) else (
        echo [ERROR] generate_summary.bat not found.
    )
)
exit /b

:log_transaction
set "LOG_TIME=%DATE% %TIME%"
echo [!LOG_TIME!] [%~1] %~2 [%~3] >> "%LOG_FILE%"
powershell -NoProfile -Command "$p = '%LOG_FILE%'; if (Test-Path -LiteralPath $p) { $c = Get-Content -LiteralPath $p; if ($c.Count -gt 100) { $c[-100..-1] | Set-Content -LiteralPath $p } }" >nul 2>&1
exit /b
