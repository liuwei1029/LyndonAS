(* ::Package:: *)
(* Batch verification of all eight six-element closed sets on two letters (N1--N8)
   using LyndonASSuper.wl. Run in a fresh Wolfram Language / Mathematica kernel:
     Get["/path/to/LyndonAS/dim6/RunDim6All.wl"]
*)

scriptDir = DirectoryName[$InputFileName];
If[scriptDir === "", scriptDir = NotebookDirectory[]];
repoDir = ParentDirectory[scriptDir];
Get[FileNameJoin[{repoDir, "LyndonASSuper.wl"}]];

resultsDir = FileNameJoin[{scriptDir, "results"}];
If[!DirectoryQ[resultsDir], CreateDirectory[resultsDir]];

(* All 8 isomorphism classes of 6-element Lyndon closed sets on {1 < 2}.
   N1--N5 match Examples N1--N5 in the manuscript.
   N6--N8 are the remaining three 6-element classes up to word-order duality;
   adjust the labels N6/N7/N8 if needed to match GI22 Section 9's exact numbering. *)
dim6Cases = {
  "N1" -> {{1}, {2, 1, 1, 1}, {2, 1, 1}, {2, 1}, {2, 2, 1}, {2}},
  "N2" -> {{1}, {2, 1, 1}, {2, 1}, {2, 2, 1, 1}, {2, 2, 1}, {2}},
  "N3" -> {{1}, {2, 1, 1, 1, 1}, {2, 1, 1, 1}, {2, 1, 1}, {2, 1}, {2}},
  "N4" -> {{1}, {2, 1, 1, 1}, {2, 1, 1}, {2, 1, 2, 1, 1}, {2, 1}, {2}},
  "N5" -> {{1}, {2, 1, 1}, {2, 1, 2, 1, 1}, {2, 1}, {2, 2, 1}, {2}},
  "N6" -> {{1}, {2, 1, 1, 1}, {2, 1, 1, 2, 1, 1, 1}, {2, 1, 1}, {2, 1}, {2}},
  "N7" -> {{1}, {2, 1, 1}, {2, 1, 2, 1, 1, 2, 1, 1}, {2, 1, 2, 1, 1}, {2, 1}, {2}},
  "N8" -> {{1}, {2, 1, 1}, {2, 1, 2, 1, 1}, {2, 1, 2, 1, 2, 1, 1}, {2, 1}, {2}}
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
    "Failure" -> ans|>, "dim6Run"]];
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
        "Failure" -> condReport|>, "dim6Run"]];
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
      "Invariants" -> ConstructionInvariants[construction, t]|>, "dim6Run"];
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

dim6Summary = KeyValueMap[runOneCase, Association[dim6Cases]];
Put[dim6Summary, FileNameJoin[{scriptDir, "dim6-summary.wl"}]];

(* Export a clean Markdown summary table for GitHub *)
mdLines = Join[
  {"# Global Dimension 6 Verification Summary (N1--N8)", "",
   "Generated by `RunDim6All.wl` using `LyndonASSuper.wl` (`tailMode = \"Kharchenko\"`).", "",
   "| Case | Completed | Equations (raw, saturated) | Solution | Result File |",
   "| --- | --- | --- | --- | --- |"},
  Function[entry,
    "| " <> entry["Case"] <>
    " | " <> ToString[entry["RunSummary"]["Completed"]] <>
    " | `" <> ToString[entry["EquationCounts"], InputForm] <> "`" <>
    " | `" <> StringReplace[ToString[entry["Solution"], InputForm], "|" -> "\\|"] <> "`" <>
    " | `" <> entry["ResultFile"] <> "` |"] /@ dim6Summary
];
Export[FileNameJoin[{scriptDir, "dim6-summary.md"}], StringRiffle[mdLines, "\n"] <> "\n", "Text"];

Print["\nAll 6-dimensional cases finished. Summary written to:"];
Print["  ", FileNameJoin[{scriptDir, "dim6-summary.wl"}]];
Print["  ", FileNameJoin[{scriptDir, "dim6-summary.md"}]];
