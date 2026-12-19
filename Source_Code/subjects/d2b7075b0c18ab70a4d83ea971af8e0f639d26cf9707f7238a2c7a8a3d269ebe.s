# ---------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out
#
#   in :  $a0 = x   (32-bit unsigned word)
#         $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the unsigned sum, 0 or 1
#
#   clobbers: $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment kept)
# ---------------------------------------------------------------
probe:
    addu    $v0, $a0, $a1          # low 32 bits of x+y; addu never traps
    sltu    $v1, $v0, $a0          # wrap-around iff sum < x  => carry = 1
    jr      $ra                    # back to caller (no stack frame needed)
    nop                            # explicit delay-slot filler