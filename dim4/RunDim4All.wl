(* ::Package:: *)
(* Batch verification of the unique four-element closed set on two letters
   (up to word-order duality) using LyndonASSuper.wl.
   Saves compact result files (no bulky raw remainders) and clears cache between cases.
   Run in a fresh Wolfram Language / Mathematica kernel:
     Get["/path/to/LyndonAS/dim4/RunDim4All.wl"]
*)

scriptDir = DirectoryName[$InputFileName];
If[scriptDir === "", scriptDir = NotebookDirectory[]];
repoDir = ParentDirectory[scriptDir];
Get[FileNameJoin[{repoDir, "LyndonASSuper.wl"}]];

resultsDir = FileNameJoin[{scriptDir, "results"}];
If[!DirectoryQ[resultsDir], CreateDirectory[resultsDir]];

dim4Cases = {
  "D4_1" -> {{1}, {2, 1}, {2, 2, 1}, {2}}
};

alphabetSize = 2;
letterDegrees = {1, 1};
braidingMatrix = Automatic;
tailMode = "Kharchenko";
extraConditions = True;
runSaturation = True;
runReduce = True;
buildTimeLimit = 600;
superBuildTimeLimit = 600;
superCheckTimeLimit = 600;
saturationTimeLimit = 600;
reduceTimeLimit = 600;
maxReductions = 1000000;

SetAttributes[runStage, HoldRest];
runStage[name_, expr_, seconds_, timedOutSym_] := Module[{ans},
  ans = TimeConstrained[expr, seconds,
    Failure["TimeLimit", <|"Stage" -> name, "Seconds" -> seconds|>]];
  If[MatchQ[ans, Failure["TimeLimit", _]], AppendTo[timedOutSym, name]];
  If[FailureQ[ans], Throw[<|"Status" -> "Incomplete", "Stage" -> name,
    "Failure" -> ans|>, "dim4Run"]];
  ans
];

