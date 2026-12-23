---- MODULE BpdfContentStream ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLES i, in_tj, saw_bt, saw_tj, out_len
vars == <<i, in_tj, saw_bt, saw_tj, out_len>>
Init ==
  /\ i = 0
  /\ in_tj = FALSE
  /\ saw_bt = FALSE
  /\ saw_tj = FALSE
  /\ out_len = 0
TokLitOrHex ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ out_len' = (out_len + 1)
  /\ in_tj' = in_tj
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
TokOpenArray ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ in_tj' = TRUE
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
  /\ out_len' = out_len
TokCloseArray ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ in_tj' = FALSE
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
  /\ out_len' = out_len
TokBT ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ saw_bt' = TRUE
  /\ in_tj' = in_tj
  /\ saw_tj' = saw_tj
  /\ out_len' = out_len
TokTj ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ saw_tj' = TRUE
  /\ in_tj' = FALSE
  /\ out_len' = (out_len + 1)
  /\ saw_bt' = saw_bt
TokLine ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ in_tj' = FALSE
  /\ out_len' = (out_len + 1)
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
TokNumberInArray ==
  /\ ((i < 6) /\ in_tj)
  /\ i' = (i + 1)
  /\ out_len' = (out_len + 1)
  /\ in_tj' = in_tj
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
TokOther ==
  /\ (i < 6)
  /\ i' = (i + 1)
  /\ in_tj' = in_tj
  /\ saw_bt' = saw_bt
  /\ saw_tj' = saw_tj
  /\ out_len' = out_len
Next ==
  \/ TokLitOrHex
  \/ TokOpenArray
  \/ TokCloseArray
  \/ TokBT
  \/ TokTj
  \/ TokLine
  \/ TokNumberInArray
  \/ TokOther
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(TokLitOrHex)
  /\ WF_vars(TokTj)
  /\ WF_vars(TokLine)
Terminates == (i <= 6)
\* @always OutputBounded: (out_len <= 7)
\* @always NoBackwards: (before_i <= i)
\* @eventually ReachesEnd: (i = 6)
====
