# TOMWare.M — Future plan: Pin-style documentation + 4 SBSeg CTA seals

**Status:** **APPLIED** (user authorized 2026-12-06). Landing + `docs/` SBSeg set written; experiment evidence retained.

**Goal:** make the repository usable by other scientists (clear entry, little bureaucracy), in the spirit of the [Intel Pin page](https://www.intel.com/content/www/us/en/developer/articles/tool/pin-a-dynamic-binary-instrumentation-tool.html), and aligned with the SBSeg CTA requirements (Seal D / Seal F / Seal S / Seal R).

**CTA reference:** [SBSeg’25 submission instructions](https://doc-artefatos.github.io/sbseg2025/subinstrucoes.html).

---

## 1. Pin mental model (what to copy)

The Pin landing page is short:

1. What it is
2. Download
3. License
4. User manual
5. Tutorials
6. Support

The detail lives in the *User Manual*, not on the first screen. The scientist does not give up in the README.

---

## 2. SBSeg CTA requirements (4 seals)

| Seal | Name | Requires |
| :--- | :--- | :--- |
| **D** | Available | Stable repo + README with **all** minimum sections |
| **F** | Functional | Dependencies, versions, environment, install, **1 minimal test** |
| **S** | Sustainable | Modular code + minimum docs (files/functions/APIs) + claims locatable in the artifact |
| **R** | Reproducible | Steps/scripts for the paper’s **main claims** (expected time and resources) |

### Required README.md sections (in this order)

1. Title + summary (artifact goal + paper title/abstract)
2. README structure / repository organization
3. Seals considered
4. Basic information (HW/SW environment)
5. Dependencies (explicit versions)
6. Security concerns
7. Installation
8. Minimal test
9. Experiments (one subsection per claim)
10. LICENSE

**CTA note:** validate on a clean VM following *only* the README before submission.

---

## 3. Current diagnosis (do not change now)

- The root `README.md` already has many sections in the SBSeg spirit, but it is **heavy with the legacy campaign** (hashes `4BBC6270`, JCVHT/Access, “do not change SkewMask” warnings, two worlds mixed together).
- That turns a new user away and confuses the CTA.
- The live state on `phd-v2-framework` (hybrid, `-ms` / `-mt` / `-mo`, dual-arch x64/x86, orchestrator, partial anti-VM) was still **not** the README happy path when this plan was written. The current README now carries that Windows step-by-step path.

---

## 4. Target file organization (when authorized)

```
README.md                 ← short, SBSeg mold, 1 happy path (Windows VM + Pin 3.28)
docs/
  SBSEG_GITHUB_PLAN.md    ← this file (plan)
  GETTING_STARTED.md      ← Pin style: ~15 min to the first [✓]
  ARCHITECTURE.md         ← Pin motor vs TOMWare.M policy layer
  MODULES.md              ← -ms / -mt / -mo, knobs, coverage
  EXPERIMENT_PROTOCOL.md  ← A/B native Pin vs Pin+policy; time/memory; channel checklist
  CLAIMS.md               ← paper claims ↔ command ↔ expected result (Seal R)
  RELATED_WORK.md         ← pinVMShield, Arancino, Park & Park
  SECURITY.md             ← isolated VM, AV, AMSI ≠ anti-DBI, infected samples
TOMWare/README.md         ← map of the .cpp files (Seal S), without repeating the root
framework/README.md       ← orchestrator + static triage
experiment/README.md      ← live protocol; old campaigns pointed to as legacy
```

JCVHT / Access campaigns: keep the evidence, but **outside** the happy path (for example `docs/legacy/` or a “Historical results” section).

---

## 5. “Less bureaucratic” README content (message draft)

1. **One sentence:** pintool + hybrid orchestrator on Intel Pin for anti-DBI transparency (19 techniques) and partial anti-VM, Windows x64/x86.
2. **Seals:** D+F+S+R (when requested).
3. **Install:** Pin 3.28 + `TOMWare.dll` / `TOMWare32.dll` (CI or build) + Python 3 — no campaign SHA at the top.
4. **Minimal test (Seal F):** `tomware_orchestrator.py` on `EvasiveMalwareSim` / `EvasiveMalwareSim32` → A/B + overhead in the terminal.
5. **Experiments (Seal R):** 3–5 claims, each with a command, time, and expected result. Candidate examples:
   - `19/19` transparent with `-da` (x64 and x86)
   - orthogonality `-ms` / `-mt` / `-mo`
   - `0%` FP on benign samples (`CallerAttribution`)
   - automatic dual-arch
   - real overhead, native Pin vs TOMWare.M (time + memory)
6. **Security:** isolated lab; real malware only offline; AMSI/AV ≠ verdict of the 19 techniques.
7. **Legacy:** link to old campaigns, not mixed into the happy path.
8. **Numbers in the README:** only what CI/VM measured — never invent.

---

## 6. Principles (do not bloat GitHub)

- Short landing; depth in `docs/`.
- One happy path; advanced use optional.
- Release with binaries when publishing (analogous to Pin “Download”).
- Do not mix v1 knobs (`-dd`/`-dp`/…) with v2 (`-ms`/`-mt`/`-mo`) in the same table without a legend.
- Fixed concepts to document: **motor (Pin)** vs **policy layer (TOMWare.M)** vs **orchestration (`tomware_orchestrator.py`)**.

---

## 7. Execution order (only when authorized)

1. Draft the README in the SBSeg mold (replace the legacy “Reproduce” block at the top).
2. Write `docs/GETTING_STARTED.md` + `docs/CLAIMS.md`.
3. Maps `TOMWare/README.md` + `framework/README.md` (Seal S).
4. Archive/point old campaigns without deleting evidence.
5. GitHub tag/release + test on a **clean VM using only the README**.
6. (Optional) CTA appendix if there is a private resource (VM snapshot, Drive, etc.).

---

## 8. Concepts already agreed (for the future docs)

- **Policy layer:** decides what to hide / pass / record; it is not a second motor.
- **A/B protocol:** Round 1 native Pin; Round 2 Pin + policy; record time, memory, exit, JSON, channel, cause of death (evasion vs AV).
- **Channel checklist** (malware ↔ VM): CPUID, WinAPI, syscall, SMBIOS/firmware, WMI/MAC, ETW/AMSI, Heaven’s Gate — covered vs measured vs out of scope.
- **AMSI:** outside anti-DBI scope; external interference is noted, not mixed with the 19 techniques.

---

## 9. Contact / trigger

**Applied** under explicit user authorization. SBSeg landing + `docs/*` created; evidence in `experiment/results/` preserved.
