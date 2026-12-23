---- MODULE BpdfParseHex ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLES i, hi, out_len, ended
vars == <<i, hi, out_len, ended>>
Init ==
  /\ i = 0
  /\ hi = (- 1)
  /\ out_len = 0
  /\ ended = FALSE
HexDigit ==
  /\ ((i < 6) /\ (~ ended))
  /\ i' = (i + 1)
  /\ hi' = (IF (hi < 0) THEN 7 ELSE (- 1))
  /\ out_len' = (out_len + (IF (hi < 0) THEN 0 ELSE 1))
  /\ ended' = ended
IgnoredChar ==
  /\ ((i < 6) /\ (~ ended))
  /\ i' = (i + 1)
  /\ hi' = hi
  /\ out_len' = out_len
  /\ ended' = ended
EndBracket ==
  /\ ((i < 6) /\ (~ ended))
  /\ i' = (i + 1)
  /\ ended' = TRUE
  /\ hi' = hi
  /\ out_len' = out_len
Next ==
  \/ HexDigit
  \/ IgnoredChar
  \/ EndBracket
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(HexDigit)
  /\ WF_vars(IgnoredChar)
  /\ WF_vars(EndBracket)
OutputBounded == (out_len <= 6)
\* @always MonotonePos: (before_i <= i)
\* @always HiNibble: ((hi >= (- 1)) /\ (hi <= 15))
\* @eventually Finishes: (ended \/ (i = 6))
====
