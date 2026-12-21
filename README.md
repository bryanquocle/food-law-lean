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

## How to Use This System

### For Non-Programmers (Food Scientists, QA/Regulatory Specialists, Attorneys)

You can inspect what this model proves without installing any software, or run your own product scenario in about 10 minutes.

#### Option A: Review the rules and proofs in your browser (no install)
1. **Check the source regulations:** Open `data/ecfr/` to view the exact FDA eCFR text snapshot (`2026-12-03`) used by the model.
2. **Read the proved guarantees:** See the **Theorems** table above (or open `FoodLaw/Theorems.lean`) for the 7 structural properties mechanically verified against the encoded rules—for example, that Part 114 compliance never exempts a facility from Part 117 Subpart C preventive controls.
3. **Check the worked examples:** Open `FoodLaw/Cases.lean` to see 13 concrete food scenarios (canned green beans, tomatoes at pH 4.65 vs. 4.70, pickled jalapeños, lacto-fermented hot sauce, refrigerated vs. ambient salsa, qualified facilities) and their exact regulatory outputs.

#### Option B: Test your own product and facility locally
1. **Install Lean 4 (`elan`):** Download and run the installer from [github.com/leanprover/elan](https://github.com/leanprover/elan). Restart your terminal after installing.
2. **Download this repository:** Click **Code → Download ZIP** on GitHub and unzip it to a folder on your computer.
3. **Open a terminal in that folder** (PowerShell on Windows; Terminal on macOS) and run:
   ```powershell
   lake build
   ```
   This downloads the exact pinned Lean version (`4.36.0`) and compiles the model.
4. **Verify that every proof is real (no shortcuts):**
   - Windows (PowerShell): `.\tools\audit.ps1`
   - macOS / Linux: `bash tools/audit.sh`
   - Look for `AUDIT PASS` at the bottom. That confirms every theorem and test case was checked by Lean's proof kernel with zero unproven assumptions (`sorry`).
5. **Run the built-in example:**
   ```powershell
   lake exe foodlaw classify examples/pickled_jalapenos.json
   ```
6. **Test your own scenario:**
   - Make a copy of `examples/pickled_jalapenos.json` (e.g., `my_product.json`) and open it in Notepad, TextEdit, or VS Code.
   - Edit the values for your product and facility. Note the **scaled-integer format** (no decimals):
     - `baseNaturalPH100` and `finishedEqPH100`: multiply pH by 100 (e.g., pH `4.60` → `460`, pH `4.10` → `410`).
     - `aw1000`: multiply water activity by 1000 (e.g., aw `0.850` → `850`, `0.960` → `960`).
     - `thresholds`: update `verySmallBusinessLimitUSD` and `qualifiedEndUserSalesLimitUSD` if FDA has published newer inflation-adjusted cutoffs.
   - Run:
     ```powershell
     lake exe foodlaw classify my_product.json
     ```
   - Read the JSON output for `classification`, `obligations` (Parts 113, 114, 117 Subparts B/C/G, § 117.201), `advisories` (flags whenever an outcome depends on an interpretive assumption), and pinned eCFR citations.

> **Reminder:** This tool checks the encoded text of §§ 113.3, 114.3, 117.3, 117.5, and 117.201. It is not legal advice and does not replace a process authority, PCQI, or regulatory counsel.

---

### For Programmers & Formal-Methods Engineers

#### 1. Environment & Reproducible Build
- **Toolchain:** Pinned via `lean-toolchain` (`leanprover/lean4:v4.36.0`). `elan` resolves it automatically.
- **Dependencies:** Pure Lean 4 core—no Mathlib, no external Lean packages, no floating-point arithmetic. All physical quantities are scaled integers (`pH100`, `aw1000`) and rules are total, decidable functions backing both the CLI and kernel proofs.

```bash
git clone https://github.com/bryanquocle/food-law-lean.git
cd food-law-lean
lake build
```

#### 2. Verification & CI Audit Gate
Run the full audit script before trusting or shipping any change:

```bash
# macOS / Linux / Git Bash
bash tools/audit.sh

# Windows PowerShell
.\tools\audit.ps1
```

The audit gate enforces four invariants:
1. Clean `lake build` with zero errors.
2. Zero forbidden proof tokens (`sorry`, `native_decide`, `axiom`, `admit`) outside comments.
3. Core modules (`Types`, `Part113`, `Part114`, `Part117`, `Classifier`, `Theorems`, `Cases`) do not import `Lean.*` (IO/JSON stays isolated in `FoodLaw/Cli.lean` and `Main.lean`).
4. `#print axioms` on every theorem in `Theorems.lean` and `Cases.lean` depends only on standard Lean axioms (`propext`, `Quot.sound`, `Classical.choice`).

#### 3. CLI & Programmatic / Batch Integration
- **Dump canonical input schema:** `lake exe foodlaw schema`
- **Run kernel-matched runtime self-tests:** `lake exe foodlaw selftest`
- **Classify from file or stdin (for eval harnesses / pipelines):**
  ```bash
  lake exe foodlaw classify examples/pickled_jalapenos.json
  cat case.json | lake exe foodlaw classify -
  ```
- **Input validation:** The CLI rejects out-of-range physical values (`pH100 ∉ [0, 1400]`, `aw1000 ∉ [0, 1000]`) with a non-zero exit code.

#### 4. Extending or Auditing the Model
- **Regulatory provenance:** Snapshot hashes live in `data/ecfr/manifest.json`. Refetch against the live eCFR API with `python tools/fetch_ecfr.py` and diff before updating rule logic.
- **Adding theorems or test cases:** Keep new logic pure inside `FoodLaw/` (no `IO`/`Lean.*`), prove concrete boundary cases via kernel reduction (`by decide` in `FoodLaw/Cases.lean`), and re-run `tools/audit.sh` / `tools/audit.ps1` to confirm zero non-standard axioms.

## Used by

[food-law-eval](https://github.com/bryanquocle/food-law-eval) uses this model, pinned at commit `9a4576b`, as the reference oracle for a pre-specified benchmark of how language models apply Parts 113, 114 and 117 (160 cases; [pre-specification lock](https://github.com/bryanquocle/food-law-eval-prereg/tree/v1-prereg-locked); report and data at [doi:10.5281/zenodo.25207818](https://doi.org/10.5281/zenodo.25207818)). Archived oracle: [doi:10.5281/zenodo.25207816](https://doi.org/10.5281/zenodo.25207816).

## Author

Bryan Quoc Le, Ph.D., Mendocino Food Consulting LLC.
