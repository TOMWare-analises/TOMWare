# TOMWare.M — Documentation plan

**Status:** applied. The landing page and the `docs/` set are written. Experiment evidence is retained.

**Goal:** make the repository usable by other scientists, with a short entry and the detail in `docs/`, in the spirit of the [Intel Pin page](https://www.intel.com/content/www/us/en/developer/articles/tool/pin-a-dynamic-binary-instrumentation-tool.html).

---

## 1. Pin mental model

The Pin landing page is short:

1. What it is
2. Download
3. License
4. User manual
5. Tutorials
6. Support

The detail lives in the user manual, not on the first screen.

---

## 2. Documentation checks

| Check | Requires |
| :--- | :--- |
| **Available** | Stable repo and a README with the sections below |
| **Runnable** | Dependencies, versions, environment, install, and one minimal test |
| **Documented sources** | Modular code, a file map, and claims that can be found in the repository |
| **Claims** | Steps and scripts for the paper’s main claims, with the measured time and resources |

### README sections, in this order

1. Title and summary
2. Repository organization
3. Documentation checks
4. Basic information
5. Dependencies
6. Security
7. Installation
8. Minimal test
9. Experiments
10. License

Validate a clean Windows VM by following only the README before a public release.

---

## 3. Current state

- The root `README.md` carries the Windows step-by-step path for the hybrid framework.
- Legacy campaign hashes and JCVHT / Access tables stay below that path, in the experiments section.
- `phd-v2-framework` is the framework branch. `main` on `TOMWare` is the older campaign tree and does not contain `framework/`.

---

## 4. File organization

```
README.md                 ← Windows happy path
docs/
  ARTIFACT_GITHUB_PLAN.md ← this plan
  GETTING_STARTED.md      ← first run
  ARCHITECTURE.md         ← Pin motor vs TOMWare.M policy layer
  MODULES.md              ← -ms / -mt / -mo
  CLAIMS.md               ← paper claims, command, expected result
  RELATED_WORK.md
  SECURITY.md
TOMWare/README.md         ← map of the .cpp files
framework/README.md       ← orchestrator and static triage
experiment/README.md      ← live protocol; old campaigns marked as legacy
```

---

## 5. README content

1. One sentence: pintool plus hybrid orchestrator on Intel Pin, Windows x64/x86.
2. Install: Pin 3.28, `TOMWare.dll` / `TOMWare32.dll`, Python 3.
3. Minimal test: `tomware_orchestrator.py` on `EvasiveMalwareSim.exe`.
4. Experiments: each claim has a command and an expected result.
5. Security: isolated lab; malware only offline; AMSI/AV is outside the 19 techniques.
6. Numbers in the README: only what a run or CI measured.

---

## 6. Principles

- Short landing; depth in `docs/`.
- One happy path.
- Do not mix v1 knobs with v2 knobs in the same table without a legend.
- Document the motor (Pin), the policy layer (TOMWare.M), and the orchestrator separately.

---

## 7. Concepts

- **Policy layer:** decides what to hide, pass, or record.
- **A/B protocol:** round 1 is Pin with modules off; round 2 is Pin plus the policy.
- **AMSI:** outside anti-DBI scope.
