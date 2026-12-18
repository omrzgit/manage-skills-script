param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("Rename", "Remove")]
    [string]$Action,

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

function Get-AllSkills {
    $items = @()
    if (Test-Path -LiteralPath $ActiveDir) {
        Get-ChildItem -LiteralPath $ActiveDir -Directory | Where-Object {
            Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
        } | Sort-Object Name | ForEach-Object {
            $items += [PSCustomObject]@{
                Name = $_.Name
                Path = $_.FullName
                State = "ACTIVE"
                ParentDir = $ActiveDir
                FolderLabel = "active\"
            }
        }
    }
    if (Test-Path -LiteralPath $DisabledDir) {
        Get-ChildItem -LiteralPath $DisabledDir -Directory | Where-Object {
            Test-Path -LiteralPath (Join-Path $_.FullName "SKILL.md")
        } | Sort-Object Name | ForEach-Object {
            $items += [PSCustomObject]@{
                Name = $_.Name
                Path = $_.FullName
                State = "ARCHIVED"
                ParentDir = $DisabledDir
                FolderLabel = "archived\"
            }
        }
    }
    return @($items)
}

$skills = Get-AllSkills
if ($skills.Count -eq 0) {
    Write-Host ""
    Write-Host "[!] No skills found in active\ or archived\." -ForegroundColor Yellow
    exit 2
}

Write-Host ""
Write-Host "Available skills:" -ForegroundColor Cyan
for ($i = 0; $i -lt $skills.Count; $i++) {
    $idx = $i + 1
    $tag = "[$($skills[$i].State)]"
    Write-Host ("  [{0}] {1,-32} {2}" -f $idx, $skills[$i].Name, $tag)
}
Write-Host "  [0] Cancel"
Write-Host ""

$selRaw = Read-Host "Select skill number"
if ([string]::IsNullOrWhiteSpace($selRaw) -or $selRaw.Trim() -eq "0") {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit 2
}

$selNum = 0
if (-not [int]::TryParse($selRaw.Trim(), [ref]$selNum) -or $selNum -lt 1 -or $selNum -gt $skills.Count) {
    Write-Host "[ERROR] Invalid selection." -ForegroundColor Red
    exit 1
}

$target = $skills[$selNum - 1]

if ($Action -eq "Rename") {
    Write-Host ""
    $newRaw = Read-Host "Enter new name for '$($target.Name)' (or press Enter to cancel)"
    if ([string]::IsNullOrWhiteSpace($newRaw)) {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 2
    }
    $newName = $newRaw.Trim()

    $invalidChars = [System.IO.Path]::GetInvalidFileNameChars()
    if ($newName -in @(".", "..") -or ($newName.IndexOfAny($invalidChars) -ge 0)) {
        Write-Host "[ERROR] Invalid folder name: '$newName'" -ForegroundColor Red
        exit 1
    }

    if ($newName -ceq $target.Name) {
        Write-Host "[INFO] New name is identical to current name. Nothing changed." -ForegroundColor Yellow
        exit 2
    }

    $conflictActive = Test-Path -LiteralPath (Join-Path $ActiveDir $newName)
    $conflictArchived = Test-Path -LiteralPath (Join-Path $DisabledDir $newName)
    if (($conflictActive -or $conflictArchived) -and ($newName -ine $target.Name)) {
        Write-Host "[ERROR] A skill named '$newName' already exists in active\ or archived\." -ForegroundColor Red
        exit 1
    }

    $confirm = Read-Host "Rename '$($target.Name)' ($($target.FolderLabel)) to '$newName'? [Y/N]"
    if ([string]::IsNullOrWhiteSpace($confirm) -or $confirm.Trim() -notmatch '^(y|yes)$') {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 2
    }

    try {
        Rename-Item -LiteralPath $target.Path -NewName $newName -ErrorAction Stop
        Write-Host ""
        Write-Host "[+] Renamed '$($target.Name)' -> '$newName' in $($target.FolderLabel)" -ForegroundColor Green
        Write-TxLog -Tag "RENAME" -Message "Renamed '$($target.Name)' to '$newName' in $($target.FolderLabel)" -Status "SUCCESS"
        exit 0
    } catch {
        Write-Host "[ERROR] Failed to rename '$($target.Name)': $($_.Exception.Message)" -ForegroundColor Red
        Write-TxLog -Tag "RENAME" -Message "Failed renaming '$($target.Name)' to '$newName'" -Status "FAILED"
        exit 1
    }
}

if ($Action -eq "Remove") {
    Write-Host ""
    Write-Host "[WARNING] This will PERMANENTLY delete '$($target.Name)' from $($target.FolderLabel)." -ForegroundColor Yellow
    $confirm = Read-Host "Confirm permanent removal of '$($target.Name)'? [Y/N]"
    if ([string]::IsNullOrWhiteSpace($confirm) -or $confirm.Trim() -notmatch '^(y|yes)$') {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 2
    }

    try {
        Remove-Item -LiteralPath $target.Path -Recurse -Force -ErrorAction Stop
        Write-Host ""
        Write-Host "[-] Removed '$($target.Name)' from $($target.FolderLabel)" -ForegroundColor Green
        Write-TxLog -Tag "REMOVE" -Message "Removed '$($target.Name)' from $($target.FolderLabel)" -Status "SUCCESS"
        exit 0
    } catch {
        Write-Host "[ERROR] Failed to remove '$($target.Name)': $($_.Exception.Message)" -ForegroundColor Red
        Write-TxLog -Tag "REMOVE" -Message "Failed removing '$($target.Name)' from $($target.FolderLabel)" -Status "FAILED"
        exit 1
    }
}
