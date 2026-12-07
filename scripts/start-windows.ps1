[CmdletBinding()]
param([ValidateSet('qwen3:8b', 'qwen3:4b')][string]$Model = 'qwen3:8b')
$ErrorActionPreference = 'Stop'

$names = 'Path', 'OLLAMA_HOST', 'GOOSE_PROVIDER', 'GOOSE_MODEL', 'GOOSE_MODE'
$previous = @{}
foreach ($name in $names) { $previous[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
try {
    $env:Path += ";$env:LOCALAPPDATA\Programs\Ollama;$env:USERPROFILE\.local\bin"
    $env:OLLAMA_HOST = 'http://127.0.0.1:11434'
    $env:GOOSE_PROVIDER = 'ollama'
    $env:GOOSE_MODEL = $Model
    $env:GOOSE_MODE = 'approve'

    $ollama = Get-Command ollama -CommandType Application -ErrorAction SilentlyContinue
    $goose = Get-Command goose -CommandType Application -ErrorAction SilentlyContinue
    if (-not $ollama -or -not $goose) { throw 'Install goose and Ollama first: .\scripts\setup-windows.ps1' }

    & $ollama.Source show $Model
    if ($LASTEXITCODE -ne 0) { throw "Start Ollama and run: ollama pull $Model" }
    & $goose.Source session
    if ($LASTEXITCODE -ne 0) { throw "goose session exited with code $LASTEXITCODE." }
} finally {
    foreach ($name in $names) { [Environment]::SetEnvironmentVariable($name, $previous[$name], 'Process') }
}
