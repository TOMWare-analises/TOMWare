# Scripts

## Hybrid framework, on Windows

| Script | Role |
|--------|------|
| `Build-Framework.ps1` | Builds `TOMWare.dll`. With `-IncludeX86`, also writes `x86\Release\TOMWare32.dll`. Compiles the first-test oracles when `cl.exe` is on the prompt. |
| `Test-FrameworkReady.ps1` | Checks Python, Pin, the DLL, and `EvasiveMalwareSim.exe`. With `-Sample`, reports whether that PE is x86 or x64. Does not run Pin. |

The step-by-step guide is the root [README.md](../README.md#how-to-run-the-framework-step-by-step).

## Guest helpers

The other PowerShell and CMD files are VM helpers (`C:\TOMWare\scripts`). They write local dumps under `experiment/apps/local/` (legacy guest path: `Resultados\`).

Published tables are not here. They live in `experiment/results/`.

| Need | Use instead |
|------|-------------|
| 9 000-run host campaign | `experiment/scripts/host/Run-HostCampaign.ps1` |
| N=10 oracles | `experiment/validation/scripts/Run-Oracles.ps1` |
| TestRecoverWork and five Table-9 recaptures | `experiment/validation/scripts/Run-CtrlProgress.ps1` |

Keep these filenames: older examples and the guest still call `.\scripts\run-sample.ps1` and `.\scripts\r2-*.ps1`.
