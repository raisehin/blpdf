---- MODULE BpdfParseLit ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLES i, depth, out_len
vars == <<i, depth, out_len>>
Init ==
  /\ i = 0
  /\ depth = 1
  /\ out_len = 0
PlainChar ==
  /\ ((i < 6) /\ (depth > 0))
  /\ i' = (i + 1)
  /\ out_len' = (out_len + 1)
  /\ depth' = depth
OpenParen ==
  /\ (((i < 6) /\ (depth > 0)) /\ (depth < 3))
  /\ i' = (i + 1)
  /\ depth' = (depth + 1)
  /\ out_len' = (out_len + 1)
CloseParen ==
  /\ ((i < 6) /\ (depth > 0))
  /\ i' = (i + 1)
  /\ depth' = (depth - 1)
  /\ out_len' = (out_len + (IF (depth > 1) THEN 1 ELSE 0))
SimpleEscape ==
  /\ ((i < 5) /\ (depth > 0))
  /\ i' = (i + 2)
  /\ out_len' = (out_len + 1)
  /\ depth' = depth
OctalEscape ==
  /\ ((i < 3) /\ (depth > 0))
  /\ i' = (i + 4)
  /\ out_len' = (out_len + 1)
  /\ depth' = depth
LineContinuation ==
  /\ ((i < 4) /\ (depth > 0))
  /\ i' = (i + 3)
  /\ depth' = depth
  /\ out_len' = out_len
BackslashAtEOF ==
  /\ ((i = 5) /\ (depth > 0))
  /\ i' = 6
  /\ depth' = depth
  /\ out_len' = out_len
Next ==
  \/ PlainChar
  \/ OpenParen
  \/ CloseParen
  \/ SimpleEscape
  \/ OctalEscape
  \/ LineContinuation
  \/ BackslashAtEOF
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(PlainChar)
  /\ WF_vars(CloseParen)
  /\ WF_vars(BackslashAtEOF)
DepthNonNegative == (depth >= 0)
\* @always MonotonePos: (before_i <= i)
\* @eventually Finishes: ((depth = 0) \/ (i = 6))
====
