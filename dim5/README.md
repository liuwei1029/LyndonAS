# Global Dimension 5 Verification (`D5_1`–`D5_3`)

This folder contains the batch verification script and archived outputs for all three isomorphism classes of five-element Lyndon closed sets on two letters using `LyndonASSuper.wl` with `tailMode = "Kharchenko"`:

- `D5_1`: $\{x_1, x_2x_1, x_2^2x_1, x_2^3x_1, x_2\}$ (Zhou–Lu Example 3.11(5))
- `D5_2`: $\{x_1, x_2x_1^2, x_2x_1, x_2^2x_1, x_2\}$ (Zhou–Lu Example 3.11(6))
- `D5_3`: $\{x_1, x_2x_1, x_2^2x_1x_2x_1, x_2^2x_1, x_2\}$ (Zhou–Lu Example 3.11(4))

## How to Run

Open a fresh Wolfram Language / Mathematica kernel and run:

```wolfram
Get["/Users/liuwei/Project/LyndonAS/dim5/RunDim5All.wl"]
```

## Output Structure

- `results/D5_1-result.wl` … `results/D5_3-result.wl`: full saved Wolfram Language `Association` for each closed set.
- `dim5-summary.wl`: machine-readable summary list across all three cases.
- `dim5-summary.md`: Markdown summary table ready for GitHub display.