runOneCase[caseName_String, u_List] := Module[
  {timedOut = {}, eqCounts = Missing["NotComputed"], res, summary,
   construction, superConstruction, rawReport, condReport, solReport,
   solVal, slimRes, outFile, start = AbsoluteTime[], elapsed},
  Print["=== Running ", caseName, " ==="];
  res = Catch[
    construction = runStage["Original construction",
      BuildConstruction[u, "AlphabetSize" -> alphabetSize,
        "LetterDegrees" -> letterDegrees, "BraidingMatrix" -> braidingMatrix,
        "TailMode" -> tailMode], buildTimeLimit, timedOut];
    superConstruction = runStage["Super-letter conversion",
      BuildSuperConstruction[construction, "MaxReductions" -> maxReductions],
      superBuildTimeLimit, timedOut];
    rawReport = runStage["Triple and original-relation checks",
      SuperGroebnerConditions[superConstruction, "MaxReductions" -> maxReductions],
      superCheckTimeLimit, timedOut];
    condReport = rawReport;
    If[TrueQ[runSaturation],
      condReport = SaturateCoefficientConditions[rawReport,
        construction["BraidingMatrix"], extraConditions, saturationTimeLimit];
      If[FailureQ[condReport], Throw[<|"Status" -> "Incomplete", "Stage" -> "Saturation",
        "Failure" -> condReport|>, "dim4Run"]];
      If[MatchQ[condReport["SaturationStatus"], Missing["TimeLimit"]],
        AppendTo[timedOut, "Saturation"]]];
    eqCounts = {Length[rawReport["CoefficientPolynomials"]],
      Length[condReport["CoefficientPolynomials"]]};
    solReport = If[TrueQ[runReduce],
      SolveCoefficientConditions[condReport, extraConditions, reduceTimeLimit],
      Missing["NotRequested"]];
    If[AssociationQ[solReport] && MatchQ[solReport["Result"], Missing["TimeLimit"]],
      AppendTo[timedOut, "Reduce"]];
    <|"Status" -> If[AssociationQ[solReport] && TrueQ[solReport["Solved"]],
        "Solved", "ConditionsComputed"],
      "Construction" -> construction,
      "SuperConstruction" -> superConstruction,
      "GroebnerConditions" -> condReport,
      "Solution" -> solReport,
      "Invariants" -> ConstructionInvariants[construction, t]|>, "dim4Run"];
  elapsed = AbsoluteTime[] - start;
  solVal = With[{s = Lookup[res, "Solution", Missing["NotComputed"]]},
    If[AssociationQ[s], s["Result"], s]];
  summary = <|
    "Case" -> caseName,
    "Completed" -> (res["Status"] === "Solved" ||
      (res["Status"] === "ConditionsComputed" && !TrueQ[runReduce])),
    "TimedOut" -> (timedOut =!= {}),
    "TimedOutStages" -> timedOut,
    "EquationCounts" -> eqCounts,
    "ElapsedSeconds" -> elapsed|>;
  If[res["Status"] === "Incomplete",
    AssociateTo[summary, {"FailedStage" -> res["Stage"],
      "FailureReason" -> First[res["Failure"]]}]];
  slimRes = <|
    "Case" -> caseName,
    "Status" -> res["Status"],
    "U" -> Lookup[Lookup[res, "Construction", <||>], "U", u],
    "Phi" -> Lookup[Lookup[res, "Construction", <||>], "Phi", Missing["NotComputed"]],
    "TailWords" -> Lookup[Lookup[res, "Construction", <||>], "TailWords", Missing["NotComputed"]],
    "TailParameters" -> Lookup[Lookup[res, "Construction", <||>], "TailParameters", Missing["NotComputed"]],
    "Parameters" -> Lookup[Lookup[res, "Construction", <||>], "Parameters", Missing["NotComputed"]],
    "BraidingMatrix" -> Lookup[Lookup[res, "Construction", <||>], "BraidingMatrix", Missing["NotComputed"]],
    "Equations" -> Lookup[Lookup[res, "GroebnerConditions", <||>], "Equations", Missing["NotComputed"]],
    "Solution" -> solVal,
    "SuperRules" -> If[solVal === False, Omitted,
      Lookup[Lookup[res, "SuperConstruction", <||>], "SuperRules", Missing["NotComputed"]]],
    "Invariants" -> Lookup[res, "Invariants", Missing["NotComputed"]],
    "RunSummary" -> summary|>;
  outFile = FileNameJoin[{resultsDir, caseName <> "-result.wl"}];
  Put[slimRes, outFile];
  Print["  Status: ", res["Status"], " | Equations: ", eqCounts,
    " | Time: ", NumberForm[elapsed, {5, 2}], "s"];
  Print["  Solution: ", solVal];
  ClearSystemCache[];
  <|"Case" -> caseName,
    "U" -> slimRes["U"],
    "Phi" -> slimRes["Phi"],
    "TailWords" -> slimRes["TailWords"],
    "TailParameters" -> slimRes["TailParameters"],
    "EquationCounts" -> eqCounts,
    "Solution" -> solVal,
    "RunSummary" -> summary,
    "ResultFile" -> FileNameJoin[{"results", caseName <> "-result.wl"}]|>
];

dim4Summary = KeyValueMap[runOneCase, Association[dim4Cases]];
Put[dim4Summary, FileNameJoin[{scriptDir, "dim4-summary.wl"}]];

mdLines = Join[
  {"# Global Dimension 4 Verification Summary", "",
   "Generated by `RunDim4All.wl` using `LyndonASSuper.wl` (`tailMode = \"Kharchenko\"`).", "",
   "| Case | Completed | Equations (raw, saturated) | Solution | Result File |",
   "| --- | --- | --- | --- | --- |"},
  Function[entry,
    "| " <> entry["Case"] <>
    " | " <> ToString[entry["RunSummary"]["Completed"]] <>
    " | `" <> ToString[entry["EquationCounts"], InputForm] <> "`" <>
    " | `" <> StringReplace[ToString[entry["Solution"], InputForm], "|" -> "\\|"] <> "`" <>
    " | `" <> entry["ResultFile"] <> "` |"] /@ dim4Summary
];
Export[FileNameJoin[{scriptDir, "dim4-summary.md"}], StringRiffle[mdLines, "\n"] <> "\n", "Text"];

Print["\nAll 4-dimensional cases finished. Summary written to:"];
Print["  ", FileNameJoin[{scriptDir, "dim4-summary.wl"}]];
Print["  ", FileNameJoin[{scriptDir, "dim4-summary.md"}]];
