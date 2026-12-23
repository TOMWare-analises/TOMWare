# Step 8 — documented block (Arancino)

Date: 2026-10-23. Host only. No clone, no build, no bake-off on the VM.
Decision: **block**. There is no fair experimental comparison under the Pin 3.28 / 100 PE x64 protocol.

## Decision

Arancino is not run against TOMWare.M in this revision.
The manuscript already says so (Table 1; Sec. V-C). This step only **closes the evidence** for why.
No superiority is claimed for coverage, compatibility, or cost.

## What exists (facts)

| Item | Evidence |
|---|---|
| Arancino in the TOMWare repo | **Absent.** Glob `*Arancino*` = 0. Also 0 for COBAI and Peekaboo. |
| Public source | [necst/arancino](https://github.com/necst/arancino), HEAD `7de9dd89` (2017-06-06). GitHub `pushed_at` 2022-04-28; last code commit 2017. |
| Pin required by the Arancino README | **Pin 2.14-71313-msvc10-windows** (`src/README.md`). VS **2010 required**. |
| Arancino architecture | DIMVA 2017 paper [4]: *“Arancino currently supports only 32-bit binaries”*; 64-bit is left as future work (WoW64 / far jmp). The release uses `ScyllaDLLx86.dll`. |
| Pin for this campaign | **3.28.98749** (`pin/README`; `01_freeze/freeze_meta.json`). The kit **has** `ia32\bin\pin.exe` and `intel64\bin\pin.exe`. |
| Corpus `corpus_aligned_10k` | **100/100 x64.** Zero `,x86,` rows in `corpus.csv`. |

`pin.exe -version` was not used on the host: Pin on the host stalls IPC (lab rule: Pin only on the VM). The version stays in the README and in the frozen manifest.

## Why a bake-off is not valid here

Any “Arancino vs TOMWare.M” in this setup mixes at least four factors:

1. **Pin generation** — 2.14 (2015, CRT/VS2010) vs 3.28 (API, PinCRT, layout). Porting the 2017 code to 3.28 **is not the published Arancino**; it is another tool.
2. **Target ISA** — Arancino is 32-bit. The 100 campaign PEs are x64. `ia32\bin\pin.exe` from the 3.28 kit does not instrument this corpus.
3. **Protocol** — 9 arms NAT/EMPTY/TMW0/modules/`-da`, 60 s, collector 2.1, seed 705851366. Arancino is an integrated unpacker (`-antiev` / PINdemonium), not independent knobs on the same ladder.
4. **Environment** — paper: VirtualBox + Windows 7, 7006 VT samples 2016–2017. Here: VMware Windows 10, 100 PE 2026. OS and corpus are confounders.

Rejected paths (do not execute):

- Build `PinUnpacker.sln` with VS2010 + Pin 2.14 on an extra VM: another Pin, another OS, another corpus — not comparable.
- Build the 2017 source against Pin 3.28 ia32: unofficial; Pin 2.x API; still 32-bit; x64 corpus excluded.
- Rewrite Arancino for x64/Pin 3.28: a new implementation, outside the revision deadline, and it would stop being [4].

## What the paper may (and may not) say

May (already in the 13/10 text; keep in Step 9):

- Table 1: Arancino is the closest defensive pintool; comparative benefit **not tested**.
- Sec. V-C: *“No direct experimental comparison was conducted with Arancino [4].”*
- Letters R1.3 / R2.5: architectural table only; no experimental ranking.

May not:

- “TOMWare.M beats Arancino.”
- Any coverage / crash / memory / time number versus Arancino, COBAI, or Peekaboo.
- Present the Pin 3.28 `ia32` kit as if it made the bake-off viable.

Future work (Step 9, request 23/10): (a) TOMWare Win32 + Pin 3.28 ia32, oracles, and an optional 32-bit corpus; (b) Arancino bake-off on a shared 32-bit protocol. Text for section VIII: `09_values/FUTURE_WORK.md`. This is not a debt of this revision.

## Prep status (2026-12, phd-v2-framework) — still NOT a bake-off

| Item | Status |
|---|---|
| `TOMWare32.dll` (Pin 3.28 ia32) | Built + CI hard-gated 19/19 |
| `EvasiveMalwareSim32.exe` / `TestTaxonomySuite32.exe` | Built; hybrid antivm `-ms` in CI |
| Shared 32-bit malware corpus for Arancino protocol | **Still absent** |
| Pin 2.14 + VS2010 Arancino build | **Not in repo** — still blocked |

Conclusion unchanged: architectural prep for (a) advanced; (b) bake-off remains invalid until a shared 32-bit protocol exists. Do **not** claim coverage/crash/perf vs Arancino.

## Relation to COBAI / Peekaboo

Absent from the repo. They are different architectures (dedicated DBI; behavior extraction), not pintools on Pin 3.28. Table 1 remains the only comparison.

## Snapshot / VM

Not needed. Nothing to install on the guest. Restore `tomware_go` only if the next step dirties the VM (Step 9 is host-only).
