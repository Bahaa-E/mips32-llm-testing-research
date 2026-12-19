# ---------------------------------------------------------------
# probe - signed median of three 32-bit words
#   in :  $a0, $a1, $a2
#   out:  $v0  (low 32 result bits)
#   leaf routine: no stack traffic, no callee-saved register used,
#   so $sp stays 8-byte aligned and $s0-$s7, $fp, $gp are untouched.
# ---------------------------------------------------------------
probe:
    move    $t0, $a0             # t0 = x
    move    $t1, $a1             # t1 = y
    move    $t2, $a2             # t2 = z

    # ---- step 1: make sure t0 <= t1 -------------------------
    slt     $t3, $t1, $t0        # t3 = (y < x) signed
    beq     $t3, $zero, p_swap1_done
     nop                         # explicit delay-slot nop
    move    $t4, $t0             # swap t0 <-> t1
    move    $t0, $t1
    move    $t1, $t4
p_swap1_done:

    # ---- step 2: make sure t0 <= t2  (t0 is now the minimum) -
    slt     $t3, $t2, $t0        # t3 = (z < x) signed
    beq     $t3, $zero, p_swap2_done
     nop                         # explicit delay-slot nop
    move    $t4, $t0             # swap t0 <-> t2
    move    $t0, $t2
    move    $t2, $t4
p_swap2_done:

    # ---- step 3: order t1 and t2 (t1 is now the median) ------
    slt     $t3, $t2, $t1        # t3 = (z < y) signed
    beq     $t3, $zero, p_ret
     nop                         # explicit delay-slot nop
    move    $t4, $t1             # swap t1 <-> t2
    move    $t1, $t2
    move    $t2, $t4
p_ret:
    move    $v0, $t1             # return median in low 32 bits
    jr      $ra                  # caller return path
     nop                         # explicit delay-slot nop