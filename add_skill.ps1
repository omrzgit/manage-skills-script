param(
    [Parameter(Mandatory=$true)]
    [string]$ActiveDir,

    [Parameter(Mandatory=$true)]
    [string]$DisabledDir,

    [Parameter(Mandatory=$true)]
    [string]$LogFile
)

function Write-TxLog {
    param([string]$Tag, [string]$Message, [string]$Status)
    $timeStr = (Get-Date).ToString("ddd MM/dd/yyyy HH:mm:ss.ff")
    $logLine = "[$timeStr] [$Tag] $Message [$Status]"
    Add-Content -LiteralPath $LogFile -Value $logLine -Encoding UTF8
    if (Test-Path -LiteralPath $LogFile) {
        $lines = Get-Content -LiteralPath $LogFile
        if ($lines.Count -gt 100) {
            $lines[-100..-1] | Set-Content -LiteralPath $LogFile -Encoding UTF8
        }
    }
}

function Copy-SkillFolder {
    param([string]$Source, [string]$Destination)
    if (Test-Path -LiteralPath $Destination) {
        Remove-Item -LiteralPath $Destination -Recurse -Force
    }
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Get-ChildItem -LiteralPath $Source -Force | Where-Object { $_.Name -ne ".git" } | ForEach-Object {
        $target = Join-Path $Destination $_.Name
        if ($_.PSIsContainer) {
            Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force
        } else {
            Copy-Item -LiteralPath $_.FullName -Destination $target -Force
        }
    }
}

Write-Host ""
$rawInput = Read-Host "Enter GitHub repo URL or local folder path (or press Enter to cancel)"
if ([string]::IsNullOrWhiteSpace($rawInput)) {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit 2
}

$sourceInput = $rawInput.Trim().Trim('"').Trim("'")
$isUrl = $false
if ($sourceInput -match '^(https?://|git@|ssh://)' -or $sourceInput -match '^github\.com/') {
    $isUrl = $true
    if ($sourceInput -match '^github\.com/') {
        $sourceInput = "https://$sourceInput"
    }
}

$tempDir = $null
$searchRoot = $null
$rootSkillName = $null

