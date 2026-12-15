$ErrorActionPreference = "Stop"

# Do not accept the Windows WSL launcher (System32\bash.exe) as Git Bash.
$ProgramFilesX86 = [Environment]::GetFolderPath('ProgramFilesX86')
$Candidates = @(
    (Join-Path $env:ProgramFiles "Git\bin\bash.exe"),
    (Join-Path $env:ProgramFiles "Git\usr\bin\bash.exe"),
    (Join-Path $ProgramFilesX86 "Git\bin\bash.exe")
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }

$BashPath = $Candidates | Select-Object -First 1
if (-not $BashPath) {
    throw "Git Bash de Git for Windows no está disponible. Instale Git for Windows; no se utilizará C:\Windows\System32\bash.exe (WSL)."
}

$BashPath = (Resolve-Path -LiteralPath $BashPath).Path
if ($BashPath -match '\\Windows\\System32\\bash\.exe$') {
    throw "Se detectó el launcher WSL, no Git Bash."
}

Push-Location $PSScriptRoot
try {
    & $BashPath "tools/project-generator/bin/jp" @args
    $ExitCode = $LASTEXITCODE
    if ($null -eq $ExitCode) { $ExitCode = 1 }
    exit $ExitCode
}
finally {
    Pop-Location
}
