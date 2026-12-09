# Global Dimension 4 Verification (`D4_1`)

This folder contains the verification script and archived outputs for the unique isomorphism class (up to word-order duality) of four-element Lyndon closed sets on two letters using `LyndonASSuper.wl` with `tailMode = "Kharchenko"`:

- `D4_1`: $\{x_1, x_2x_1, x_2^2x_1, x_2\}$ (Zhou–Lu Example 3.11(3))

## How to Run

Open a fresh Wolfram Language / Mathematica kernel and run:

```wolfram
Get["/path/to/LyndonAS/dim4/RunDim4All.wl"]
```

## Output Structure

- `results/D4_1-result.wl`: full saved Wolfram Language `Association` for `D4_1`.
- `dim4-summary.wl`: machine-readable summary list.
- `dim4-summary.md`: Markdown summary table ready for GitHub display.