try {
    if ($isUrl) {
        $gitCmd = Get-Command git -ErrorAction SilentlyContinue
        if (-not $gitCmd) {
            Write-Host "[ERROR] 'git' is not installed or not in PATH." -ForegroundColor Red
            exit 1
        }

        $cleanUrl = $sourceInput.TrimEnd('/')
        $repoSegment = ($cleanUrl -replace '\.git$', '') -split '/' | Select-Object -Last 1
        $rootSkillName = if ($repoSegment) { $repoSegment } else { "custom-skill" }

        $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy_skill_" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
        Write-Host ""
        Write-Host "Shallow-cloning repository..." -ForegroundColor Cyan
        & git clone --depth 1 $sourceInput $tempDir
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $tempDir)) {
            Write-Host "[ERROR] Failed to clone repository: $sourceInput" -ForegroundColor Red
            Write-TxLog -Tag "ADD" -Message "Failed cloning '$sourceInput'" -Status "FAILED"
            exit 1
        }
        $searchRoot = $tempDir
    } else {
        if (-not (Test-Path -LiteralPath $sourceInput -PathType Container)) {
            Write-Host "[ERROR] Local folder not found: $sourceInput" -ForegroundColor Red
            exit 1
        }
        $searchRoot = (Resolve-Path -LiteralPath $sourceInput).Path
        $rootSkillName = Split-Path -Path $searchRoot -Leaf
    }

    # Auto-detect every folder containing SKILL.md (root, skills/*, .agents/skills/*, or nested)
    $skillFiles = Get-ChildItem -LiteralPath $searchRoot -Filter "SKILL.md" -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object {
            $rel = $_.FullName.Substring($searchRoot.Length)
            $rel -notmatch '([\\/]\.git[\\/]|[\\/]node_modules[\\/]|[\\/]\.venv[\\/])'
        }

    $detected = @()
    $seenDirs = @{}
    foreach ($file in $skillFiles) {
        $dirPath = $file.Directory.FullName
        if ($seenDirs.ContainsKey($dirPath)) { continue }
        $seenDirs[$dirPath] = $true

        $isRoot = ($dirPath.TrimEnd('\', '/') -ieq $searchRoot.TrimEnd('\', '/'))
        $skillName = if ($isRoot) { $rootSkillName } else { $file.Directory.Name }
        $relPath = if ($isRoot) { "." } else { $dirPath.Substring($searchRoot.Length).TrimStart('\', '/') }

        $detected += [PSCustomObject]@{
            Name = $skillName
            Path = $dirPath
            RelPath = $relPath
        }
    }

    $detected = @($detected | Sort-Object Name)

    if ($detected.Count -eq 0) {
        Write-Host ""
        Write-Host "[!] No skill folders containing SKILL.md were found in '$sourceInput'." -ForegroundColor Yellow
        exit 2
    }

    Write-Host ""
    Write-Host "Detected $($detected.Count) skill(s):" -ForegroundColor Green
    for ($i = 0; $i -lt $detected.Count; $i++) {
        $idx = $i + 1
        Write-Host "  [$idx] $($detected[$i].Name)  ($($detected[$i].RelPath))"
    }
    Write-Host ""

    $selected = @()
    if ($detected.Count -eq 1) {
        $confirm = Read-Host "Install '$($detected[0].Name)'? [Y/N] (default Y)"
        if ([string]::IsNullOrWhiteSpace($confirm) -or $confirm.Trim() -match '^(y|yes)$') {
            $selected = @($detected[0])
        } else {
            Write-Host "Cancelled." -ForegroundColor Yellow
            exit 2
        }
    } else {
        $selInput = Read-Host "Select skill number(s) (e.g. 1,3), ALL, or C to cancel"
        if ([string]::IsNullOrWhiteSpace($selInput) -or $selInput.Trim() -match '^(c|cancel|0)$') {
            Write-Host "Cancelled." -ForegroundColor Yellow
            exit 2
        }
        if ($selInput.Trim() -match '^(all|a)$') {
            $selected = $detected
        } else {
            $tokens = $selInput -split '[,\s]+' | Where-Object { $_ -ne '' }
            $chosenIdx = @{}
            foreach ($tok in $tokens) {
                $num = 0
                if ([int]::TryParse($tok, [ref]$num) -and $num -ge 1 -and $num -le $detected.Count) {
                    if (-not $chosenIdx.ContainsKey($num)) {
                        $chosenIdx[$num] = $true
                        $selected += $detected[$num - 1]
                    }
                } else {
                    Write-Host "  [!] Ignoring invalid selection: $tok" -ForegroundColor Yellow
                }
            }
            if ($selected.Count -eq 0) {
                Write-Host "No valid skills selected. Cancelled." -ForegroundColor Yellow
                exit 2
            }
        }
    }

    $installedCount = 0
    foreach ($skill in $selected) {
        $name = $skill.Name
        $activeTarget = Join-Path $ActiveDir $name
        $archivedTarget = Join-Path $DisabledDir $name

        $existsActive = Test-Path -LiteralPath $activeTarget
        $existsArchived = Test-Path -LiteralPath $archivedTarget

        if ($existsActive -or $existsArchived) {
            $locations = @()
            if ($existsActive) { $locations += "active\" }
            if ($existsArchived) { $locations += "archived\" }
            $locStr = $locations -join " and "

            Write-Host ""
            Write-Host "[WARNING] '$name' already exists in $locStr." -ForegroundColor Yellow
            $overwrite = Read-Host "Overwrite existing '$name' and install to active\? [Y/N]"
            if ([string]::IsNullOrWhiteSpace($overwrite) -or $overwrite.Trim() -notmatch '^(y|yes)$') {
                Write-Host "  [-] Skipped: $name" -ForegroundColor Yellow
                continue
            }
            if ($existsArchived) {
                Remove-Item -LiteralPath $archivedTarget -Recurse -Force
            }
        }

        Copy-SkillFolder -Source $skill.Path -Destination $activeTarget
        if (Test-Path -LiteralPath (Join-Path $activeTarget "SKILL.md")) {
            Write-Host "  [+] Installed to active\: $name" -ForegroundColor Green
            Write-TxLog -Tag "ADD" -Message "Installed '$name' from '$sourceInput' to active" -Status "SUCCESS"
            $installedCount++
        } else {
            Write-Host "  [!] Failed to copy '$name' to active\." -ForegroundColor Red
            Write-TxLog -Tag "ADD" -Message "Failed installing '$name' from '$sourceInput'" -Status "FAILED"
        }
    }

    Write-Host ""
    if ($installedCount -gt 0) {
        Write-Host "[DONE] Installed $installedCount skill(s) to active\." -ForegroundColor Green
        exit 0
    } else {
        Write-Host "[INFO] No skills were installed." -ForegroundColor Yellow
        exit 2
    }
} finally {
    if ($tempDir -and (Test-Path -LiteralPath $tempDir)) {
        Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
