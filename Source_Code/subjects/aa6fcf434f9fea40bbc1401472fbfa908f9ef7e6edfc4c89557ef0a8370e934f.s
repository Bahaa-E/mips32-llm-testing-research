# -----------------------------------------------------------------------------
# probe - signed median of three 32-bit words
#
#   in :  $a0 = x , $a1 = y , $a2 = z      (32-bit words, signed compare)
#   out:  $v0 = median(x, y, z)            (low 32 result bits)
#
#   Clobbers only caller-saved temporaries ($t0-$t3); $a0-$a3, $v0-$v1,
#   $t0-$t9 are fair game for helpers.
#   $s0-$s7, $fp, $gp are never written, $sp is never modified (so the
#   8-byte-aligned stack is left exactly as found), and control is handed
#   back through $ra with a filled delay slot.
#
#   Every branch / jump is followed by an explicit nop so the code behaves
#   identically with or without the assembler's delay-slot filling.
# -----------------------------------------------------------------------------
probe:
        move    $t0, $a0                 # t0 = x
        move    $t1, $a1                 # t1 = y
        move    $t2, $a2                 # t2 = z

        slt     $t3, $t0, $t1            # t3 = (x < y) ? 1 : 0   (signed)
        beq     $t3, $zero, p_else       # x >= y  ->  right subtree
         nop

# ---- case A : x < y ---------------------------------------------------------
        slt     $t3, $t1, $t2            # t3 = (y < z) ? 1 : 0
        beq     $t3, $zero, p_a_ge_z     # y >= z  ->  x < y, y >= z
         nop
        # x < y < z  ->  median = y
        move    $v0, $t1
        j       p_ret
         nop

p_a_ge_z:
        # x < y and y >= z : median = (x < z) ? z : x
        slt     $t3, $t0, $t2
        beq     $t3, $zero, p_a_x        # x >= z  ->  z <= x < y, median = x
         nop
        move    $v0, $t2                 # x < z <= y, median = z
        j       p_ret
         nop

p_a_x:
        move    $v0, $t0                 # median = x
        j       p_ret
         nop

# ---- case B : x >= y --------------------------------------------------------
p_else:
        slt     $t3, $t0, $t2            # t3 = (x < z) ? 1 : 0
        beq     $t3, $zero, p_b_ge_z     # x >= z  ->  y <= x, x >= z
         nop
        # y <= x < z  ->  median = x
        move    $v0, $t0
        j       p_ret
         nop

p_b_ge_z:
        # x >= y and x >= z : x is the maximum, median = middle(y, z)
        slt     $t3, $t1, $t2
        beq     $t3, $zero, p_b_y        # y >= z  ->  z <= y <= x, median = y
         nop
        move    $v0, $t2                 # z <= y? no: y < z, median = z
        j       p_ret
         nop

p_b_y:
        move    $v0, $t1                 # median = y
        # fall through to the common exit

# ---- common exit ------------------------------------------------------------
p_ret:
        jr      $ra                      # return to caller (stack untouched)
         nop                             # delay-slot nop