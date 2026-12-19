probe:
# -------------------------------------------------------------------------
# probe(x, y) -> gcd(|x|, |y|)      unsigned result, low 32 bits in $v0
#   in :  $a0 = x (32-bit word), $a1 = y (32-bit word)
#   out:  $v0 = gcd(|x|,|y|)   (gcd(0,0) = 0)
#
#   Uses binary (Stein) GCD on the absolute values, so no div/mfhi/mflo.
#   abs(0x80000000) = 0x80000000 which is the correct unsigned magnitude.
#
#   Clobbers only caller-saved $t0-$t4 and $v0.
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte
#   aligned stack and the caller return path are left exactly as found.
# -------------------------------------------------------------------------

# ---------------- |x| ----------------
    move    $t0, $a0                 # $t0 = x
    bltz    $t0, p_abs_x             # x < 0 ?
    nop
p_abs_x_end:

# ---------------- |y| ----------------
    move    $t1, $a1                 # $t1 = y
    bltz    $t1, p_abs_y             # y < 0 ?
    nop
p_abs_y_end:

# ---------------- trivial cases ----------------
    beq     $t0, $zero, p_ret_b      # a == 0 -> result = b (also covers 0,0)
    nop
    beq     $t1, $zero, p_ret_a      # b == 0 -> result = a
    nop

    move    $t2, $zero               # $t2 = number of common factors of 2

# ---------------- strip common powers of two ----------------
p_common:
    andi    $t3, $t0, 1              # a odd ?
    bne     $t3, $zero, p_strip_a
    nop
    andi    $t3, $t1, 1              # b odd ?
    bne     $t3, $zero, p_strip_a
    nop
    srl     $t0, $t0, 1              # a /= 2
    srl     $t1, $t1, 1              # b /= 2
    addi    $t2, $t2, 1
    j       p_common
    nop

# ---------------- make a odd ----------------
p_strip_a:
    andi    $t3, $t0, 1
    beq     $t3, $zero, p_main
    nop
    srl     $t0, $t0, 1
    j       p_strip_a
    nop

# ---------------- main loop ----------------
p_main:
    andi    $t3, $t1, 1              # make b odd
    beq     $t3, $zero, p_bodd
    nop
    srl     $t1, $t1, 1
    j       p_bodd
    nop
p_bodd:
    beq     $t1, $zero, p_out        # b == 0 -> gcd = a << shift
    nop
    sltu    $t3, $t1, $t0            # a > b ?
    beq     $t3, $zero, p_sub
    nop
    move    $t4, $t0                 # swap so that a <= b
    move    $t0, $t1
    move    $t1, $t4
p_sub:
    subu    $t1, $t1, $t0            # b = b - a  (non-negative, hits 0)
    j       p_main
    nop

# ---------------- result = a << shift ----------------
p_out:
    move    $v0, $t0
    beq     $t2, $zero, p_done
    nop
p_shl:
    sll     $v0, $v0, 1
    addi    $t2, $t2, -1
    bne     $t2, $zero, p_shl
    nop
p_done:
    jr      $ra
    nop

# ---------------- out-of-line helpers ----------------
p_abs_x:
    neg     $t0, $t0                 # |x|  (0x80000000 stays 0x80000000)
    j       p_abs_x_end
    nop

p_abs_y:
    neg     $t1, $t1                 # |y|
    j       p_abs_y_end
    nop

p_ret_a:
    move    $v0, $t0
    jr      $ra
    nop

p_ret_b:
    move    $v0, $t1
    jr      $ra
    nop