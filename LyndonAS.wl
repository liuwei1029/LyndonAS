(* ::Package:: *)
(* Exact, specialization-safe Lyndon/Kharchenko construction.
   Words are lists of letter indices; sparse polynomials are {{word, coefficient}, ...}.
   Coefficient equations are computed over Q[parameters], never its fraction field. *)

BeginPackage["LyndonAS`"];

LyndonLess::usage = "LyndonLess[u,v] compares words in left quasi-lex order: a proper prefix is greater.";
LyndonWordQ::usage = "LyndonWordQ[w] tests the maximal Lyndon convention of the manuscript.";
LyndonDecomposition::usage = "LyndonDecomposition[w] gives nondecreasing Lyndon atoms.";
ShirshovSplit::usage = "ShirshovSplit[w] returns the left factor and longest proper Lyndon suffix.";
ValidateClosedSet::usage = "ValidateClosedSet[U,n] returns True or a Failure explaining why U is not closed.";
PhiClosedSet::usage = "PhiClosedSet[U,n] computes the complete finite set Phi(U), with no length cutoff.";
KharchenkoTails::usage = "KharchenkoTails[w,n,mode] enumerates ALL same-multidegree tails satisfying mode (default Kharchenko).";
BraidedBracket::usage = "BraidedBracket[w,q] returns the sparse polynomial [w]_c for diagonal braiding q.";
BuildConstruction::usage = "BuildConstruction[U, options] builds every generic f_w and its bracket, with monic rules.";
SolveCoefficientConditions::usage = "SolveCoefficientConditions[report,extra,seconds] applies Reduce over Complexes to all parameters, including q_ij != 0.";
SaturateCoefficientConditions::usage = "SaturateCoefficientConditions[report,q,extra,seconds] compresses coefficient equations using t Product[q_ij]-1 and eliminates t, retaining nonzero constraints. Timeout preserves the original equations.";
ConstructionInvariants::usage = "ConstructionInvariants[data,t] gives the PBW Hilbert series and dimensions, conditional on the Groebner conditions.";

Begin["`Private`"];

LyndonLess[u_List, v_List] := Module[{i = 1, m = Min[Length[u], Length[v]]},
  (* Return inside Do exits Do, not this Module. Compare outside the loop. *)
  While[i <= m && u[[i]] === v[[i]], i++];
  If[i <= m, u[[i]] < v[[i]], Length[u] > Length[v]]
];

LyndonWordQ[w_List] := Length[w] > 0 &&
  And @@ Table[LyndonLess[Drop[w, i], w], {i, Length[w] - 1}];

