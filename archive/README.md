# Zip packages — samples and results

This folder stores, as zip files, what is **already in this checkout**. Extraction is on Windows.

The infected-sample zips remain password-protected. The password is in `samples\infected\password.txt`. Do not run those files outside the isolated VM.

## What is here

| File | Contents |
|------|----------|
| `samples/benign-17-jcvht.zip` | 17 benign JCVHT `.exe` files, the same files as `samples/benign/` |
| `samples/infected-jcvht-part1.zip` | The 2 largest infected zips |
| `samples/infected-jcvht-part2.zip` | The other 13 infected zips and `password.txt` |
| `results/jcvht-corpus-17-14.zip` | Tables and PDFs from `experiment/results/corpus/` (17 benign + 14 infected) |
| `results/oracles.zip` | `experiment/results/oracles/` |
| `results/campaign-9000.zip` | `experiment/results/campaign/` |
| `results/sample-stratum-2026-12-18.zip` | Sample stratum copied from the Malware host on 2026-12-18. It does **not** include the N=3133 freeze or the SPEC ladder |
| `corpus/freeze_3133_hashes.csv` | 3133 freeze SHA-256 values (1972 benign + 1161 malware). Hash list only |
| `SHA256SUMS.txt` | SHA-256 of each file in this folder |

The `samples/` and `experiment/results/` folders stay in the repository because the scripts read those paths. The zip files are the organized copy of the same material.

## What is still missing from this checkout

The N=3133 freeze results are on the Malware host, in `C:\Users\laert\TOMWare\vm_results\corpus_isolated` (3251 zips, last write 2026-12-15). The binaries of the 3161 samples in the corpus design are also absent from this machine. Those files were not invented or replaced by the 2026-12-18 stratum.

## Extract on Windows

At the repository root, in PowerShell:

```powershell
New-Item -ItemType Directory -Force -Path .\archive\extracted | Out-Null
Expand-Archive -Force .\archive\samples\benign-17-jcvht.zip .\archive\extracted\benign
Expand-Archive -Force .\archive\results\jcvht-corpus-17-14.zip .\archive\extracted\results
Expand-Archive -Force .\archive\results\oracles.zip .\archive\extracted\results
Expand-Archive -Force .\archive\results\campaign-9000.zip .\archive\extracted\results
Expand-Archive -Force .\archive\results\sample-stratum-2026-12-18.zip .\archive\extracted\sample-stratum
```

The two infected volumes:

```powershell
Expand-Archive -Force .\archive\samples\infected-jcvht-part1.zip .\archive\extracted\infected-pack
Expand-Archive -Force .\archive\samples\infected-jcvht-part2.zip .\archive\extracted\infected-pack
```

Each inner `.zip` stays protected. On the VM, with no network, extract with 7-Zip and the password from `password.txt`.

Check one hash:

```powershell
Get-FileHash .\archive\results\oracles.zip -Algorithm SHA256
```

The value must match the corresponding line in `archive\SHA256SUMS.txt`.
