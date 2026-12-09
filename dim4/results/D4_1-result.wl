<|"Case" -> "D4_1", "Status" -> "Solved", 
 "U" -> {{1}, {2, 1}, {2, 2, 1}, {2}}, 
 "Phi" -> {{2, 1, 1}, {2, 2, 1, 2, 1}, {2, 2, 2, 1}}, 
 "TailWords" -> {{}, {}, {}}, "TailParameters" -> {{}, {}, {}}, 
 "Parameters" -> {q11, q12, q21, q22}, "BraidingMatrix" -> 
  {{q11, q12}, {q21, q22}}, "Equations" -> {(q11 - q22)*(q11 - q22^2) == 0, 
   -1 + q11*q12*q21 == 0, (q11 - q22^2)*(1 + q11 + q22^2) == 0, 
   1 + q11 + q11*q22 - q22^2 - q12*q21*q22^2 - q22^3 == 0}, 
 "Solution" -> (q11*q12 != 0 && q21 == 1/(q11*q12) && 
    (q22 == -Sqrt[q11] || q22 == Sqrt[q11])) || 
   ((q11 == -(-1)^(1/3) || q11 == (-1)^(2/3)) && q12 != 0 && 
    q21 == (-1 - q11)/q12 && q22 == q11), 
 "SuperRules" -> {<|"Head" -> {2, 1}, "Tail" -> {{{1, 2}, q11*q21}}|>, 
   <|"Head" -> {3, 1}, "Tail" -> {{{1, 3}, q11*q21^2}, 
      {{2, 2}, q11*q21 - q21*q22}}|>, <|"Head" -> {3, 2}, 
    "Tail" -> {{{2, 3}, q11*q12*q21^2*q22^2}}|>, 
   <|"Head" -> {4, 1}, "Tail" -> {{{1, 4}, q21}, {{2}, 1}}|>, 
   <|"Head" -> {4, 2}, "Tail" -> {{{2, 4}, q21*q22}, {{3}, 1}}|>, 
   <|"Head" -> {4, 3}, "Tail" -> {{{3, 4}, q21*q22^2}}|>}, 
 "Invariants" -> <|"Status" -> "Conditional on the super-letter Groebner \
conditions and the hypotheses of the manuscript's Kharchenko theorem", 
   "GlobalDimension" -> 4, "GKDimension" -> 4, 
   "HilbertSeries" -> 1/((1 - t)^2*(1 - t^2)*(1 - t^3)), 
   "PBWGeneratorWords" -> {{1}, {2, 1}, {2, 2, 1}, {2}}|>, 
 "RunSummary" -> <|"Case" -> "D4_1", "Completed" -> True, 
   "TimedOut" -> False, "TimedOutStages" -> {}, "EquationCounts" -> {3, 4}, 
   "ElapsedSeconds" -> 0.045956`5.113887214262281|>|>
