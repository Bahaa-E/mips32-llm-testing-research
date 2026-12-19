# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (32-bit word)
#          $a1 = y   (32-bit word)
#   out:  $v0 = low 32 bits of (x + y)
#          $v1 = carry out of bit 31, as 0 or 1
#
#   clobbers only caller-saved $v0, $v1 (and reads $a0, $a1)
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
#   8-byte-aligned stack and the caller return path are intact.
# ---------------------------------------------------------------
probe:
    addu    $v0, $a0, $a1       # $v0 = (x + y) mod 2^32, overflow trap disabled
    sltu    $v1, $v0, $a0       # carry out: sum wrapped below $a0 exactly when it overflowed
    # $v1 is now 1 if the unsigned sum exceeded 32 bits, else 0
    jr      $ra                 # hand control back to the caller
    nop                         # explicit filler in the branch delay slot