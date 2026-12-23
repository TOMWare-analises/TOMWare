# TOMWare.M — Mitigating Anti-Instrumentation Techniques in DBI Environments

**TOMWare.M** (*Transparency and Overhead Measurement for Malware*) is a modular Intel **Pin** pintool plus hybrid orchestrator for Windows **x64/x86**. It applies a **policy layer** (hide / pass / record) for anti-DBI transparency across **19** taxonomy leaves and partial anti-VM surfaces, with wall-clock overhead reporting.

Repositories:

- Hybrid tree: [https://github.com/TOMWare-analises/tomware-hibrid](https://github.com/TOMWare-analises/tomware-hibrid) (default branch `main`)
- Development tree: [https://github.com/TOMWare-analises/TOMWare](https://github.com/TOMWare-analises/TOMWare) (framework branch `phd-v2-framework`)

This README is the hybrid-framework guide. On `TOMWare`, branch `main` is the older tree (31-PE / Access campaigns) and does **not** contain `framework/`.

Research and execution are **Windows only**. The MSVC Pin kit, Visual Studio, the DLLs, and the `.exe` files do not run on Linux or macOS. Use Windows 10/11 x64, preferably the lab VM.

**Start with the Windows steps:** [How to run the framework](#how-to-run-the-framework-step-by-step).

---

## 1. Structure of this README / repository

| Path | Role |
|------|------|
| `TOMWare/` | Pintool C++ sources (`TOMWare.vcxproj`) — [TOMWare/README.md](TOMWare/README.md) |
| `framework/` | Hybrid orchestrator + static triage — [framework/README.md](framework/README.md) |
| `pin/` | Unpack Intel Pin 3.28 here — [pin/README.md](pin/README.md) |
| `docs/` | Artifact docs (getting started, claims, architecture, modules, security, related work) |
| `experiment/` | Oracles, protocol, **published** tables under `experiment/results/` |
| `samples/` | Benign / infected corpus (infected: VM only) |
| `archive/` | Zip copies of the samples and results already in this checkout |
| `EmptyPinTool/` / `FidelityProbe/` | Baseline ladder / fidelity counters |

Nested `TOMWare/TOMWare` is the VS project, not a second clone.

---

## 2. Documentation checks

| Check | Scope in this repository |
|-------|--------------------------|
| **Available** | Stable repo + this README section order |
| **Runnable** | Dependencies, install, [minimal test](#7-minimal-test) |
| **Documented sources** | Modular sources + [TOMWare/README.md](TOMWare/README.md), [docs/MODULES.md](docs/MODULES.md) |
| **Claims** | Claims and commands in [docs/CLAIMS.md](docs/CLAIMS.md) |

---

## 3. Basic information

| Layer | Spec |
|-------|------|
| Host | VT-x/AMD-V; ≥16 GB RAM recommended |
| Guest VM | Windows 10/11 **x64**; ≥4 vCPU; 6–8 GB RAM; snapshot per sample |
| Runtime | Pin **3.28.98749** MSVC; `TOMWare.dll` / `TOMWare32.dll` |
| Entry knobs | `-ms` / `-mt` / `-mo` / `-da` (v2); legacy `-dd/-de/-dp/-dm/-do` for ablation |

Architecture (Pin motor vs policy DLL vs orchestrator): [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

---

## 4. Dependencies

| Dependency | Version / note |
|------------|----------------|
| Intel Pin | **3.28.98749** MSVC Windows → `pin\pin.exe` |
| Visual Studio | 2019/2022, toolset **v142**, Windows SDK ≥ 10.0.19041 (to build) |
| Python | **3.x** (`framework/tomware_orchestrator.py`) |
| Hypervisor | VMware / VirtualBox (malware isolation) |

Optional installer mirror: [Google Drive — Installers](https://drive.google.com/drive/folders/18bq-fFzjVcBa1-KuJIoL5KAmS_AHkAtB?usp=sharing). Prefer official Pin/VS downloads when possible.

CI builds DLLs: `.github/workflows/build-and-validate-v2.yml` (artifact `tomware-v2-win64-artifacts`).

---

## 5. Security

Isolated VM; **no network** for infected samples; AMSI/AV are **out of** anti-DBI scope. Details: [docs/SECURITY.md](docs/SECURITY.md).

The first test in this guide uses only the benign oracle `EvasiveMalwareSim.exe`. A sample from `samples/infected/` runs only on the isolated VM, with no network.

---

## 6. Installation

The full install, in the order the framework requires, is in [How to run the framework](#how-to-run-the-framework-step-by-step). Summary:

```powershell
git clone https://github.com/TOMWare-analises/tomware-hibrid.git
cd tomware-hibrid
# 1. Unpack Pin 3.28 into pin\  (Pin headers are required to compile)
# 2. Build TOMWare.dll as Release | x64
# 3. Build EvasiveMalwareSim.exe — this .exe is not in git
```

On `TOMWare`, `git clone` without `-b phd-v2-framework` downloads `main`, which does not contain the orchestrator.

---

## 7. Minimal test

The minimal test is step 8 of the [step-by-step guide](#how-to-run-the-framework-step-by-step): the orchestrator on `EvasiveMalwareSim.exe`, with no malware.

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\experiment\apps\oracles\EvasiveMalwareSim.exe `
  --sample-args="--profile packer" `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --out-dir .\hybrid_results
```

Before that command, `EvasiveMalwareSim.exe` must already be built. The file is not in the repository.

---

## How to run the framework, step by step

The framework runs two phases on a Windows PE: static triage, then two dynamic rounds (Pin with no countermeasure, then Pin with the TOMWare policy). The entry point is `framework/tomware_orchestrator.py`.

Do every step on **Windows 10/11 x64**. Open **PowerShell** at the repository root. Build in Visual Studio or in the **x64 Native Tools Command Prompt for VS 2022**. Pin, the DLLs, and the oracles `EvasiveMalwareSim` / `TestTaxonomySuite` are **not** in git.

`pin.exe` and `TOMWare.dll` are Windows binaries. The research run stays in Windows PowerShell.

### Step 1 — Clone the framework repository

```powershell
git clone https://github.com/TOMWare-analises/tomware-hibrid.git
cd tomware-hibrid
```

To use the development tree instead:

```powershell
git clone -b phd-v2-framework https://github.com/TOMWare-analises/TOMWare.git
cd TOMWare
```

Until that framework branch contains this Windows guide, clone the branch that does:

```powershell
git clone -b cursor/english-repository-e2ba https://github.com/TOMWare-analises/TOMWare.git
cd TOMWare
```

Confirm that the orchestrator is in the tree:

```powershell
Test-Path .\framework\tomware_orchestrator.py
Test-Path .\framework\tomware_static_triage.py
```

Both commands must return `True`.

### Step 2 — Unpack Intel Pin 3.28

Download the **Pin 3.28.98749 MSVC** kit for Windows and unpack its contents directly into `pin\`, so that `pin\pin.exe` exists. Details: [pin/README.md](pin/README.md).

```powershell
Test-Path .\pin\pin.exe
```

Do this **before** compiling. `TOMWare.vcxproj` includes the headers from `pin\`.

### Step 3 — Check Python 3 on Windows

In PowerShell:

```powershell
py -3 --version
```

If `py` is missing, use `python --version`. Later steps use `py -3`. The orchestrator and the static triage use only the standard library. `requirements.txt` lists optional packages for the analysis scripts. Install Python 3 for Windows if neither command responds.

### Step 4 — Build `TOMWare.dll` (x64)

Open `TOMWare.sln` in Visual Studio, keep toolset **v142** if the IDE offers an upgrade, choose **Release | x64**, and build.

From the command line, with the MSBuild that ships with Visual Studio:

```powershell
& "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" `
  TOMWare.sln /p:Configuration=Release /p:Platform=x64
```

If Visual Studio is not the Community edition, change the `MSBuild.exe` path. The project writes the DLL to:

```text
x64\Release\TOMWare.dll
```

```powershell
Test-Path .\x64\Release\TOMWare.dll
```

A rebuilt DLL is **not** the DLL from the legacy campaigns (SHA-256 prefix `4BBC6270`). For the hybrid framework, use the DLL you just built, or the DLL from the CI artifact below.

### Step 5 — Build `TOMWare32.dll` (x86 samples only)

Skip this step on the first x64 test.

```powershell
& "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" `
  TOMWare.sln /p:Configuration=Release /p:Platform=x86
New-Item -ItemType Directory -Force -Path .\x86\Release | Out-Null
Copy-Item .\Win32\Release\TOMWare.dll .\x86\Release\TOMWare32.dll -Force
Test-Path .\x86\Release\TOMWare32.dll
```

The solution maps `Release | x86` to the project platform `Win32`. The build output is `Win32\Release\TOMWare.dll`; the orchestrator looks for `x86\Release\TOMWare32.dll`.

### Step 6 — Build the oracle for the first test

`experiment\apps\oracles\EvasiveMalwareSim.exe` is **not** in git. Open the **x64 Native Tools Command Prompt for VS 2022**, go to the repository root, and build:

```bat
cl /O2 /MD /Oi- /EHsc /W3 /nologo experiment\apps\src\EvasiveMalwareSim\EvasiveMalwareSim.cpp /Fe:experiment\apps\oracles\EvasiveMalwareSim.exe /link psapi.lib winmm.lib advapi32.lib iphlpapi.lib
```

```powershell
Test-Path .\experiment\apps\oracles\EvasiveMalwareSim.exe
```

This binary is a lab simulator, not a malware sample. It can run on the host to validate the install.

For the taxonomy test (step 10), also build, in the same prompt:

```bat
cl /O2 /MD /Oi- /EHsc /W3 /nologo experiment\apps\src\TestTaxonomySuite\TestTaxonomySuite.cpp /Fe:experiment\apps\oracles\TestTaxonomySuite.exe /link psapi.lib winmm.lib
```

### Step 7 — Check the four files

At the repository root:

```powershell
.\scripts\Test-FrameworkReady.ps1
```

The script must finish with `Preflight passed`. If it reports a missing file, the orchestrator stops with exit code 2.

A shorter manual check is:

```powershell
@(
  ".\pin\pin.exe",
  ".\x64\Release\TOMWare.dll",
  ".\experiment\apps\oracles\EvasiveMalwareSim.exe",
  ".\framework\tomware_orchestrator.py"
) | ForEach-Object { "$_ -> $(Test-Path $_)" }
```

All four must print `True`.

To build the DLL and the oracles from one script, after Pin is unpacked:

```powershell
.\scripts\Build-Framework.ps1
```

Run that script from the **x64 Native Tools Command Prompt for VS 2022** if you also want it to compile `EvasiveMalwareSim.exe`. Add `-IncludeX86` when you need `TOMWare32.dll`.

Alternative to a local build: workflow `.github/workflows/build-and-validate-v2.yml` publishes artifact `tomware-v2-win64-artifacts` with both DLLs and the built oracles. Copy `TOMWare.dll` to `x64\Release\` and `EvasiveMalwareSim.exe` to `experiment\apps\oracles\`.

### Step 8 — First framework run

Still at the root, in PowerShell:

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\experiment\apps\oracles\EvasiveMalwareSim.exe `
  --sample-args="--profile packer" `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --out-dir .\hybrid_results
```

What the program does, in order:

1. Checks that the sample, `pin.exe`, and the DLL exist.
2. Runs static PE triage (architecture, entropy, packer hints) and recommends `-ms` / `-mt` / `-mo`.
3. Chooses the modules. Without `--modules`, it uses the triage recommendation; if there is no recommendation, it enables all three.
4. **Round 1:** Pin with the DLL and only `-q` (modules off).
5. **Round 2:** Pin with the chosen modules, plus `-mc` and `-mcf` for telemetry.
6. Cross-checks the oracle gates, prints wall-clock overhead, and writes the report.

Each round has a default timeout of **30 seconds**. To change it:

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\experiment\apps\oracles\EvasiveMalwareSim.exe `
  --sample-args="--profile packer" `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --out-dir .\hybrid_results `
  --timeout 60
```

### Step 9 — Read the result

With `--sample-args="--profile packer"`, this run writes:

```text
hybrid_results\EvasiveMalwareSim_packer_hybrid_report.json
hybrid_results\EvasiveMalwareSim_packer_phase2_events.json
```

In the report, read `overhead_wall_clock` (lab time of round 1 against round 2) and `evasion_verdict`. Lab wall-clock is not the virtual clock the sample sees under `-mo`.

A completed first run means both rounds finish, the terminal writes the report, and the process exits with code 0. Exit codes:

| Code | Meaning |
|------|---------|
| 0 | Rounds finished, oracle stdout readable, telemetry present |
| 2 | Sample, Pin, or DLL path missing |
| 3 | Static triage failed |
| 4 | x86 sample and `TOMWare32.dll` not found |
| 5 | Unknown token in `--modules` |
| 10 | Timeout in round 1 or round 2 |
| 11 | Unexpected Pin or process exit code |
| 12 | Oracle stdout missing `PROFILE` / `PAYLOAD` |
| 13 | `-mcf` telemetry file missing after round 2 |

Do not copy into the paper a time or a verdict that this run did not print.

### Step 10 — Other runs of the same framework

Structural module only, oracle anti-VM profile:

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\experiment\apps\oracles\EvasiveMalwareSim.exe `
  --sample-args="--profile antivm" `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --modules="Transp-Structural" `
  --out-dir .\hybrid_results
```

`--modules` accepts `Transp-Structural`, `Transp-Temporal`, `Overhead`, or `-ms`, `-mt`, `-mo`, `-da`. `-da` enables the three v2 modules.

x86 sample, after step 5. In the **x86 Native Tools Command Prompt for VS 2022**:

```bat
cl /O2 /MD /Oi- /EHsc /W3 /nologo experiment\apps\src\EvasiveMalwareSim\EvasiveMalwareSim.cpp /Fe:experiment\apps\oracles\EvasiveMalwareSim32.exe /link psapi.lib winmm.lib advapi32.lib iphlpapi.lib
```

Then:

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\experiment\apps\oracles\EvasiveMalwareSim32.exe `
  --sample-args="--profile packer" `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --tomware-dll32 .\x86\Release\TOMWare32.dll `
  --out-dir .\hybrid_results32
```

Taxonomy smoke test, without the orchestrator, after building `TestTaxonomySuite.exe`:

```powershell
.\pin\pin.exe -t .\x64\Release\TOMWare.dll -da -q -- .\experiment\apps\oracles\TestTaxonomySuite.exe
```

### Step 11 — Real sample, VM only

Do not run `samples/infected/` on a host with network access. On the isolated VM, with no network and a clean snapshot:

1. Extract the `.zip` with the password in `samples\infected\password.txt`.
2. Restore the snapshot between one sample and the next.
3. Run the same orchestrator, changing `--sample` to the extracted `.exe`, and omit `--sample-args` if the sample takes no arguments.
4. If a round exceeds the default 30 seconds, repeat with a larger `--timeout` and record the value used.
5. Copy `hybrid_results\` out of the VM **before** restoring the snapshot.

Versioned benign sample. This file is the x64 binary in `samples\benign\`. The other 16 files in that folder are x86 and need `TOMWare32.dll` from step 5:

```powershell
py -3 .\framework\tomware_orchestrator.py `
  --sample .\samples\benign\FAEC71CBEC895076A56FEF148474EF9E32DEC8B4FB13DB771A71CB205BE2665F.exe `
  --pin .\pin\pin.exe `
  --tomware-dll .\x64\Release\TOMWare.dll `
  --out-dir .\hybrid_results
```

Check the architecture before a run:

```powershell
.\scripts\Test-FrameworkReady.ps1 -Sample .\samples\benign\4D6937E8D7D58CD1D9224A11E48549A08505836EFABD6FED17A67D42466265BB.exe
```

That second sample is x86. The preflight fails until `x86\Release\TOMWare32.dll` exists.

The already published 31-PE and Access campaign tables remain in `experiment\results\`. They are not the output of this orchestrator. Do not mix those cells with a new `*_hybrid_report.json`.

### Zip packages

Samples and results from this checkout are organized in [`archive/`](archive/README.md):

* `archive/samples/` — 31-PE benign files and the infected zips, in two volumes
* `archive/results/` — 17+14 corpus, oracles, the 9,000-run campaign, and the 2026-12-18 sample stratum
* `archive/corpus/freeze_3133_hashes.csv` — freeze hash list
* `archive/SHA256SUMS.txt` — package hashes

Windows extraction: [archive/README.md](archive/README.md). The N=3133 freeze results and the binaries of the 3161 corpus samples are not in this checkout; the hash list does not replace those files.

---

## 8. Experiments

Principal claims (19/19 `-da`, orthogonality, 0% FP, dual-arch, overhead wall-clock, anti-VM under `-ms`): **[docs/CLAIMS.md](docs/CLAIMS.md)**.

Related work (pinVMShield, Park & Park, Arancino BLOQUEIO): [docs/RELATED_WORK.md](docs/RELATED_WORK.md).

### Legacy campaigns

Historical 31-PE / Access measured tables remain under [`experiment/results/`](experiment/results/). Campaign DLL SHA-256 prefix **`4BBC6270`** (not in git). **Do not change** `SkewMask.cpp`. Do not mix 31-PE / 10 s cells with the 100-PE / 9,000-run campaign. See [`experiment/README.md`](experiment/README.md).

---

## 9. License

Academic / research distribution — see [`LICENSE`](LICENSE). Intel Pin has its own license under `pin/licensing/` after unpack.