LyndonDecomposition[{}] := {};
LyndonDecomposition[w_List] := Module[{k},
  (* The last atom is the longest Lyndon suffix, including w itself. *)
  k = First@Select[Range[0, Length[w] - 1], LyndonWordQ[Drop[w, #]] &];
  Append[LyndonDecomposition[Take[w, k]], Drop[w, k]]
];

ShirshovSplit[w_List] := Module[{k},
  If[Length[w] < 2 || !LyndonWordQ[w],
    Return[Failure["NotCompositeLyndon", <|"Word" -> w|>]]];
  k = First@Select[Range[1, Length[w] - 1], LyndonWordQ[Drop[w, #]] &];
  {Take[w, k], Drop[w, k]}
];

subwords[w_List] := DeleteDuplicates@Flatten[
  Table[Take[w, {i, j}], {i, Length[w]}, {j, i, Length[w]}], 1];
properLyndonFactors[w_List] := Select[subwords[w], # =!= w && LyndonWordQ[#] &];
multidegree[w_List, n_Integer] := Table[Count[w, i], {i, n}];
wordDegree[w_List, degrees_List] := Total[degrees[[w]]];
degreeLess[u_List, v_List, degrees_List] := With[
  {a = wordDegree[u, degrees], b = wordDegree[v, degrees]},
  If[a == b, LyndonLess[u, v], a < b]];

ValidateClosedSet[u_List, n_Integer] := Module[{bad, missing},
  If[n < 1 || u === {} || !And @@ (ListQ /@ u),
    Return[Failure["InvalidClosedSet", <|"U" -> u, "AlphabetSize" -> n|>]]];
  bad = Select[u, # === {} || !And @@ (IntegerQ[#] && 1 <= # <= n & /@ #) &];
  If[bad =!= {}, Return[Failure["InvalidWords", <|"Words" -> bad|>]]];
  If[Length[DeleteDuplicates[u]] != Length[u],
    Return[Failure["DuplicateWords", <|"U" -> u|>]]];
  bad = Select[u, !LyndonWordQ[#] &];
  If[bad =!= {}, Return[Failure["NotLyndon", <|"Words" -> bad|>]]];
  missing = Select[List /@ Range[n], !MemberQ[u, #] &];
  missing = Union[missing, Select[DeleteDuplicates@Flatten[
    properLyndonFactors /@ u, 1], !MemberQ[u, #] &]];
  If[missing === {}, True, Failure["NotClosed", <|"MissingLyndonFactors" -> missing|>]]
];

PhiClosedSet[u_List, n_Integer] := Module[{valid, candidates},
  valid = ValidateClosedSet[u, n]; If[FailureQ[valid], Return[valid]];
  (* If p is minimal outside U, both its Shirshov factors belong to U.
     Thus U.U contains every possible p; filtering all proper factors is essential. *)
  candidates = DeleteDuplicates@Flatten[Table[Join[a, b], {a, u}, {b, u}], 1];
  Sort[Select[candidates, LyndonWordQ[#] && !MemberQ[u, #] &&
    And @@ (MemberQ[u, #] & /@ properLyndonFactors[#]) &], LyndonLess]
];

boundedMultisetWords[counts_List, w_List, prefix_List, strictlyLess_] := Module[
  {pos = Length[prefix] + 1, maxLetter},
  If[Total[counts] == 0, Return[{prefix}]];
  maxLetter = If[strictlyLess, Length[counts], w[[pos]]];
  Flatten[Table[If[counts[[i]] == 0, {},
    boundedMultisetWords[ReplacePart[counts, i -> counts[[i]] - 1], w,
      Append[prefix, i], strictlyLess || i < w[[pos]]]],
    {i, maxLetter}], 1]
];

KharchenkoTails[w_List, n_Integer, mode_: "Kharchenko"] := Module[{bound},
  If[!LyndonWordQ[w], Return[Failure["NotLyndon", <|"Word" -> w|>]]];
  If[mode === "None", Return[{}]];
  bound = Switch[mode,
    "Kharchenko", w,
    "TriangularKharchenko", If[Length[w] < 2, Return[{}], First@ShirshovSplit[w]],
    "QuasiTriangularKharchenko", If[Length[w] < 2, Return[{}], Last@ShirshovSplit[w]],
    _, Return[Failure["UnknownTailMode", <|"Mode" -> mode|>]]];
  Sort[Select[boundedMultisetWords[multidegree[w, n], w, {}, False],
    # =!= w && LyndonLess[#, w] &&
      And @@ (LyndonLess[#, bound] & /@ LyndonDecomposition[#]) &], LyndonLess]
];

(* Sparse polynomial operations: never divide by a parameter expression. *)
normalize[p_List] := Select[
  ({#[[1, 1]], Expand[Total[#[[All, 2]]]]} & /@ GatherBy[p, First]), Last[#] =!= 0 &];
scale[p_List, s_] := normalize[({First[#], s Last[#]} & /@ p)];
add[p_List, q_List] := normalize[Join[p, q]];
multiply[p_List, q_List] := normalize@Flatten[
  Table[{Join[a[[1]], b[[1]]], a[[2]] b[[2]]}, {a, p}, {b, q}], 1];
braid[u_List, v_List, q_List] := Times @@ Flatten[Table[q[[i, j]], {i, u}, {j, v}]];

BraidedBracket[w_List, q_List] := Module[{br},
  br[{}] = {{{}, 1}};
  br[a_List] := br[a] = Module[{split, left, right, atoms},
    If[Length[a] == 1, Return[{{a, 1}}]];
    If[LyndonWordQ[a],
      split = ShirshovSplit[a]; left = br[split[[1]]]; right = br[split[[2]]];
      add[multiply[left, right], scale[multiply[right, left], -braid[split[[1]], split[[2]], q]]],
      atoms = LyndonDecomposition[a]; Fold[multiply, {{{}, 1}}, br /@ atoms]]
  ];
  br[w]
];

Options[BuildConstruction] = {"AlphabetSize" -> 2, "Letters" -> Automatic,
  "LetterDegrees" -> Automatic, "BraidingMatrix" -> Automatic,
  "TailMode" -> "Kharchenko", "ParameterContext" -> "Global`"};

BuildConstruction[u_List, OptionsPattern[]] := Module[
  {n = OptionValue["AlphabetSize"], letters = OptionValue["Letters"],
   degrees = OptionValue["LetterDegrees"], q = OptionValue["BraidingMatrix"],
   mode = OptionValue["TailMode"], context = OptionValue["ParameterContext"],
   valid, phi, tails, parameters, f, g, rules, variables, bad},
  If[!IntegerQ[n] || n < 1, Return[Failure["InvalidAlphabetSize", <||>]]];
  valid = ValidateClosedSet[u, n]; If[FailureQ[valid], Return[valid]];
  If[!StringQ[context] || !StringEndsQ[context, "`"],
    Return[Failure["InvalidParameterContext", <||>]]];
  If[letters === Automatic, letters = Table[Symbol["Global`x" <> ToString[i]], {i, n}]];
  If[Length[letters] != n || !And @@ (MatchQ[#, _Symbol] & /@ letters) ||
      Length[DeleteDuplicates[letters]] != n,
    Return[Failure["InvalidLetters", <|"Letters" -> letters|>]]];
  If[degrees === Automatic, degrees = ConstantArray[1, n]];
  If[!ListQ[degrees] || Length[degrees] != n ||
      !And @@ (IntegerQ[#] && # > 0 & /@ degrees),
    Return[Failure["InvalidLetterDegrees", <||>]]];
  (* Single-digit indices use q11, q12, ... for readable notebook output.
     Keep a separator for larger alphabets to avoid q1,11 / q11,1 collisions. *)
  If[q === Automatic, q = Table[Symbol[context <> "q" <> ToString[i] <>
    If[n <= 9, "", "x"] <> ToString[j]], {i, n}, {j, n}]];
  If[Dimensions[q] =!= {n, n}, Return[Failure["InvalidBraidingMatrix", <||>]]];
  If[!FreeQ[q, _Real | Indeterminate | _DirectedInfinity] || !FreeQ[q, Alternatives @@ letters] ||
      !And @@ (MatchQ[#, _Symbol] & /@ Variables[Flatten[q]]) ||
      !And @@ (PolynomialQ[#, Variables[{#}]] & /@ Flatten[q]),
    Return[Failure["PolynomialExactBraidingRequired", <|
      "Hint" -> "Use symbolic q_ij and impose rational identities as extra polynomial equations; do not use floating point."|>]]];
  If[MemberQ[Expand /@ Flatten[q], 0], Return[Failure["ZeroBraidingEntry", <||>]]];
  phi = PhiClosedSet[u, n];
  tails = KharchenkoTails[#, n, mode] & /@ phi;
  If[AnyTrue[tails, FailureQ], Return[First@Select[tails, FailureQ]]];
  parameters = Table[Table[Symbol[context <> "c" <> ToString[i] <> "x" <> ToString[j]],
    {j, Length[tails[[i]]]}], {i, Length[phi]}];
  If[!And @@ (MatchQ[#, _Symbol] & /@ Flatten[parameters]),
    Return[Failure["AssignedTailParameters", <|"Hint" -> "Clear the parameter context or use a fresh context."|>]]];
  If[!FreeQ[parameters, Alternatives @@ letters],
    Return[Failure["ParameterLetterCollision", <||>]]];
  f = Table[Join[{{phi[[i]], 1}}, MapThread[List, {tails[[i]], parameters[[i]]}]], {i, Length[phi]}];
  g = (Fold[add, {}, scale[BraidedBracket[First[#], q], Last[#]] & /@ #] &) /@ f;
  bad = Select[Range[Length[phi]], Function[i,
    Select[g[[i]], First[#] === phi[[i]] &] =!= {{phi[[i]], 1}} ||
      !And @@ (degreeLess[First[#], phi[[i]], degrees] & /@
        Select[g[[i]], First[#] =!= phi[[i]] &])]];
  If[bad =!= {}, Return[Failure["LeadingWordChanged", <|"Word" -> phi[[First[bad]]]|>]]];
  rules = Table[With[{p = g[[i]], w = phi[[i]]},
    <|"Head" -> w, "Tail" -> scale[Select[p, First[#] =!= w &], -1]|>], {i, Length[phi]}];
  variables = DeleteDuplicates@Join[Variables[Flatten[q]], Flatten[parameters]];
  <|"U" -> Sort[u, LyndonLess], "AlphabetSize" -> n, "Letters" -> letters,
    "LetterDegrees" -> degrees, "BraidingMatrix" -> q, "TailMode" -> mode,
    "Phi" -> phi, "TailWords" -> tails, "TailParameters" -> parameters,
    "Parameters" -> variables, "F" -> f, "G" -> g, "Rules" -> rules,
    "BraidingCondition" -> And @@ (# != 0 & /@ Flatten[q])|>
];

stripMonomialFactors[poly_, nonzeroVars_List] := Module[{p = Expand[poly], e},
  If[p === 0, Return[0]];
  Do[
    e = Exponent[p, v, Min];
    If[IntegerQ[e] && e > 0, p = Expand[p / v^e]],
    {v, nonzeroVars}];
  Last[FactorTermsList[p]]
];

SaturateCoefficientConditions[report_Association, q_List, extra_: True, seconds_: 60] := Module[
  {out = report, auxiliary = Unique["inverseBraiding"], product = Times @@ Flatten[q],
   clauses, equalities, variables, nonzeroVars, stripped, batches, curGB = {}, batch,
   gb, reduced, originalCondition},
  clauses = If[Head[extra] === And, List @@ extra, {extra}];
  equalities = (Subtract @@ # &) /@ Select[clauses, MatchQ[#, _Equal] && Length[#] == 2 &];
  variables = DeleteDuplicates@Join[report["Parameters"], Cases[Variables[equalities], _Symbol]];
  (* Only conjunctive polynomial equalities enter the ideal; other restrictions
     are retained in Condition, not converted into a different logical formula. *)
  equalities = Select[equalities, PolynomialQ[#, variables] &];
  If[!PolynomialQ[product, variables] || !FreeQ[{product, equalities}, _Real],
    Return[Failure["ExactPolynomialSaturationRequired", <||>]]];
  originalCondition = report["Condition"] && extra;
  nonzeroVars = DeleteDuplicates[Select[Flatten[q], MatchQ[#, _Symbol] &]];
  gb = TimeConstrained[Module[{},
    stripped = DeleteDuplicates[Select[
      stripMonomialFactors[#, nonzeroVars] & /@ Join[report["CoefficientPolynomials"], equalities],
      # =!= 0 &]];
    If[AnyTrue[stripped, NumberQ[#] && # =!= 0 &], Return[{1}]];
    stripped = SortBy[stripped, {LeafCount[#], ByteCount[#]} &];
    batches = Partition[stripped, UpTo[6]];
    Do[
      batch = If[curGB === {}, b,
        DeleteDuplicates[Select[
          stripMonomialFactors[Last[PolynomialReduce[#, curGB, variables,
            MonomialOrder -> DegreeReverseLexicographic]], nonzeroVars] & /@ b,
          # =!= 0 &]]];
      If[batch === {}, Continue[]];
      If[AnyTrue[batch, NumberQ[#] && # =!= 0 &], curGB = {1}; Break[]];
      curGB = Check[GroebnerBasis[Join[curGB, batch, {auxiliary product - 1}],
        variables, {auxiliary}, MonomialOrder -> EliminationOrder], $Failed];
      If[!ListQ[curGB], Break[]];
      curGB = DeleteDuplicates[Select[stripMonomialFactors[#, nonzeroVars] & /@ curGB, # =!= 0 &]];
      If[AnyTrue[curGB, NumberQ[#] && # =!= 0 &], curGB = {1}; Break[]],
      {b, batches}];
    curGB], seconds, Missing["TimeLimit"]];
  AssociateTo[out, {"OriginalCoefficientPolynomials" -> report["CoefficientPolynomials"],
    "OriginalCondition" -> originalCondition, "Parameters" -> variables,
    "Condition" -> originalCondition, "ExtraConditions" -> extra,
    "SaturationSucceeded" -> ListQ[gb]}];
  If[!ListQ[gb], AssociateTo[out, "SaturationStatus" -> gb]; Return[out]];
  reduced = Factor /@ Select[gb, FreeQ[#, auxiliary] &];
  (* Elimination gives I : product^Infinity; keep nonzero constraints to exclude
     boundary points introduced by taking the algebraic closure. *)
  AssociateTo[out, {"SaturationStatus" -> "Completed",
    "CoefficientPolynomials" -> reduced, "Equations" -> (# == 0 & /@ reduced),
    "Condition" -> ((And @@ (# == 0 & /@ reduced)) && report["BraidingCondition"] && extra)}];
  out
];

SolveCoefficientConditions[report_Association, extra_: True, seconds_: 60] := Module[{answer},
  If[AnyTrue[Lookup[report, "CoefficientPolynomials", {}], NumberQ[#] && # =!= 0 &],
    Return[<|"Result" -> False, "Solved" -> True,
      "ExactInputCondition" -> (report["Condition"] && extra), "Domain" -> Complexes|>]];
  answer = TimeConstrained[
    Reduce[report["Condition"] && extra, report["Parameters"], Complexes],
    seconds, Missing["TimeLimit"]];
  <|"Result" -> answer, "Solved" -> (FreeQ[answer, _Reduce | _Missing] && answer =!= $Failed && answer =!= $Aborted),
    "ExactInputCondition" -> (report["Condition"] && extra), "Domain" -> Complexes|>
];

ConstructionInvariants[data_Association, t_] := <|
  "Status" -> "Conditional on the super-letter Groebner conditions and the hypotheses of the manuscript's Kharchenko theorem",
  "GlobalDimension" -> Length[data["U"]], "GKDimension" -> Length[data["U"]],
  "HilbertSeries" -> Times @@ (1/(1 - t^wordDegree[#, data["LetterDegrees"]]) & /@ data["U"]),
  "PBWGeneratorWords" -> data["U"]|>;

End[];
EndPackage[];
