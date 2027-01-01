# Benchmarks

Run the benchmarks from the repository root:

    lake exe benchmarks

To run one case, pass its name: `lake exe benchmarks many-theorems`.

| Case | Input |
| --- | --- |
| `many-theorems` | 2,000 small theorems |
| `long-expressions` | 20 theorems, each adding 200 terms on both sides |
| `many-binders` | 20 theorems, each with 200 variables |

Elaboration is the time Lean takes to check the input. Render is the median of
five runs of building the LaTeX document. Allocations counts the small memory
allocations made during one render.

## Comparing results

Timings depend on the machine, so compare runs made on the same one. Run the
benchmarks before and after a change. The **Benchmarks** workflow can also be
started by hand from the Actions tab; it writes the table to the run summary.

## Baseline

Measured on: Windows, ENVYx360.

| Case | Declarations | Output (KiB) | Elaboration (ms) | Render (ms) | Declarations/s | Small allocations |
| --- | --- | --- | --- | --- | --- | --- |
| many-theorems | 2000 | 304 | 18331 | 35 | 57142 | 151951 |
| long-expressions | 20 | 34 | 7759 | 7 | 2857 | 40527 |
| many-binders | 20 | 61 | 12894 | 38 | 526 | 36547 |