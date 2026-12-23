---- MODULE BpdfBitReader ----
EXTENDS Integers, Sequences, FiniteSets, TLC
VARIABLES pos, bitcnt, out_len, guard, done
vars == <<pos, bitcnt, out_len, guard, done>>
Init ==
  /\ pos = 0
  /\ bitcnt = 0
  /\ out_len = 0
  /\ guard = 0
  /\ done = FALSE
Fill ==
  /\ (((~ done) /\ (bitcnt < 16)) /\ (pos < 4))
  /\ pos' = (pos + 1)
  /\ bitcnt' = (bitcnt + 8)
  /\ out_len' = out_len
  /\ guard' = guard
  /\ done' = done
GetBits ==
  /\ (((~ done) /\ (bitcnt >= 1)) /\ (bitcnt < 16))
  /\ bitcnt' = (bitcnt - 1)
  /\ pos' = pos
  /\ out_len' = out_len
  /\ guard' = guard
  /\ done' = done
GetBitsExtraAtEOF ==
  /\ ((((~ done) /\ (bitcnt >= 5)) /\ (bitcnt < 16)) /\ (pos = 4))
  /\ bitcnt' = (bitcnt - 5)
  /\ pos' = pos
  /\ out_len' = out_len
  /\ guard' = guard
  /\ done' = done
EmitLiteral ==
  /\ ((((~ done) /\ (bitcnt >= 8)) /\ (out_len < 4)) /\ (guard < 6))
  /\ bitcnt' = (bitcnt - 8)
  /\ out_len' = (out_len + 1)
  /\ guard' = (guard + 1)
  /\ pos' = pos
  /\ done' = done
EndBlock ==
  /\ ((~ done) /\ (bitcnt >= 8))
  /\ bitcnt' = (bitcnt - 8)
  /\ done' = TRUE
  /\ pos' = pos
  /\ out_len' = out_len
  /\ guard' = guard
CopyMatch ==
  /\ (((((~ done) /\ (bitcnt >= 8)) /\ (out_len > 0)) /\ (out_len < 4)) /\ (guard < 6))
  /\ bitcnt' = (bitcnt - 8)
  /\ out_len' = (out_len + 1)
  /\ guard' = (guard + 1)
  /\ pos' = pos
  /\ done' = done
AlignByte ==
  /\ (~ done)
  /\ bitcnt' = (bitcnt - (bitcnt % 8))
  /\ pos' = pos
  /\ out_len' = out_len
  /\ guard' = guard
  /\ done' = done
Next ==
  \/ Fill
  \/ GetBits
  \/ GetBitsExtraAtEOF
  \/ EmitLiteral
  \/ EndBlock
  \/ CopyMatch
  \/ AlignByte
Spec ==
  /\ Init
  /\ [][Next]_vars
  /\ WF_vars(Fill)
  /\ WF_vars(EndBlock)
  /\ WF_vars(EmitLiteral)
  /\ WF_vars(CopyMatch)
BitCountValid == ((bitcnt >= 0) /\ (bitcnt <= 23))
OutputBounded == (out_len <= 4)
\* @always NoBitUnderflow: (before_bitcnt >= 0)
\* @eventually Halts: ((done \/ (guard = 6)) \/ ((pos = 4) /\ (bitcnt < 8)))
====
