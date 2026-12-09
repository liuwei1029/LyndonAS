# LyndonAS

A Wolfram Language / Mathematica package for constructing multihomogeneous algebras from closed sets of Lyndon words via diagonal braidings and Kharchenko polynomials, computing Gröbner basis conditions through super-letter triple overlaps and original-relation compatibility checks, and solving the resulting parameter equations via ideal saturation and exact symbolic reduction.

## Requirements & Quick Start

Requires Wolfram Language / Mathematica (tested on 15.0.1). No external packages such as NCAlgebra are needed. After downloading or cloning this repository, run the single-case entry point in a fresh kernel:

```wolfram
Get["/path/to/LyndonAS/RunConstructionSuper.wl"]
```

Replace `/path/to/LyndonAS` with your local repository path; the script loads its dependencies automatically from the same directory. To configure a custom closed set, edit the header block of `RunConstructionSuper.wl`:

```wolfram
alphabetSize = 2;
U = {{1}, {2, 1}, {2, 2, 1}, {2}};
letterDegrees = ConstantArray[1, alphabetSize];
braidingMatrix = Automatic;
tailMode = "Kharchenko";
extraConditions = True;
```

Letters are ordered from smallest to largest (`1 < 2 < ... < n`), and Lyndon words follow the maximal convention (strictly greater than all proper suffixes in the left quasi-lexicographic order). The set `U` must contain all single letters and be closed under taking Lyndon factors. When changing `alphabetSize`, update `U` and `letterDegrees` accordingly. Setting `braidingMatrix = Automatic` generates symbolic parameters `q11, q12, ...`, all constrained to be nonzero. Always use exact numbers rather than floating-point approximations.

Additional polynomial constraints can be supplied via `extraConditions`. Changing `tailMode` to `"None"` restricts to tail-free bracket relations. The flags `runSaturation` and `runReduce` control ideal saturation and solving; `*TimeLimit` options are measured in seconds, and `maxReductions` bounds the number of rewrite steps.

## Repository Structure & Verification Scripts

- `RunConstructionSuper.wl`: Single-case entry point, configuration block, and result export.
- `LyndonASSuper.wl`: Super-letter conversion, triple-overlap checks, and original-relation compatibility checks.
- `LyndonAS.wl`: Lyndon word combinatorics, braided bracketing, Kharchenko tail enumeration, ideal saturation, parameter solving, and conditional invariants.
- `dim4/`: Verification script (`RunDim4All.wl`), summary table, and saved output for the unique four-element closed set (`D4_1`, up to word-order duality).
- `dim5/`: Batch verification script (`RunDim5All.wl`), summary table, and saved outputs for all three five-element closed sets (`D5_1`–`D5_3`).
- `dim6/`: Batch verification script (`RunDim6All.wl`), summary table, and saved outputs for all eight six-element closed sets (`N1`–`N8`).
- `downup/`: Exact symbolic verification script (`VerifyGeneralizedDownUp.wl`) and summary table for the generalized down-up algebra family (sufficiency of Proposition 5.4 for $2 \leq n \leq 5$).

To reproduce the archived verification suites:

```wolfram
Get["/path/to/LyndonAS/dim4/RunDim4All.wl"]
Get["/path/to/LyndonAS/dim5/RunDim5All.wl"]
Get["/path/to/LyndonAS/dim6/RunDim6All.wl"]
Get["/path/to/LyndonAS/downup/VerifyGeneralizedDownUp.wl"]
```

Running `RunConstructionSuper.wl` writes `construction-result-super.wl` together with two checkpoint files (`super-*-checkpoint.wl`, ignored by Git) in the script directory. Saved results can be loaded with `Get`. A result of `Solution: False` certifies that no solution exists; timeouts or incomplete stages do not imply nonexistence and should be inspected via the status fields.

## Notes on the Algorithm

All reductions use monic rewrite rules without dividing by parameter expressions, and the super-letter check retains original-relation compatibility conditions so no valid parameter branch is lost. Parameter equations are solved over $\mathbb{C}$. Reported homological invariants (global dimension, GK dimension, and Hilbert series) are conditional on the Gröbner basis conditions and the hypotheses of the accompanying manuscript's main theorem.

Algorithmic basis: G.-S. Zhou and D.-M. Lu, *Lyndon words for Artin–Schelter regular algebras*, [arXiv:1403.0385](https://arxiv.org/abs/1403.0385), Lemma 3.3.

## Contributors

- **W. Liu** ([@liuwei1029](https://github.com/liuwei1029)) — Author and maintainer; responsible for mathematical design, code review, and independent verification of all results.
- **ChatGPT (OpenAI)** & **Gemini (Google)** — AI assistants; assisted with Wolfram Language implementation, testing, verification scripts, and documentation.
