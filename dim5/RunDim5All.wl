(* ::Package:: *)
(* Batch verification of all three five-element closed sets on two letters
   (up to word-order duality) using LyndonASSuper.wl.
   Run in a fresh Wolfram Language / Mathematica kernel:
     Get["/path/to/LyndonAS/dim5/RunDim5All.wl"]
*)

scriptDir = DirectoryName[$InputFileName];
If[scriptDir === "", scriptDir = NotebookDirectory[]];
repoDir = ParentDirectory[scriptDir];
Get[FileNameJoin[{repoDir, "LyndonASSuper.wl"}]];

resultsDir = FileNameJoin[{scriptDir, "results"}];
If[!DirectoryQ[resultsDir], CreateDirectory[resultsDir]];

(* All 3 isomorphism classes of 5-element Lyndon closed sets on {1 < 2},
   using the exact representatives in Section 4 of the manuscript:
   - D5_1: Zhou-Lu Example 3.11(5)
   - D5_2: Zhou-Lu Example 3.11(6)
   - D5_3: Zhou-Lu Example 3.11(4) *)
dim5Cases = {
  "D5_1" -> {{1}, {2, 1}, {2, 2, 1}, {2, 2, 2, 1}, {2}},
  "D5_2" -> {{1}, {2, 1, 1}, {2, 1}, {2, 2, 1}, {2}},
  "D5_3" -> {{1}, {2, 1}, {2, 2, 1, 2, 1}, {2, 2, 1}, {2}}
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
    "Failure" -> ans|>, "dim5Run"]];
  ans
];

runOneCase[caseName_String, u_List] := Module[
  {timedOut = {}, eqCounts = Missing["NotComputed"], res, summary,
   construction, superConstruction, rawReport, condReport, solReport,
   outFile, start = AbsoluteTime[], elapsed},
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
        "Failure" -> condReport|>, "dim5Run"]];
      If[MatchQ[condReport["SaturationStatus"], Missing["TimeLimit"]],
        AppendTo[timedOut, "Saturation"]]];
    eqCounts = {Length[rawReport["CoefficientPolynomials"]],
      Length[condReport["CoefficientPolynomials"]]};
    solReport = If[TrueQ[runReduce],
      SolveCoefficientConditions[condReport, extraConditions, reduceTimeLimit],
      Missing["NotRequested"]];
    If[AssociationQ[solReport] && MatchQ[solReport["Result"], Missing["TimeLimit"]],
      AppendTo[timedOut, "Reduce"]];
    <|"Case" -> caseName,
      "Status" -> If[AssociationQ[solReport] && TrueQ[solReport["Solved"]],
        "Solved", "ConditionsComputed"],
      "Construction" -> construction,
      "SuperConstruction" -> superConstruction,
      "GroebnerConditions" -> condReport,
      "Solution" -> solReport,
      "Invariants" -> ConstructionInvariants[construction, t]|>, "dim5Run"];
  elapsed = AbsoluteTime[] - start;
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
  AssociateTo[res, "RunSummary" -> summary];
  outFile = FileNameJoin[{resultsDir, caseName <> "-result.wl"}];
  Put[res, outFile];
  Print["  Status: ", res["Status"], " | Equations: ", eqCounts,
    " | Time: ", NumberForm[elapsed, {5, 2}], "s"];
  Print["  Solution: ", With[{s = Lookup[res, "Solution", Missing["NotComputed"]]},
    If[AssociationQ[s], s["Result"], s]]];
  <|"Case" -> caseName,
    "U" -> Lookup[Lookup[res, "Construction", <||>], "U", u],
    "Phi" -> Lookup[Lookup[res, "Construction", <||>], "Phi", Missing["NotComputed"]],
    "TailWords" -> Lookup[Lookup[res, "Construction", <||>], "TailWords", Missing["NotComputed"]],
    "TailParameters" -> Lookup[Lookup[res, "Construction", <||>], "TailParameters", Missing["NotComputed"]],
    "EquationCounts" -> eqCounts,
    "Solution" -> With[{s = Lookup[res, "Solution", Missing["NotComputed"]]},
      If[AssociationQ[s], s["Result"], s]],
    "RunSummary" -> summary,
    "ResultFile" -> FileNameJoin[{"results", caseName <> "-result.wl"}]|>
];

dim5Summary = KeyValueMap[runOneCase, Association[dim5Cases]];
Put[dim5Summary, FileNameJoin[{scriptDir, "dim5-summary.wl"}]];

mdLines = Join[
  {"# Global Dimension 5 Verification Summary", "",
   "Generated by `RunDim5All.wl` using `LyndonASSuper.wl` (`tailMode = \"Kharchenko\"`).", "",
   "| Case | Completed | Equations (raw, saturated) | Solution | Result File |",
   "| --- | --- | --- | --- | --- |"},
  Function[entry,
    "| " <> entry["Case"] <>
    " | " <> ToString[entry["RunSummary"]["Completed"]] <>
    " | `" <> ToString[entry["EquationCounts"], InputForm] <> "`" <>
    " | `" <> StringReplace[ToString[entry["Solution"], InputForm], "|" -> "\\|"] <> "`" <>
    " | `" <> entry["ResultFile"] <> "` |"] /@ dim5Summary
];
Export[FileNameJoin[{scriptDir, "dim5-summary.md"}], StringRiffle[mdLines, "\n"] <> "\n", "Text"];

Print["\nAll 5-dimensional cases finished. Summary written to:"];
Print["  ", FileNameJoin[{scriptDir, "dim5-summary.wl"}]];
Print["  ", FileNameJoin[{scriptDir, "dim5-summary.md"}]];
