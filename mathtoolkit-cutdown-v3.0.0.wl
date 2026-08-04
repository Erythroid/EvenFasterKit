(* ::Package:: *)

(*
  Load with:
      Get["full/path/to/v3.wl"]
      
      OR 
      
      Click "Run Package"

  Then try:
      ListFunctions[]
      ExplainFunction["QuickPlot"]
      BenchmarkLaptop[]
      RunTestAll[]

  
*)

(* A reload removes only this package's own context. It never touches Global`. *)
Quiet[Unprotect["spd`*"]];
Quiet[Unprotect["spd`Private`*"]];
Quiet[Remove["spd`*"]];
Quiet[Remove["spd`Private`*"]];

BeginPackage["spd`"];

$UnifiedToolkitVersion::usage =
  "$UnifiedToolkitVersion is the installed version of this unified toolkit.";
$ToolkitPerformanceProfile::usage =
  "$ToolkitPerformanceProfile is \"LowMemory\" by default. Use SetToolkitPerformanceProfile[\"Balanced\"] when the laptop can spend more time and memory on plots.";
$ToolkitDirectory::usage =
  "$ToolkitDirectory is the directory containing the loaded toolkit file.";
$ToolkitFunctions::usage =
  "$ToolkitFunctions is the category-backed list of public functions currently installed by this toolkit.";

SetToolkitPerformanceProfile::usage =
  "SetToolkitPerformanceProfile[name] selects \"LowMemory\" or \"Balanced\" settings. It returns the active settings.";
BenchmarkLaptop::usage =
  "BenchmarkLaptop[] runs short arithmetic, symbolic, solving and plotting benchmarks, then recommends \"LowMemory\" or \"Balanced\". Options: \"ApplyRecommendation\" and \"PrintReport\".";

compsq::usage =
  "compsq[a,b,c] gives the completed-square form of a x^2+b x+c. compsq[a,b,c,var] uses var instead of Global`x.";
pyth::usage =
  "pyth[a,b] gives Sqrt[a^2+b^2].";
heron::usage =
  "heron[a,b,c] gives a triangle's area using Heron's formula. Invalid numeric side lengths return $Failed.";
NormalLine::usage =
  "NormalLine[expr,a] gives Solve-style rules for the normal to y=expr at x=a. NormalLine[expr,a,var,dep] uses other coordinate symbols. A vertical normal returns {var==a}.";
TangentLine::usage =
  "TangentLine[expr,a] gives Solve-style rules for the tangent to y=expr at x=a. TangentLine[expr,a,var,dep] uses other coordinate symbols.";
DTR::usage =
  "DTR[angle] converts degrees to radians.";
RTD::usage =
  "RTD[angle] converts radians to degrees.";
DomSolve::usage =
  "DomSolve[equation,min,max] solves for Global`x over the reals within the closed interval. DomSolve[equation,min,max,var] uses var.";
DomVarSolve::usage =
  "DomVarSolve[equation,min,max,var] solves for var over the reals within the closed interval.";

ManPlot::usage =
  "ManPlot[param,pmin,pmax,expr,xmin,xmax,plotRange] makes a Manipulate plot controlled by param.";
QMP::usage =
  "QMP[param,expr] is a quick ManPlot using -10 through 10.";
QuickPlot::usage =
  "QuickPlot[exprs,xmin,xmax,plotRange] plots one expression or a list in Global`x.";
QP::usage =
  "QP[exprs] is a quick plot from -10 through 10.";
ERPlot::usage =
  "ERPlot[expr] or ERPlot[expr,left,right] prints exact domain, range, intercept and stationary-point information, then returns a plot.";
NERPlot::usage =
  "NERPlot[expr] or NERPlot[expr,digits,left,right] prints a numeric version of ERPlot information, then returns a plot.";

TrapeziumByCount::usage =
  "TrapeziumByCount[f,a,b,n] estimates the integral of f from a to b with n trapeziums. Option \"PrintResult\" controls printing.";
TrapeziumByWidth::usage =
  "TrapeziumByWidth[f,a,b,width] chooses a whole-number strip count near the requested width and applies the trapezium rule.";
VisualiseTrapezium::usage =
  "VisualiseTrapezium[f,a,b,n] draws the curve and the n trapeziums used in the approximation.";
BisectionMethod::usage =
  "BisectionMethod[f,a,b,n] performs at most n bisection iterations. Options are \"PrintTable\" and \"Tolerance\".";
NewtonMethod::usage =
  "NewtonMethod[f,x0,n] performs at most n Newton iterations. Options are \"PrintTable\" and \"Tolerance\".";
ExplainFunction::usage =
  "ExplainFunction[name] returns a readable documentation card for one public function.";
ListFunctions::usage =
  "ListFunctions[] returns the installed public functions grouped by category. Every row contains readable usage text and toolkit-specific option guidance.";
RunTestAll::usage =
  "RunTestAll[] runs built-in normal and edge tests for every public function, displays every individual result and returns a detailed Association. Options: \"PrintReport\" and \"StopOnFailure\".";
RunToolkitTests::usage =
  "RunToolkitTests[] is the portable compatibility alias for RunTestAll[]. It does not require a separate test file.";

Begin["`Private`"];

$UnifiedToolkitVersion = "3.0.0-cutdown";
$ToolkitDirectory =
  If[StringQ[$InputFileName] && StringLength[$InputFileName] > 0,
    DirectoryName[$InputFileName],
    Directory[]
  ];

$performanceProfiles = <|
  "LowMemory" -> <|
    "PlotPoints" -> 21,
    "MaxRecursion" -> 1,
    "ImageSize" -> 420,
    "SymbolicTimeLimit" -> 6
  |>,
  "Balanced" -> <|
    "PlotPoints" -> 35,
    "MaxRecursion" -> 2,
    "ImageSize" -> 520,
    "SymbolicTimeLimit" -> 15
  |>
|>;

$ToolkitPerformanceProfile = "LowMemory";

SetToolkitPerformanceProfile::badprofile =
  "Unknown profile `1`. Choose \"LowMemory\" or \"Balanced\".";
SetToolkitPerformanceProfile[name_String] := Module[{},
  If[!KeyExistsQ[$performanceProfiles, name],
    Message[SetToolkitPerformanceProfile::badprofile, name];
    Return[$Failed]
  ];
  $ToolkitPerformanceProfile = name;
  $performanceProfiles[name]
];
SetToolkitPerformanceProfile[other_] := (
  Message[SetToolkitPerformanceProfile::badprofile, other];
  $Failed
);

iSetting[key_] :=
  Lookup[$performanceProfiles[$ToolkitPerformanceProfile], key];

(* ---------------------------------------------------------------------- *)
(*  laptop benchmark                                     *)
(* ---------------------------------------------------------------------- *)

Options[BenchmarkLaptop] = {
  "ApplyRecommendation" -> False,
  "PrintReport" -> True
};

SetAttributes[iBenchmarkTime, HoldAllComplete];
iBenchmarkTime[expr_] := Module[{timing},
  timing = Quiet[
    Check[
      First[RepeatedTiming[expr, .35]],
      $Failed
    ]
  ];
  If[NumericQ[timing], timing, Infinity]
];

BenchmarkLaptop[] := BenchmarkLaptop[
  "ApplyRecommendation" -> False,
  "PrintReport" -> True
];

BenchmarkLaptop[opts : OptionsPattern[]] := Module[
  {times, ratios, speedIndex, recommendation, applied = False, report},
  times = Block[{$HistoryLength = 0},
    <|
      "Machine arithmetic" ->
        iBenchmarkTime[
          Total[Sin[N[Range[2500]]]^2 + Cos[N[Range[2500]]]^2]
        ],
      "Symbolic expansion" ->
        iBenchmarkTime[Expand[(1 + Global`x + Global`x^2)^11]],
      "Equation solving" ->
        iBenchmarkTime[
          Solve[
            Global`x^4 + 3 Global`x^2 + Global`x + 1 == 0,
            Global`x
          ]
        ],
      "Plot construction" ->
        iBenchmarkTime[
          Plot[
            Sin[Global`x^2] + Cos[3 Global`x],
            {Global`x, -6, 6},
            PlotPoints -> 15,
            MaxRecursion -> 0,
            PerformanceGoal -> "Speed"
          ]
        ]
    |>
  ];

  (*
    Each timing is divided by a conservative reference time. The result
    is a heuristic not a hardware specification. A larger value means
    the representative workload took longer.
  *)
  ratios = Values[times]/{.0015, .003, .08, .03};
  speedIndex = If[
    AllTrue[ratios, NumericQ],
    N[Mean[ratios], 4],
    Infinity
  ];
  recommendation = If[speedIndex <= .75, "Balanced", "LowMemory"];

  If[TrueQ[OptionValue["ApplyRecommendation"]],
    SetToolkitPerformanceProfile[recommendation];
    applied = True
  ];

  report = <|
    "TimingsSeconds" -> times,
    "SpeedIndex" -> speedIndex,
    "Recommendation" -> recommendation,
    "Applied" -> applied,
    "ActiveProfile" -> $ToolkitPerformanceProfile,
    "Meaning" ->
      "Lower SpeedIndex values indicate faster completion of the sample workload."
  |>;

  If[TrueQ[OptionValue["PrintReport"]],
    Print[
      Grid[
        Prepend[
          KeyValueMap[{#1, NumberForm[#2, {6, 4}]} &, times],
          {"Benchmark", "Average seconds"}
        ],
        Frame -> All,
        Alignment -> Left,
        Background -> {None, {White, Lighter[Gray, .94]}}
      ]
    ];
    Print[
      Style[
        Row[{
          "Recommended toolkit profile: ",
          recommendation,
          If[applied, " (applied)", " (not applied)"]
        }],
        Bold,
        Darker[Blue]
      ]
    ];
  ];
  report
];

SetAttributes[iSafe, HoldAllComplete];
iSafe[expr_, fallback_] :=
  TimeConstrained[
    Quiet[Check[expr, fallback]],
    iSetting["SymbolicTimeLimit"],
    fallback
  ];

iFiniteRealQ[value_] := Module[{numeric},
  numeric = Quiet[Check[N[value], $Failed]];
  NumericQ[numeric] &&
    FreeQ[numeric, Indeterminate | ComplexInfinity | _DirectedInfinity] &&
    TrueQ[Chop[Im[numeric]] == 0]
];

(* ---------------------------------------------------------------------- *)
(* Algebra and geometry                                                    *)
(* ---------------------------------------------------------------------- *)

compsq::zeroa =
  "The leading coefficient is zero, so the expression is not quadratic.";
compsq[a_, b_, c_, var_: Global`x] := Module[{},
  If[TrueQ[PossibleZeroQ[a]],
    Message[compsq::zeroa];
    Return[$Failed]
  ];
  a (var + b/(2 a))^2 + c - b^2/(4 a)
];

pyth[a_, b_] := Sqrt[a^2 + b^2];

heron::invalid =
  "The numeric side lengths `1`, `2`, `3` do not form a non-degenerate triangle.";
heron[a_, b_, c_] := Module[{s},
  If[And @@ (NumericQ /@ {a, b, c}) &&
      !TrueQ[(And @@ Thread[{a, b, c} > 0]) &&
        a + b > c && a + c > b && b + c > a],
    Message[heron::invalid, a, b, c];
    Return[$Failed]
  ];
  s = (a + b + c)/2;
  Sqrt[s (s - a) (s - b) (s - c)]
];

(* ---------------------------------------------------------------------- *)
(* Calculus                                                                *)
(* ---------------------------------------------------------------------- *)

NormalLine::vertical =
  "The curve has zero gradient at `1`; the normal is the vertical line `2`.";
NormalLine::undefined =
  "The curve or derivative is undefined at `1`.";
NormalLine[expr_, a_, var_: Global`x, dep_: Global`y] := Module[
  {slope, y0},
  slope = Quiet[Check[D[expr, var] /. var -> a, $Failed]];
  y0 = Quiet[Check[expr /. var -> a, $Failed]];
  If[slope === $Failed || y0 === $Failed ||
      !FreeQ[{slope, y0}, Indeterminate | ComplexInfinity | _DirectedInfinity],
    Message[NormalLine::undefined, a];
    Return[$Failed]
  ];
  If[TrueQ[PossibleZeroQ[slope]],
    Message[NormalLine::vertical, a, var == a];
    Return[{var == a}]
  ];
  Solve[dep == Expand[y0 - (var - a)/slope], dep]
];

TangentLine::undefined =
  "The curve or derivative is undefined at `1`.";
TangentLine[expr_, a_, var_: Global`x, dep_: Global`y] := Module[
  {slope, y0},
  slope = Quiet[Check[D[expr, var] /. var -> a, $Failed]];
  y0 = Quiet[Check[expr /. var -> a, $Failed]];
  If[slope === $Failed || y0 === $Failed ||
      !FreeQ[{slope, y0}, Indeterminate | ComplexInfinity | _DirectedInfinity],
    Message[TangentLine::undefined, a];
    Return[$Failed]
  ];
  Solve[dep == Expand[y0 + slope (var - a)], dep]
];

DTR[angle_] := angle Pi/180;
RTD[angle_] := angle 180/Pi;

DomSolve[equation_, min_, max_, var_: Global`x] :=
  DomVarSolve[equation, min, max, var];

DomVarSolve::bounds = "The lower bound `1` exceeds the upper bound `2`.";
DomVarSolve[equation_, min_, max_, var_Symbol] := Module[{},
  If[TrueQ[min > max],
    Message[DomVarSolve::bounds, min, max];
    Return[$Failed]
  ];
  iSafe[Solve[{equation, min <= var <= max}, var, Reals], $Failed]
];

(* ---------------------------------------------------------------------- *)
(* Basic and analysed plots                                                *)
(* ---------------------------------------------------------------------- *)

SetAttributes[{ManPlot, QMP}, HoldAll];

ManPlot[param_, pmin_, pmax_, expr_, xmin_, xmax_, plotRange_] :=
  Manipulate[
    Plot[
      Evaluate[expr],
      {Global`x, xmin, xmax},
      PlotRange -> plotRange,
      PlotPoints -> iSetting["PlotPoints"],
      MaxRecursion -> iSetting["MaxRecursion"],
      PerformanceGoal -> "Speed",
      PlotLegends -> "Expressions"
    ],
    {param, pmin, pmax}
  ];

QMP[param_, expr_] :=
  ManPlot[param, -10, 10, expr, -10, 10, 10];

QuickPlot[exprs_, xmin_, xmax_, plotRange_] :=
  Plot[
    Evaluate[exprs],
    {Global`x, xmin, xmax},
    PlotRange -> plotRange,
    PlotPoints -> iSetting["PlotPoints"],
    MaxRecursion -> iSetting["MaxRecursion"],
    PerformanceGoal -> "Speed",
    GridLines -> Automatic,
    PlotLegends -> "Expressions",
    ImageSize -> iSetting["ImageSize"]
  ];

QP[exprs_] := QuickPlot[exprs, -10, 10, Automatic];

ERPlotCore[expr_, left_: Null, right_: Null] := Module[
  {bounded, naturalDomain, domain, xRules, y0, derivative, criticalRules,
   range},
  bounded = left =!= Null && right =!= Null;
  naturalDomain = iSafe[FunctionDomain[expr, Global`x, Reals], True];
  domain = If[bounded,
    iSafe[
      Reduce[naturalDomain && left <= Global`x <= right, Global`x, Reals],
      left <= Global`x <= right
    ],
    naturalDomain
  ];
  xRules = iSafe[
    Solve[expr == 0 && domain, Global`x, Reals],
    {}
  ];
  y0 = If[TrueQ[iSafe[Simplify[domain /. Global`x -> 0], False]],
    Quiet[Check[expr /. Global`x -> 0, Missing["Undefined"]]],
    Missing["OutsideDomain"]
  ];
  derivative = Quiet[Check[D[expr, Global`x], $Failed]];
  criticalRules = If[derivative === $Failed,
    {},
    iSafe[Solve[derivative == 0 && domain, Global`x, Reals], {}]
  ];
  range = iSafe[
    FunctionRange[{expr, domain}, Global`x, Global`y, Reals],
    Missing["TimedOut"]
  ];
  <|
    "Function" -> expr,
    "Domain" -> domain,
    "Range" -> range,
    "XIntercepts" ->
      If[xRules === {}, {}, ({Global`x, 0} /. xRules)//Simplify],
    "YIntercept" -> If[MissingQ[y0], y0, {0, y0}],
    "CriticalPoints" ->
      If[criticalRules === {}, {}, ({Global`x, expr} /. criticalRules)]//Simplify ,
    "PlotBounds" -> If[bounded, {left, right}, {-10, 10}]
  |>
];

iPrintAnalysis[data_, numeric_: False, digits_: 6] := Module[
  {format, keys},
  format[value_] :=
    If[numeric && !MissingQ[value], N[value, digits], value];
  keys = {
    "Function", "Domain", "Range", "XIntercepts", "YIntercept",
    "CriticalPoints"
  };
  Scan[
    Print[Style[# <> ": ", Bold], format[data[#]]] &,
    keys
  ];
];

iAnalysisPlot[data_] := Module[{bounds = data["PlotBounds"]},
  Plot[
    Evaluate[data["Function"]],
    {Global`x, bounds[[1]], bounds[[2]]},
    PlotRange -> Automatic,
    PlotPoints -> iSetting["PlotPoints"],
    MaxRecursion -> iSetting["MaxRecursion"],
    PerformanceGoal -> "Speed",
    GridLines -> Automatic,
    ImageSize -> iSetting["ImageSize"],
    PlotStyle -> Directive[Blue, Thick]
  ]
];

ERPlot[expr_, left_: Null, right_: Null] := Module[{data},
  data = ERPlotCore[expr, left, right];
  iPrintAnalysis[data];
  iAnalysisPlot[data]
];

NERPlot[expr_, digits_: 6, left_: Null, right_: Null] := Module[{data},
  data = ERPlotCore[expr, left, right];
  iPrintAnalysis[data, True, digits];
  iAnalysisPlot[data]
];

(* ---------------------------------------------------------------------- *)
(* Numerical methods                                                       *)
(* ---------------------------------------------------------------------- *)

Options[TrapeziumByCount] = {"PrintResult" -> True};
Options[TrapeziumByWidth] = Options[TrapeziumByCount];

TrapeziumByCount::invalidn =
  "The number of trapeziums `1` must be a positive integer.";
TrapeziumByCount::badf =
  "The function is not finite and real at x=`1`.";

TrapeziumByCount[f_, a_, b_, n_, OptionsPattern[]] := Module[
  {left = a, right = b, sign = 1, h, previous, current, total},
  If[!(IntegerQ[n] && n > 0),
    Message[TrapeziumByCount::invalidn, n];
    Return[$Failed]
  ];
  If[TrueQ[left == right], Return[0]];
  If[TrueQ[left > right],
    {left, right} = {right, left};
    sign = -1
  ];
  h = (right - left)/n;
  previous = Quiet[Check[f[left], $Failed]];
  If[!iFiniteRealQ[previous],
    Message[TrapeziumByCount::badf, left];
    Return[$Failed]
  ];
  total = 0;
  Do[
    current = Quiet[Check[f[left + i h], $Failed]];
    If[!iFiniteRealQ[current],
      Message[TrapeziumByCount::badf, left + i h];
      Return[$Failed, Module]
    ];
    total += (previous + current)/2;
    previous = current,
    {i, 1, n}
  ];
  total = sign h total;
  If[TrueQ[OptionValue["PrintResult"]],
    Print[total, " units squared"]
  ];
  total
];

TrapeziumByWidth::invalid =
  "The requested width `1` must be a positive real number.";
TrapeziumByWidth[f_, a_, b_, width_, OptionsPattern[]] := Module[{count},
  If[!iFiniteRealQ[width] || !TrueQ[width > 0],
    Message[TrapeziumByWidth::invalid, width];
    Return[$Failed]
  ];
  If[TrueQ[a == b], Return[0]];
  count = Max[1, Round[Abs[b - a]/width]];
  TrapeziumByCount[
    f, a, b, count,
    "PrintResult" -> OptionValue["PrintResult"]
  ]
];

VisualiseTrapezium::invalid =
  "The number of trapeziums `1` must be a positive integer.";
VisualiseTrapezium[f_, a_, b_, n_] := Module[
  {left = Min[a, b], right = Max[a, b], h, nodes, values, polygons,
   var},
  If[!(IntegerQ[n] && n > 0),
    Message[VisualiseTrapezium::invalid, n];
    Return[$Failed]
  ];
  If[TrueQ[left == right], Return[$Failed]];
  h = (right - left)/n;
  nodes = Table[left + i h, {i, 0, n}];
  values = Quiet[Check[f /@ nodes, $Failed]];
  If[values === $Failed || !AllTrue[values, iFiniteRealQ],
    Message[TrapeziumByCount::badf, "a sample point"];
    Return[$Failed]
  ];
  polygons = Table[
    Polygon[{
      {nodes[[i]], 0},
      {nodes[[i]], values[[i]]},
      {nodes[[i + 1]], values[[i + 1]]},
      {nodes[[i + 1]], 0}
    }],
    {i, 1, n}
  ];
  Show[
    Graphics[{EdgeForm[Gray], Directive[Orange, Opacity[.35]], polygons}],
    Plot[
      f[var],
      {var, left, right},
      PlotPoints -> iSetting["PlotPoints"],
      MaxRecursion -> iSetting["MaxRecursion"],
      PerformanceGoal -> "Speed",
      PlotStyle -> Directive[Blue, Thick]
    ],
    PlotRange -> All,
    Frame -> True,
    FrameLabel -> {"x", "f(x)"},
    ImageSize -> iSetting["ImageSize"]
  ]
];

Options[BisectionMethod] = {
  "PrintTable" -> True,
  "Tolerance" -> None
};
BisectionMethod::invalidn =
  "The iteration count `1` must be a positive integer.";
BisectionMethod::badf =
  "The function is not finite and real at an interval endpoint.";
BisectionMethod::bracket =
  "The interval does not bracket a sign change.";

BisectionMethod[f_, a0_, b0_, n_, OptionsPattern[]] := Module[
  {a = a0, b = b0, fa, fb, mid = a0, fm, previous = a0,
   history, printQ, tolerance, used = 0},
  If[!(IntegerQ[n] && n > 0),
    Message[BisectionMethod::invalidn, n];
    Return[$Failed]
  ];
  If[TrueQ[a > b], {a, b} = {b, a}];
  fa = Quiet[Check[f[a], $Failed]];
  fb = Quiet[Check[f[b], $Failed]];
  If[!iFiniteRealQ[fa] || !iFiniteRealQ[fb],
    Message[BisectionMethod::badf];
    Return[$Failed]
  ];
  If[TrueQ[PossibleZeroQ[fa]], Return[a]];
  If[TrueQ[PossibleZeroQ[fb]], Return[b]];
  If[!TrueQ[Sign[fa] Sign[fb] < 0],
    Message[BisectionMethod::bracket];
    Return[$Failed]
  ];
  printQ = TrueQ[OptionValue["PrintTable"]];
  tolerance = OptionValue["Tolerance"];
  history = If[printQ, ConstantArray[Null, n], {}];
  Do[
    mid = (a + b)/2;
    fm = Quiet[Check[f[mid], $Failed]];
    If[!iFiniteRealQ[fm],
      Message[BisectionMethod::badf];
      Return[$Failed, Module]
    ];
    used = i;
    If[printQ,
      history[[i]] =
        {i, N[mid], N[mid - previous], N[fm], N[a], N[b], N[b - a]}
    ];
    If[TrueQ[PossibleZeroQ[fm]], Break[]];
    If[TrueQ[Sign[fa] Sign[fm] < 0],
      b = mid; fb = fm,
      a = mid; fa = fm
    ];
    If[NumericQ[tolerance] && tolerance > 0 &&
        TrueQ[Abs[b - a] <= tolerance],
      Break[]
    ];
    previous = mid,
    {i, 1, n}
  ];
  If[printQ,
    Print[
      Grid[
        Prepend[
          Take[history, used],
          {"Iteration", "Approximation", "Change", "f(x)", "a", "b",
           "Width"}
        ],
        Frame -> All
      ]
    ]
  ];
  mid
];

Options[NewtonMethod] = {
  "PrintTable" -> True,
  "Tolerance" -> None
};
NewtonMethod::invalidn =
  "The iteration count `1` must be a positive integer.";
NewtonMethod::badx =
  "The function or derivative is invalid at x=`1`.";
NewtonMethod::zeroderivative =
  "The derivative is zero at x=`1`; Newton's method cannot continue.";

NewtonMethod[f_, x0_, n_, OptionsPattern[]] := Module[
  {x = x0, next = x0, value, slope, derivative, printQ, tolerance,
   history, used = 0},
  If[!(IntegerQ[n] && n > 0),
    Message[NewtonMethod::invalidn, n];
    Return[$Failed]
  ];
  If[!iFiniteRealQ[x0],
    Message[NewtonMethod::badx, x0];
    Return[$Failed]
  ];
  derivative = iSafe[Derivative[1][f], $Failed];
  If[derivative === $Failed,
    Message[NewtonMethod::badx, x0];
    Return[$Failed]
  ];
  printQ = TrueQ[OptionValue["PrintTable"]];
  tolerance = OptionValue["Tolerance"];
  history = If[printQ, ConstantArray[Null, n], {}];
  Do[
    value = Quiet[Check[f[x], $Failed]];
    slope = Quiet[Check[derivative[x], $Failed]];
    If[!iFiniteRealQ[value] || !iFiniteRealQ[slope],
      Message[NewtonMethod::badx, x];
      Return[$Failed, Module]
    ];
    If[TrueQ[PossibleZeroQ[slope]],
      Message[NewtonMethod::zeroderivative, x];
      Return[$Failed, Module]
    ];
    next = x - value/slope;
    used = i;
    If[printQ,
      history[[i]] = {i, N[next], N[next - x], N[f[next]]}
    ];
    If[NumericQ[tolerance] && tolerance > 0 &&
        TrueQ[Abs[next - x] <= tolerance],
      x = next;
      Break[]
    ];
    x = next,
    {i, 1, n}
  ];
  If[printQ,
    Print[
      Grid[
        Prepend[
          Take[history, used],
          {"Iteration", "Approximation", "Change", "f(x)"}
        ],
        Frame -> All
      ]
    ]
  ];
  x
];

(* ---------------------------------------------------------------------- *)
(* Documentation and test launcher                                        *)
(* ---------------------------------------------------------------------- *)

$categories = <|
  "Algebra and geometry" -> {
    "compsq", "pyth", "heron"
  },
  "Calculus and solving" -> {
    "NormalLine", "TangentLine", "DTR", "RTD", "DomSolve",
    "DomVarSolve"
  },
  "Numerical methods" -> {
    "TrapeziumByCount", "TrapeziumByWidth", "VisualiseTrapezium",
    "BisectionMethod", "NewtonMethod"
  },
  "Plotting" -> {
    "ManPlot", "QMP", "QuickPlot", "QP", "ERPlot", "NERPlot"
  },
  "Learning and maintenance" -> {
    "SetToolkitPerformanceProfile", "BenchmarkLaptop", "ExplainFunction",
    "ListFunctions", "RunTestAll", "RunToolkitTests"
  }
|>;

(* Keep the public registry and ListFunctions[] categories in one source of truth. *)
$ToolkitFunctions = DeleteDuplicates @ Flatten @ Values[$categories];

$optionGuidance = <|
  "TrapeziumByCount" ->
    "\"PrintResult\" -> True prints the estimate; False returns it quietly.",
  "TrapeziumByWidth" ->
    "\"PrintResult\" -> True prints the estimate; False returns it quietly.",
  "BisectionMethod" ->
    "\"PrintTable\" -> True; \"Tolerance\" -> None. Use a positive tolerance for early stopping.",
  "NewtonMethod" ->
    "\"PrintTable\" -> True; \"Tolerance\" -> None. Use a positive tolerance for early stopping.",
  "BenchmarkLaptop" ->
    "\"ApplyRecommendation\" -> False and \"PrintReport\" -> True.",
  "RunTestAll" ->
    "\"PrintReport\" -> True and \"StopOnFailure\" -> False.",
  "RunToolkitTests" ->
    "No options. This is an alias for RunTestAll[]."
|>;

iUsage[name_String] := Module[{symbol, usage},
  symbol = Symbol["spd`" <> name];
  usage = Quiet @ Check[
    MessageName[Evaluate[symbol], "usage"],
    Missing["NotAvailable"]
  ];
  If[
    StringQ[usage],
    usage,
    "No usage documentation is registered for " <> name <> "."
  ]
];

iOptionText[name_String] :=
  Lookup[
    $optionGuidance,
    name,
    "No rule-based options. Optional positional arguments, if any, are shown in the usage text."
  ];

iCategory[name_String] := FirstCase[
  Normal[$categories],
  (category_ -> names_) /; MemberQ[names, name] :> category,
  "Uncategorised"
];

ExplainFunction::unknown =
  "No toolkit documentation was found for `1`.";
ExplainFunction[symbol_Symbol] := ExplainFunction[SymbolName[symbol]];
ExplainFunction[name_String] := Module[{usage, optionText},
  If[!MemberQ[$ToolkitFunctions, name],
    Message[ExplainFunction::unknown, name];
    Return[$Failed]
  ];
  usage = iUsage[name];
  optionText = iOptionText[name];
  Framed[
    Column[{
      Style[name, Bold, 16],
      Style[iCategory[name], Darker[Blue], 11],
      Style["How to use", Bold, 12],
      Style[usage, 12],
      Style["Options", Bold, 12],
      Style[optionText, 12]
    }],
    Background -> Lighter[Gray, .92],
    FrameStyle -> LightGray,
    FrameMargins -> 10
  ]
];

ListFunctions[] := Column[
  KeyValueMap[
    Function[{category, names},
      Column[{
        Style[category, Bold, 14, Darker[Blue]],
        Grid[
          Prepend[
            ({Style[#, Bold], iUsage[#], iOptionText[#]} &) /@ names,
            {
              Style["Function", Bold],
              Style["How to use", Bold],
              Style["Options available", Bold]
            }
          ],
          Frame -> All,
          Alignment -> Left,
          ItemSize -> {{16, 55, 38}, Automatic},
          Background -> {None, {Lighter[Blue, .9], White, Lighter[Gray, .95]}}
        ]
      }]
    ],
    $categories
  ],
  Spacings -> 1.2
];

iGraphicsQ[expr_] :=
  MatchQ[Head[expr], Graphics | Graphics3D] || !FreeQ[expr, _Graphics];

iAlgebraicallyZeroQ[expr_] :=
  TrueQ[PossibleZeroQ[Quiet[Expand[expr]]]];

$ToolkitTestSpecs = <|
  "compsq" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iAlgebraicallyZeroQ[compsq[2, -8, 3, Global`x] -
        (2 (Global`x - 2)^2 - 5)]
    ]|>,
    <|"Case" -> "edge: zero leading coefficient", "Test" -> HoldComplete[
      SameQ[Quiet[compsq[0, 2, 3]], $Failed]
    ]|>
  },
  "pyth" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[pyth[3, 4], 5]
    ]|>,
    <|"Case" -> "edge: zero legs", "Test" -> HoldComplete[
      SameQ[pyth[0, 0], 0]
    ]|>
  },
  "heron" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[heron[3, 4, 5], 6]
    ]|>,
    <|"Case" -> "edge: invalid triangle", "Test" -> HoldComplete[
      SameQ[Quiet[heron[1, 1, 3]], $Failed]
    ]|>
  },
  "NormalLine" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iAlgebraicallyZeroQ[
        (Global`y /. First[NormalLine[Global`x^2, 1]]) -
          (3/2 - Global`x/2)
      ]
    ]|>,
    <|"Case" -> "edge: vertical normal", "Test" -> HoldComplete[
      SameQ[Quiet[NormalLine[Global`x^2, 0]], {Global`x == 0}]
    ]|>
  },
  "TangentLine" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iAlgebraicallyZeroQ[
        (Global`y /. First[TangentLine[Global`x^2, 1]]) -
          (2 Global`x - 1)
      ]
    ]|>,
    <|"Case" -> "edge: undefined point", "Test" -> HoldComplete[
      SameQ[Quiet[TangentLine[1/Global`x, 0]], $Failed]
    ]|>
  },
  "DTR" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[DTR[180], Pi]
    ]|>,
    <|"Case" -> "edge: zero", "Test" -> HoldComplete[
      SameQ[DTR[0], 0]
    ]|>
  },
  "RTD" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[RTD[Pi], 180]
    ]|>,
    <|"Case" -> "edge: zero", "Test" -> HoldComplete[
      SameQ[RTD[0], 0]
    ]|>
  },
  "DomSolve" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[
        Sort[Global`x /. DomSolve[Global`x^2 == 4, -5, 5]],
        {-2, 2}
      ]
    ]|>,
    <|"Case" -> "edge: no solution in interval", "Test" -> HoldComplete[
      SameQ[DomSolve[Global`x^2 == 4, 0, 1], {}]
    ]|>
  },
  "DomVarSolve" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[
        Global`t /. DomVarSolve[Global`t^2 == 9, 0, 10, Global`t],
        {3}
      ]
    ]|>,
    <|"Case" -> "edge: reversed bounds", "Test" -> HoldComplete[
      SameQ[
        Quiet[DomVarSolve[Global`t == 1, 2, -2, Global`t]],
        $Failed
      ]
    ]|>
  },
  "ManPlot" -> {
    <|"Case" -> "normal: constructs an interactive plot", "Test" -> HoldComplete[
      MemberQ[
        {Manipulate, DynamicModule},
        Head[ManPlot[
          Global`a, -1, 1, Global`a Global`x, -2, 2, All
        ]]
      ]
    ]|>,
    <|"Case" -> "edge: parameter remains held", "Test" -> HoldComplete[
      MemberQ[Attributes[ManPlot], HoldAll]
    ]|>
  },
  "QMP" -> {
    <|"Case" -> "normal: constructs a quick interactive plot", "Test" -> HoldComplete[
      MemberQ[
        {Manipulate, DynamicModule},
        Head[QMP[Global`a, Global`a Global`x]]
      ]
    ]|>,
    <|"Case" -> "edge: quick-range wrapper exists", "Test" -> HoldComplete[
      Length[DownValues[QMP]] == 1
    ]|>
  },
  "QuickPlot" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iGraphicsQ[QuickPlot[Global`x^2, -2, 2, Automatic]]
    ]|>,
    <|"Case" -> "edge: empty expression list", "Test" -> HoldComplete[
      iGraphicsQ[QuickPlot[{}, -2, 2, Automatic]]
    ]|>
  },
  "QP" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iGraphicsQ[QP[Global`x^2]]
    ]|>,
    <|"Case" -> "edge: empty expression list", "Test" -> HoldComplete[
      iGraphicsQ[QP[{}]]
    ]|>
  },
  "ERPlot" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iGraphicsQ[ERPlot[Global`x^2 - 4, -5, 5]]
    ]|>,
    <|"Case" -> "edge: discontinuous function", "Test" -> HoldComplete[
      iGraphicsQ[ERPlot[1/Global`x, -2, 2]]
    ]|>
  },
  "NERPlot" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iGraphicsQ[NERPlot[Global`x^2 - 4, 6, -5, 5]]
    ]|>,
    <|"Case" -> "edge: no real intercept", "Test" -> HoldComplete[
      iGraphicsQ[NERPlot[Global`x^2 + 1, 4, -2, 2]]
    ]|>
  },
  "TrapeziumByCount" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      Abs[
        N[TrapeziumByCount[
          Function[u, u^2], 0, 1, 100, "PrintResult" -> False
        ]] - 1/3
      ] < .001
    ]|>,
    <|"Case" -> "edge: invalid strip count", "Test" -> HoldComplete[
      SameQ[
        Quiet[TrapeziumByCount[
          Function[u, u^2], 0, 1, 0, "PrintResult" -> False
        ]],
        $Failed
      ]
    ]|>
  },
  "TrapeziumByWidth" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[
        TrapeziumByWidth[
          Function[u, u], 0, 1, 5, "PrintResult" -> False
        ],
        1/2
      ]
    ]|>,
    <|"Case" -> "edge: invalid width", "Test" -> HoldComplete[
      SameQ[
        Quiet[TrapeziumByWidth[
          Function[u, u], 0, 1, 0, "PrintResult" -> False
        ]],
        $Failed
      ]
    ]|>
  },
  "VisualiseTrapezium" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      iGraphicsQ[VisualiseTrapezium[Function[u, u^2], 0, 1, 4]]
    ]|>,
    <|"Case" -> "edge: invalid strip count", "Test" -> HoldComplete[
      SameQ[
        Quiet[VisualiseTrapezium[Function[u, u^2], 0, 1, -1]],
        $Failed
      ]
    ]|>
  },
  "BisectionMethod" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      Abs[
        N[BisectionMethod[
          Function[u, u^2 - 2], 1, 2, 25, "PrintTable" -> False
        ]] - Sqrt[2]
      ] < 10^-6
    ]|>,
    <|"Case" -> "edge: no sign change", "Test" -> HoldComplete[
      SameQ[
        Quiet[BisectionMethod[
          Function[u, u^2 + 1], -1, 1, 5, "PrintTable" -> False
        ]],
        $Failed
      ]
    ]|>
  },
  "NewtonMethod" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      Abs[
        N[NewtonMethod[
          Function[u, u^2 - 2], 1.5, 8, "PrintTable" -> False
        ]] - Sqrt[2]
      ] < 10^-10
    ]|>,
    <|"Case" -> "edge: zero derivative", "Test" -> HoldComplete[
      SameQ[
        Quiet[NewtonMethod[
          Function[u, u^2 + 1], 0, 2, "PrintTable" -> False
        ]],
        $Failed
      ]
    ]|>
  },
  "SetToolkitPerformanceProfile" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      AssociationQ[SetToolkitPerformanceProfile["LowMemory"]]
    ]|>,
    <|"Case" -> "edge: unknown profile", "Test" -> HoldComplete[
      SameQ[
        Quiet[SetToolkitPerformanceProfile["UnknownProfile"]],
        $Failed
      ]
    ]|>
  },
  "BenchmarkLaptop" -> {
    <|"Case" -> "normal: produces recommendation", "Test" -> HoldComplete[
      Module[{result = BenchmarkLaptop[
        "ApplyRecommendation" -> False,
        "PrintReport" -> False
      ]},
        AssociationQ[result] &&
          MemberQ[{"LowMemory", "Balanced"}, result["Recommendation"]]
      ]
    ]|>,
    <|"Case" -> "edge: recommendation is a valid profile", "Test" -> HoldComplete[
      MemberQ[{"LowMemory", "Balanced"}, $ToolkitPerformanceProfile]
    ]|>
  },
  "ExplainFunction" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      SameQ[Head[ExplainFunction["QuickPlot"]], Framed]
    ]|>,
    <|"Case" -> "edge: unknown function", "Test" -> HoldComplete[
      SameQ[Quiet[ExplainFunction["NotAFunction"]], $Failed]
    ]|>
  },
  "ListFunctions" -> {
    <|"Case" -> "normal", "Test" -> HoldComplete[
      With[{reference = ListFunctions[]},
        SameQ[Head[reference], Column] &&
          FreeQ[reference, _MessageName]
      ]
    ]|>,
    <|"Case" -> "registry is synchronised", "Test" -> HoldComplete[
      MemberQ[$ToolkitFunctions, "ListFunctions"] &&
        Sort[$ToolkitFunctions] ===
          Sort[DeleteDuplicates @ Flatten @ Values[$categories]]
    ]|>,
    <|"Case" -> "cut-down registry contains no removed-prefixed functions", "Test" -> HoldComplete[
      AllTrue[$ToolkitFunctions, Not @ StringStartsQ[#, "spd"] &]
    ]|>
  },
  "RunTestAll" -> {
    <|"Case" -> "normal: definition exists", "Test" -> HoldComplete[
      Length[DownValues[RunTestAll]] > 0
    ]|>,
    <|"Case" -> "edge: invalid selection is rejected", "Test" -> HoldComplete[
      FailureQ[RunTestAll["NotAFunction", "PrintReport" -> False]]
    ]|>
  },
  "RunToolkitTests" -> {
    <|"Case" -> "normal: compatibility definition exists", "Test" -> HoldComplete[
      Length[DownValues[RunToolkitTests]] > 0
    ]|>,
    <|"Case" -> "edge: documented in registry", "Test" -> HoldComplete[
      MemberQ[$ToolkitFunctions, "RunToolkitTests"]
    ]|>
  }
|>;

Options[RunTestAll] = {
  "PrintReport" -> True,
  "StopOnFailure" -> False
};

RunTestAll::unknown =
  "No built-in tests are registered for: `1`.";
RunTestAll::badselection =
  "The selection must be All, a function-name string, or a list of function-name strings.";

iRunOneToolkitCase[functionName_String, case_Association] := Module[
  {elapsed, outcome, passed},
  {elapsed, outcome} = AbsoluteTiming[
    Quiet[
      Block[
        {$Output = {}, $HistoryLength = 0},
        CheckAbort[ReleaseHold[case["Test"]], False]
      ]
    ]
  ];
  passed = TrueQ[outcome];
  <|
    "Function" -> functionName,
    "Case" -> case["Case"],
    "Passed" -> passed,
    "TimeSeconds" -> elapsed
  |>
];

RunTestAll[
    selection_: All,
    opts : OptionsPattern[]
  ] := Module[
  {requested, unknown, results = {}, result, originalProfile,
   stopQ, printQ, functionSummary, detailRows, passedCount,
   failedCount, totalTime, report, stopTag},

  requested = Which[
    selection === All,
      Keys[$ToolkitTestSpecs],
    StringQ[selection],
      {selection},
    ListQ[selection] && AllTrue[selection, StringQ],
      DeleteDuplicates[selection],
    True,
      Message[RunTestAll::badselection];
      Return[Failure["InvalidSelection", <|"Selection" -> selection|>]]
  ];

  unknown = Complement[requested, Keys[$ToolkitTestSpecs]];
  If[unknown =!= {},
    Message[RunTestAll::unknown, StringRiffle[unknown, ", "]];
    Return[Failure["UnknownFunctions", <|"Functions" -> unknown|>]]
  ];

  stopQ = TrueQ[OptionValue["StopOnFailure"]];
  printQ = TrueQ[OptionValue["PrintReport"]];
  originalProfile = $ToolkitPerformanceProfile;
  stopTag = Unique["stop"];

  Catch[
    Scan[
      Function[functionName,
        Scan[
          Function[case,
            result = iRunOneToolkitCase[functionName, case];
            AppendTo[results, result];
            If[stopQ && !TrueQ[result["Passed"]], Throw[Null, stopTag]]
          ],
          $ToolkitTestSpecs[functionName]
        ]
      ],
      requested
    ],
    stopTag
  ];

  $ToolkitPerformanceProfile = originalProfile;
  passedCount = Count[Lookup[results, "Passed"], True];
  failedCount = Length[results] - passedCount;
  totalTime = Total[Lookup[results, "TimeSeconds"]];

  functionSummary = KeyValueMap[
    Function[{functionName, rows},
      {
        functionName,
        Count[Lookup[rows, "Passed"], True],
        Length[rows],
        If[AllTrue[Lookup[rows, "Passed"], TrueQ],
          Style["PASS", Bold, Darker[Green]],
          Style["FAIL", Bold, Red]
        ],
        NumberForm[Total[Lookup[rows, "TimeSeconds"]], {7, 4}]
      }
    ],
    GroupBy[results, #["Function"] &]
  ];

  detailRows = ({
      #["Function"],
      #["Case"],
      If[TrueQ[#["Passed"]],
        Style["PASS", Bold, Darker[Green]],
        Style["FAIL", Bold, Red]
      ],
      NumberForm[#["TimeSeconds"], {7, 4}]
    } &) /@ results;

  report = <|
    "PassedCases" -> passedCount,
    "FailedCases" -> failedCount,
    "TotalCases" -> Length[results],
    "AllPassed" -> TrueQ[failedCount == 0],
    "TotalTimeSeconds" -> totalTime,
    "FunctionResults" -> GroupBy[results, #["Function"] &],
    "IndividualResults" -> results
  |>;

  If[printQ,
    Print[
      Style[
        Row[{
          "Unified Math Toolkit self-test: ",
          passedCount, "/", Length[results], " cases passed"
        }],
        Bold,
        16,
        If[failedCount == 0, Darker[Green], Red]
      ]
    ];
    Print[
      Grid[
        Prepend[
          functionSummary,
          {"Function", "Passed", "Cases", "Result", "Seconds"}
        ],
        Frame -> All,
        Alignment -> Left,
        Background -> {None, {Lighter[Blue, .9], White, Lighter[Gray, .95]}}
      ]
    ];
    Print[Style["Individual test cases", Bold, 14]];
    Print[
      Grid[
        Prepend[
          detailRows,
          {"Function", "Case", "Result", "Seconds"}
        ],
        Frame -> All,
        Alignment -> Left,
        Background -> {None, {Lighter[Blue, .9], White, Lighter[Gray, .95]}}
      ]
    ];
  ];
  report
];

RunToolkitTests[] := RunTestAll[];

End[];
EndPackage[];
