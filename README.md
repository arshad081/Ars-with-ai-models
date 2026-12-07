# goose + Ollama starter

Install and run the **goose CLI with a local Ollama model** on native Windows 10/11 or Ubuntu. Local inference needs no API key, cloud account, or per-token payment. Installation and the first model download need internet access. The scripts do not set a global goose provider or change your execution policy.

| Model | Download | When to use it |
| --- | ---: | --- |
| [`qwen3:8b`](https://ollama.com/library/qwen3:8b) (default) | 5.2 GB | Try this first if your machine has enough memory. |
| [`qwen3:4b`](https://ollama.com/library/qwen3:4b) | 2.5 GB | Use on a lower-memory machine; expect less reliable tool calls and coding results. |

Both tags support tool calling. The download size is not the RAM requirement; model execution needs additional memory. CPU inference is possible but can be slow. Keep several GB of extra disk space for the apps and temporary files.

## Windows (PowerShell)

Open PowerShell in the repository folder and run:

```powershell
.\scripts\setup-windows.ps1
.\scripts\start-windows.ps1
```

Setup uses the official Ollama Windows installer and the official goose PowerShell installer if the CLIs are missing. Complete any installer dialogs. If the goose installer opens configuration, choose **Manual Configuration → Ollama** and select `qwen3:8b` (or `qwen3:4b` if you chose it). The launch script selects the local provider for this session even if another provider was previously configured.

For the smaller model:

```powershell
.\scripts\setup-windows.ps1 -Model qwen3:4b
.\scripts\start-windows.ps1 -Model qwen3:4b
```

If scripts are restricted on your machine, follow your organization's policy. You can install [Ollama for Windows](https://ollama.com/download/windows) using its graphical installer and install the [goose CLI](https://goose-docs.ai/docs/getting-started/installation) using the documented Git Bash option, then follow the manual launch steps below.

## Ubuntu (Bash)

Open a terminal in the repository folder. Install the download and archive tools if needed:

```bash
sudo apt update
sudo apt install -y curl ca-certificates tar bzip2 zstd
bash scripts/setup-ubuntu.sh
bash scripts/start-ubuntu.sh
```

Setup uses the official upstream installers if the CLIs are missing. The Ollama installer may ask for `sudo`; run the starter script as your normal user. If Ollama is not running after install, run `ollama serve` in a separate terminal and rerun setup.

For the smaller model:

```bash
bash scripts/setup-ubuntu.sh qwen3:4b
bash scripts/start-ubuntu.sh qwen3:4b
```

## Verify it works

1. Run `goose --version` and `ollama list` in a fresh terminal. The selected model should appear in the list. On Ubuntu, run `export PATH="$HOME/.local/bin:$PATH"` if `goose` is not found.
2. From the repository folder, start goose with the platform script. Enter `Reply only with LOCAL_OK. Do not use tools.` A response confirms the session can generate text; it does not prove tool calling works.
3. To try tool calling, enter `If a file-reading tool is available, read README.md and report its first heading. Do not edit anything.` Review any approval prompt. If no tool is available, use `goose configure` to enable the Developer extension only if you need it. Small models can answer without calling a tool, so look for an actual tool invocation.

The launchers use manual approval mode and target `127.0.0.1:11434`. Approval is not a sandbox. Start in a folder you mean to share with goose, and review any tool calls. Previously configured extensions still apply and may use the network independently of Ollama. On managed devices, use only approved software and do not use these scripts to bypass organizational controls.

## Manual launch or troubleshooting

- **Cannot connect:** Open Ollama from the Windows Start menu; on Ubuntu, start `ollama serve` if no Ollama service is running. Keep the API on loopback; don't expose port `11434` to the network.
- **Model not found:** Run `ollama pull qwen3:8b` (or `ollama pull qwen3:4b`) against your local Ollama server. Use the exact same tag when launching goose.
- **Slow or out of memory:** Try the `4b` tag, close other memory-heavy processes, and start a short fresh session.
- **PATH:** If needed, open a fresh terminal after installation. The default goose location is `$HOME/.local/bin` on Ubuntu and `%USERPROFILE%\.local\bin` on Windows.
- **No setup script:** After installing both CLIs from their official docs, pull the model and run the following in a dedicated terminal. Close it afterward to discard the temporary environment settings.

PowerShell:

```powershell
$env:Path += ";$env:USERPROFILE\.local\bin"
$env:OLLAMA_HOST = 'http://127.0.0.1:11434'
ollama pull qwen3:8b
$env:GOOSE_PROVIDER = 'ollama'
$env:GOOSE_MODEL = 'qwen3:8b'
$env:GOOSE_MODE = 'approve'
goose session
```

Bash:

```bash
export PATH="$HOME/.local/bin:$PATH"
export OLLAMA_HOST=http://127.0.0.1:11434
ollama pull qwen3:8b
GOOSE_PROVIDER=ollama GOOSE_MODEL=qwen3:8b GOOSE_MODE=approve goose session
```

## GitHub and checks

This repository contains no model weights, API credentials, or machine-specific goose configuration. GitHub Actions checks Bash and PowerShell syntax separately. The **Ubuntu install and inference** workflow runs the Ubuntu setup script on a fresh Ubuntu 24.04 runner, downloads `qwen3:4b`, and uses the launcher in noninteractive smoke-test mode to check one local model response. It does not test the interactive UI or tool calling. The installers track upstream releases rather than pinning versions; review official installers before using them on managed devices.

To publish an existing local copy, [create an empty GitHub repository](https://github.com/new) under your chosen account or organization. Do not initialize it with a README. From this folder, run:

```sh
git remote add origin https://github.com/YOUR-OWNER/goose-ollama-starter.git
git push -u origin main
```

## References

- goose: [Install the CLI](https://goose-docs.ai/docs/getting-started/installation), [Ollama provider](https://goose-docs.ai/docs/getting-started/providers), [environment variables](https://goose-docs.ai/docs/guides/environment-variables), [approval modes](https://goose-docs.ai/docs/guides/managing-tools/goose-permissions), [CLI commands](https://goose-docs.ai/docs/guides/goose-cli-commands)
- Ollama: [Windows](https://docs.ollama.com/windows), [Linux installer](https://ollama.com/download/linux), [quickstart](https://docs.ollama.com/quickstart)
