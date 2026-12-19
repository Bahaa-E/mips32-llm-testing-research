# ---------------------------------------------------------------------------
# probe: unsigned 32-bit word comparison
#   in : $a0 = x , $a1 = y
#   out: $v0 = -1  if x <  y   (unsigned)
#          $v0 =  0  if x == y
#          $v0 =  1  if x >  y   (unsigned)
#
# Register discipline:
#   Only caller-saved temporaries ($t0) are touched, so $ra, $sp,
#   $s0-$s7, $fp and $gp are never modified.  No stack frame is created,
#   therefore the 8-byte-aligned stack pointer and the caller return path
#   are preserved automatically.
# ---------------------------------------------------------------------------
probe:
        beq     $a0, $a1, p_same          # x == y ?
        nop                               # branch delay slot

        sltu    $t0, $a0, $a1             # unsigned: $t0 = 1 iff x < y
        beq     $t0, $zero, p_greater     # not (x < y)  =>  x > y
        nop                               # branch delay slot

p_less:
        li      $v0, -1                   # x < y  ->  -1
        j       p_done
        nop                               # jump delay slot

p_greater:
        li      $v0, 1                    # x > y  ->   1
        j       p_done
        nop                               # jump delay slot

p_same:
        move    $v0, $zero                # x == y ->   0

p_done:
        jr      $ra                       # return to caller
        nop                               # branch delay slot