[CmdletBinding()]
param([ValidateSet('qwen3:8b', 'qwen3:4b')][string]$Model = 'qwen3:8b')
$ErrorActionPreference = 'Stop'

$oldPath = $env:Path
$oldHost = $env:OLLAMA_HOST
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
try {
    New-Item -ItemType Directory -Path $work | Out-Null
    $env:Path += ";$env:LOCALAPPDATA\Programs\Ollama;$env:USERPROFILE\.local\bin"
    $env:OLLAMA_HOST = 'http://127.0.0.1:11434'

    if (-not (Get-Command ollama -CommandType Application -ErrorAction SilentlyContinue)) {
        $installer = Join-Path $work 'OllamaSetup.exe'
        Invoke-WebRequest -Uri 'https://ollama.com/download/OllamaSetup.exe' -UseBasicParsing -OutFile $installer
        $result = Start-Process -FilePath $installer -Wait -PassThru
        if ($result.ExitCode -ne 0) { throw "Ollama installer exited with code $($result.ExitCode)." }
    }
    $ollama = (Get-Command ollama -CommandType Application).Source
    $ready = $false
    for ($i = 0; $i -lt 10; $i++) {
        if (Test-NetConnection -ComputerName 127.0.0.1 -Port 11434 -InformationLevel Quiet -WarningAction SilentlyContinue) {
            $ready = $true
            break
        }
        Start-Sleep -Seconds 1
    }
    if (-not $ready) { throw 'Start Ollama from the Start menu and rerun setup.' }
    & $ollama pull $Model
    if ($LASTEXITCODE -ne 0) { throw "Could not pull $Model." }

    if (-not (Get-Command goose -CommandType Application -ErrorAction SilentlyContinue)) {
        $installer = Join-Path $work 'download_cli.ps1'
        Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/aaif-goose/goose/main/download_cli.ps1' -UseBasicParsing -OutFile $installer
        # Use a child process so upstream installer environment changes stay isolated.
        $powershell = (Get-Process -Id $PID).Path
        & $powershell -NoProfile -File $installer
        if ($LASTEXITCODE -ne 0) { throw 'goose installer did not finish successfully. See the README for manual installation.' }
    }
    $goose = (Get-Command goose -CommandType Application).Source
    & $goose --version
    if ($LASTEXITCODE -ne 0) { throw 'goose CLI did not start successfully.' }
    Write-Host "Ready. Start with: .\scripts\start-windows.ps1 -Model $Model"
} finally {
    $env:Path = $oldPath
    $env:OLLAMA_HOST = $oldHost
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
