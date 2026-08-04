# Mathematica Toolkit

The Mathematica Toolkit is a cut-down, self-contained Wolfram Language
package for algebra, calculus, equation solving, general plotting, numerical
methods, documentation, benchmarking and built-in tests.

## Current version

The package file is `v3.wl`. After loading it,
`$UnifiedToolkitVersion` returns:

```wl
"3.0.0-cutdown"
```

## Requirements

- Wolfram Mathematica or a compatible Wolfram Language environment
- A notebook front end for the interactive `ManPlot` and `QMP` controls

The algebra, calculus, numerical-method and static plotting functions do not
require interactive notebook controls.

## Installation

Place `v3.wl` in a convenient location and load it from a Mathematica input
cell:

```wl
Get["C:\\full\\path\\to\\v3.wl"]
```

For a file stored beside the current notebook:

```wl
Get[FileNameJoin[{NotebookDirectory[], "v3.wl"}]]
```

Type commands as plain Mathematica input. Copying formatted text from a
notebook documentation table can insert `StyleBox` expressions instead of
executable code.

## Quick start

```wl
ListFunctions[]
ExplainFunction["QuickPlot"]

compsq[2, -8, 3]
TangentLine[x^2, 1]
ERPlot[x^3 - 4 x, -5, 5]
NewtonMethod[Function[u, u^2 - 2], 1.5, 8]
```

`ListFunctions[]` shows every installed function by category.
`ExplainFunction[name]` returns the usage and option guidance for one public
function.

## Included functions

### Algebra and geometry

- `compsq` — complete the square
- `pyth` — calculate a hypotenuse
- `heron` — calculate a triangle's area with Heron's formula

### Calculus and solving

- `NormalLine` — find the normal line at a point
- `TangentLine` — find the tangent line at a point
- `DTR` and `RTD` — convert between degrees and radians
- `DomSolve` — solve for `x` inside a closed interval
- `DomVarSolve` — solve for a supplied variable inside a closed interval

### General plotting

- `ManPlot` — create a parameter-controlled plot
- `QMP` — use `ManPlot` with quick default bounds
- `QuickPlot` — plot one expression or a list
- `QP` — use `QuickPlot` with quick default bounds
- `ERPlot` — print exact curve information and return a plot
- `NERPlot` — print numerical curve information and return a plot

### Numerical methods

- `TrapeziumByCount` — approximate an integral using a strip count
- `TrapeziumByWidth` — approximate an integral using a target strip width
- `VisualiseTrapezium` — draw the trapeziums over the curve
- `BisectionMethod` — approximate a root by interval bisection
- `NewtonMethod` — approximate a root with Newton's method

### Learning and maintenance

- `SetToolkitPerformanceProfile`
- `BenchmarkLaptop`
- `ExplainFunction`
- `ListFunctions`
- `RunTestAll`
- `RunToolkitTests`

## Analysed plots

`ERPlot` prints exact curve information and returns a plot:

```wl
ERPlot[x^3 - 3 x, -4, 4]
```

Its report includes the function, real domain and range, intercepts and
critical points. `NERPlot` runs the same analysis and prints numerical
approximations:

```wl
NERPlot[x^3 - 3 x, 6, -4, 4]
```

## Performance profiles

The toolkit provides two profiles:

- `"LowMemory"` — conservative plotting and symbolic-analysis settings
- `"Balanced"` — higher-quality plotting with a longer symbolic time limit

Benchmark the current computer:

```wl
BenchmarkLaptop[]
```

The recommendation is not applied automatically. Apply a profile directly:

```wl
SetToolkitPerformanceProfile["Balanced"]
```

Or benchmark and apply the recommendation:

```wl
BenchmarkLaptop["ApplyRecommendation" -> True]
```

Check the active profile with `$ToolkitPerformanceProfile`.

## Tests

Run every built-in test:

```wl
RunTestAll[]
```

Run one function's tests:

```wl
RunTestAll["ERPlot"]
```

Run a selection:

```wl
RunTestAll[{"ERPlot", "QuickPlot", "NewtonMethod"}]
```

The portable compatibility alias is:

```wl
RunToolkitTests[]
```

## Cut-down release notes

- Removes the legacy compatibility plotting and curve-analysis families.
- Removes their duplicated implementations, private-only helpers, embedded
  dependency, help entries and regression tests.
- Preserves package-local reload behaviour without clearing definitions in
  the global context.
- Keeps the public registry, live help and built-in tests synchronised with
  the retained toolkit.

## Credits

The retained toolkit functions were adapted from the supplied Mathematica
notebooks.
