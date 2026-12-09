(* ::Package:: *)
(* Exact symbolic verification of Proposition 5.4 (sufficiency for all n >= 1)
   for the generalized down-up algebra family in Section 5 of the manuscript.

   Every word in Phi(U) uses at most 3 distinct letters, so every overlap of two
   words in Phi(U) uses at most 5 distinct letters. Since all relations in R_U
   are multihomogeneous and the parameter conditions restrict identically to any
   subset of indices, verifying that all overlap compositions reduce to zero
   modulo R_U for arbitrary n >= 2 reduces to 2 <= n <= 5.

   Run in a fresh Wolfram Language / Mathematica kernel:
     Get["/path/to/LyndonAS/downup/VerifyGeneralizedDownUp.wl"]
*)

scriptDir = DirectoryName[$InputFileName];
If[scriptDir === "", scriptDir = NotebookDirectory[]];
repoDir = ParentDirectory[scriptDir];
Get[FileNameJoin[{repoDir, "LyndonAS.wl"}]];

normPoly[{}] := {};
normPoly[p_List] := Select[
  ({#[[1, 1]], Expand[Together[Total[#[[All, 2]]]]]} & /@ GatherBy[p, First]),
  Last[#] =!= 0 &];

scalePoly[p_List, s_] := If[s === 0, {},
  normPoly[{First[#], s Last[#]} & /@ p]];

verifyGeneralizedDownUp[n_Integer] := Block[{$RecursionLimit = 4096}, Module[
  {ctx = "DownUpVerify`", u, phi, qSym, qMat, rules, firstMap, reduceWord, reducePoly,
   overlaps = 0, failures = 0, start = AbsoluteTime[], elapsed,
   maxOv, a, b, p1, p2, comp, nf, cachedWords = 0},
  Quiet[ClearAll["DownUpVerify`*"]];
  u = Join[List /@ Range[n], Flatten[Table[{i, j}, {i, 2, n}, {j, 1, i - 1}], 1]];
  phi = PhiClosedSet[u, n];
  If[FailureQ[phi], Return[phi]];

  qSym = Symbol[ctx <> "q"];
  qMat = Table[
    Which[
      i == j, qSym,
      i < j, Symbol[ctx <> "q" <> ToString[i] <> ToString[j]],
      i == n && j == 1, Symbol[ctx <> "q" <> ToString[n] <> "1"],
      True, 1/Symbol[ctx <> "q" <> ToString[j] <> ToString[i]]
    ], {i, n}, {j, n}];

  rules = Association@Table[
    Module[{rel, cijk, tail},
      If[Length[w] == 3 && w[[1]] > w[[2]] > w[[3]],
        cijk = qMat[[w[[1]], w[[2]]]] (1/qSym - qSym);
        rel = normPoly[Join[
          BraidedBracket[w, qMat],
          scalePoly[BraidedBracket[{w[[2]], w[[1]], w[[3]]}, qMat], cijk]]],
        rel = normPoly[BraidedBracket[w, qMat]]];
      If[Select[rel, First[#] === w &] =!= {{w, 1}},
        Return[Failure["NotMonic", <|"Word" -> w, "n" -> n|>]]];
      tail = scalePoly[Select[rel, First[#] =!= w &], -1];
      w -> tail
    ], {w, phi}];

  firstMap = GroupBy[phi, First];

  reduceWord[w_List] := reduceWord[w] = Module[{hit = None, len, cands, pref, suff, acc = {}},
    cachedWords++;
    Do[
      cands = Lookup[firstMap, w[[pos]], {}];
      Do[
        len = Length[head];
        If[pos + len - 1 <= Length[w] && Take[w, {pos, pos + len - 1}] === head,
          hit = {head, pos, len}; Break[]],
        {head, cands}];
      If[hit =!= None, Break[]],
      {pos, Length[w]}];
    If[hit === None, Return[{{w, 1}}]];
    pref = Take[w, hit[[2]] - 1];
    suff = Drop[w, hit[[2]] + hit[[3]] - 1];
    Do[
      acc = Join[acc, scalePoly[reduceWord[Join[pref, term[[1]], suff]], term[[2]]]],
      {term, rules[hit[[1]]]}];
    normPoly[acc]
  ];

  reducePoly[p_List] := normPoly@Flatten[
    (scalePoly[reduceWord[First[#]], Last[#]] & /@ p), 1];

  Do[
    maxOv = Min[Length[w1], Length[w2]] - 1;
    Do[
      If[Take[w1, -k] === Take[w2, k],
        overlaps++;
        a = Drop[w1, -k];
        b = Drop[w2, k];
        p1 = {Join[First[#], b], Last[#]} & /@ rules[w1];
        p2 = {Join[a, First[#]], Last[#]} & /@ rules[w2];
        comp = normPoly[Join[p2, scalePoly[p1, -1]]];
        nf = reducePoly[comp];
        If[nf =!= {}, failures++]],
      {k, 1, maxOv}],
    {w1, phi}, {w2, phi}];

  elapsed = AbsoluteTime[] - start;
  Clear[reduceWord];
  ClearSystemCache[];
  Print["n = ", n, " | |U| = ", Length[u], " | |Phi(U)| = ", Length[phi],
    " | Overlaps = ", overlaps, " | Failures = ", failures,
    " | Time = ", NumberForm[elapsed, {5, 2}], "s"];
  <|"n" -> n,
    "UCount" -> Length[u],
    "PhiCount" -> Length[phi],
    "OverlapCount" -> overlaps,
    "FailureCount" -> failures,
    "CachedWords" -> cachedWords,
    "Passed" -> (failures == 0),
    "ElapsedSeconds" -> elapsed|>
]];

downupSummary = verifyGeneralizedDownUp /@ {2, 3, 4, 5};
Put[downupSummary, FileNameJoin[{scriptDir, "downup-summary.wl"}]];

mdLines = Join[
  {"# Generalized Down-Up Algebras (Proposition 5.4) Verification Summary", "",
   "Exact symbolic verification using `VerifyGeneralizedDownUp.wl` and `LyndonAS.wl` that all overlap compositions of $R_U$ reduce to zero modulo $R_U$ under the parameter conditions of Proposition 5.4 for $2 \\leq n \\leq 5$.", "",
   "| $n$ | $|U|$ | $|\\Phi(U)|$ | Overlaps Checked | Nonzero Remainders | Passed |",
   "| --- | --- | --- | --- | --- | --- |"},
  Function[entry,
    "| " <> ToString[entry["n"]] <>
    " | " <> ToString[entry["UCount"]] <>
    " | " <> ToString[entry["PhiCount"]] <>
    " | " <> ToString[entry["OverlapCount"]] <>
    " | " <> ToString[entry["FailureCount"]] <>
    " | " <> ToString[entry["Passed"]] <> " |"] /@ downupSummary
];
Export[FileNameJoin[{scriptDir, "downup-summary.md"}], StringRiffle[mdLines, "\n"] <> "\n", "Text"];

If[AllTrue[downupSummary, TrueQ[#["Passed"]] &],
  Print["\nALL CASES (2 <= n <= 5) PASSED!"],
  Print["\nWARNING: SOME CASES FAILED!"]];
