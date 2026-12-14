# food-law-lean

An executable, proof-checked Lean 4 model of three parts of federal food-processing law: 21 CFR Part 113 (thermally processed low-acid foods), Part 114 (acidified foods), and Part 117 (CGMP and preventive controls). The model covers definitions, scope, and the exemptions in § 117.5.

> **Not legal advice.** This is a computational model for engineering and research. It covers a small, named subset of the regulations, and several inputs are judgments the user supplies. Check outcomes against the current CFR, FDA guidance and a qualified process authority or attorney.

## What it does

- **`lake exe foodlaw classify <file.json | ->`**: Reads a product, a facility and dollar thresholds, and returns its classification (low-acid, acid, acidified) and its obligations (Part 113, Part 114, Part 117 Subparts B, C, G and § 117.201), with exemptions, advisories and pinned eCFR citations.
- **`lake exe foodlaw selftest`**: Runs the 13 boundary cases.
- **`lake exe foodlaw schema`**: Prints an input template.

Every rule is a decidable Lean function over typed records. pH and water activity are scaled integers (`pH100`, `aw1000`) and never Float. The same functions back the CLI and the proofs.

## Sources

- Regulations: The eCFR versioner snapshot of **2026-12-03** for §§ 113.3, 114.3, 117.3, 117.5 and 117.201, in `data/ecfr/` with SHA-256 hashes in `manifest.json`. Refetch with `python tools/fetch_ecfr.py`.
- Dollar thresholds: The caller always supplies these. The schema and tests use FDA's "Average 3 Year Value for 2023 - 2025" ($1,372,952 and $686,476) from [FSMA Inflation Adjusted Cut Offs](https://www.fda.gov/food/food-safety-modernization-act-fsma/fsma-inflation-adjusted-cut-offs) (content current as of 05/13/2026).

## Theorems (`FoodLaw/Theorems.lean`)

| Theorem | CFR | Statement |
| --- | --- | --- |
| `tomato_classification_gap` | 113.3(n), 114.3(a) | A tomato product at pH 4.65 is neither an acid food nor a low-acid food. |
| `part114_literal_definition_empty` | 114.3(b), (d) | If 114.3(d)'s finished-pH definition is read literally into (b), no product is ever acidified. So "low-acid foods" in (b) has to mean the base food before acidification, and a faithful model needs two pH variables. |
| `part113_exemption_micro_only` | 117.5(d)(1)-(2) | Part 113 compliance removes Subparts C and G for microbiological hazards only. Every other hazard class still applies. |
| `part114_grants_no_part117_exemption` | 117.5 | Part 114 compliance never changes Subpart C or G applicability, for any input. |
| `part114_refrigeration_chain_strict` | 114.3(b) | Breaking any one stage of refrigerated storage, distribution or retail keeps an otherwise acidified food in Part 114. |
| `qualified_facility_retains_cgmp_and_part114` | 117.5(a), (k); 117.201 | A qualified facility making an acidified food drops Subparts C and G but keeps Subpart B, § 117.201 attestations and Part 114. |
| `classify_summary_agrees` | | The test suite's Boolean summary matches `classify`. |

Theorems 4 and 6 hold because no § 117.5 branch mentions Part 114. They document that fact as a checked guarantee; they don't discover anything new.

## Test cases (`FoodLaw/Cases.lean`)

All 13 are checked by the kernel (`by decide`) and again at runtime by `selftest`:

1. Canned green beans (Part 113 compliant)
2. Canned tomatoes at pH 4.65 (the gap)
3. Canned tomatoes at pH 4.70
4. Pickled jalapeños at a $4.5M plant
5. Lacto-fermented hot sauce with no acid added
6. Fermented hot sauce adjusted with vinegar
7. Refrigerated salsa
8. Salsa held in an ambient warehouse
9. Low-aw nut butter
10. Artisan pickles at a qualified facility
11. The same with the exemption withdrawn
12. Vinaigrette with garlic and herbs (open-textured exclusion)
13. Carbonated acidified beverage

## Modeling choices to know about

- **Open-textured standards are inputs, not math:** The 114.3(b) "small amounts of low-acid food(s)... does not significantly differ" exclusion is a user-supplied flag (`smallLowAcidWithNoSigPHShift`). The CLI flags any result that depends on it.
- **Part 113 refrigeration:** A low-acid product held refrigerated through storage, distribution and retail is treated as outside Part 113, because commercial sterility (113.3(e)) is defined for nonrefrigerated conditions. This is an interpretation, and the CLI flags it.
- **Fermentation:** `acidAdded = false` (acidity from fermentation alone) is not acidified. That follows the "acid(s) or acid food(s) are added" wording.
- **Subparts C and G** are computed by one function, because every § 117.5 exemption in scope removes both together.
- **Facility facts are inputs:** Registration duty, farm status and compliance with other parts (113, 120, 123, 111) are supplied as true/false.
- **Physical range validation in CLI:** `lake exe foodlaw classify` rejects out-of-range inputs (`pH100` outside `0..1400`, `aw1000` outside `0..1000`).

## Out of scope (v2)

- § 117.5(g) and (h): The activity and food tables for farm mixed-type facilities. Note that (h) does not list making acidified foods or pickles.
- § 117.7 and § 117.206: Storage of unexposed packaged food.
- Retort and lethality rules (§ 113.40, F0), and Parts 111, 112, 120, 123 and 9 CFR, which are modeled only as input flags.

## Build and verify

Requires [elan](https://github.com/leanprover/elan). The toolchain is pinned in `lean-toolchain` (Lean 4.36.0).

```
lake build
bash tools/audit.sh      # macOS/Linux/Git Bash: no sorry / native_decide / axiom; prints #print axioms for all theorems
.\tools\audit.ps1        # Windows PowerShell equivalent
lake exe foodlaw selftest
lake exe foodlaw classify examples/pickled_jalapenos.json
```

Core modules import only Lean core (no Mathlib, no `Lean.*`). JSON and IO live in `FoodLaw/Cli.lean` and `Main.lean`.

## Used by

[food-law-eval](https://github.com/bryanquocle/food-law-eval) uses this model, pinned at commit `9a4576b`, as the reference oracle for a pre-specified benchmark of how language models apply Parts 113, 114 and 117 (160 cases; [pre-specification lock](https://github.com/bryanquocle/food-law-eval-prereg/tree/v1-prereg-locked); report and data at [doi:10.5281/zenodo.25207818](https://doi.org/10.5281/zenodo.25207818)). Archived oracle: [doi:10.5281/zenodo.25207816](https://doi.org/10.5281/zenodo.25207816).

## Author

Bryan Quoc Le, Ph.D., Mendocino Food Consulting LLC.
