# Global Dimension 6 Verification (`N1`–`N8`)

This folder contains the batch verification script and archived outputs for all eight isomorphism classes of six-element Lyndon closed sets on two letters (`N1`–`N8`) using `LyndonASSuper.wl` with `tailMode = "Kharchenko"`.

## How to Run

Open a fresh Wolfram Language / Mathematica kernel and run:

```wolfram
Get["/Users/liuwei/Project/LyndonAS/dim6/RunDim6All.wl"]
```

## Output Structure

- `results/N1-result.wl` … `results/N8-result.wl`: full saved Wolfram Language `Association` for each closed set (original construction, super-letter exchange rules, Gröbner condition polynomials, saturation status, exact `Reduce` solution over $\mathbb{C}$, and invariants).
- `dim6-summary.wl`: machine-readable summary list across all eight cases.
- `dim6-summary.md`: Markdown summary table ready for GitHub display.
