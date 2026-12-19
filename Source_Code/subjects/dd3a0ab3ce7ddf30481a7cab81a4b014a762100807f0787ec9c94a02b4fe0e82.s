probe:
# Signed median of three 32-bit words.
#   in : $a0, $a1, $a2      out : $v0
# Leaf routine: no calls, no stack traffic, no saved-register traffic.
# Only caller-saved temporaries ($t0-$t4) are used, so $s0-$s7, $fp, $gp
# and the 8-byte-aligned $sp are left exactly as received, and $ra is
# returned untouched through the normal jr path.

    move    $t0, $a0              # t0 = x
    move    $t1, $a1              # t1 = y
    move    $t2, $a2              # t2 = z

# --- pass 1: make sure t0 <= t1 ------------------------------------------
    slt     $t3, $t1, $t0         # t3 = (t1 < t0) ? 1 : 0   (signed)
    beq     $t3, $zero, p_first_ok
    nop
    move    $t4, $t0
    move    $t0, $t1
    move    $t1, $t4
p_first_ok:

# --- pass 2: make sure t1 <= t2 ------------------------------------------
    slt     $t3, $t2, $t1         # t3 = (t2 < t1) ? 1 : 0   (signed)
    beq     $t3, $zero, p_second_ok
    nop
    move    $t4, $t1
    move    $t1, $t2
    move    $t2, $t4
p_second_ok:

# --- pass 3: re-fix t0 <= t1 (a swap in pass 2 can break it) -------------
    slt     $t3, $t1, $t0         # t3 = (t1 < t0) ? 1 : 0   (signed)
    beq     $t3, $zero, p_third_ok
    nop
    move    $t4, $t0
    move    $t0, $t1
    move    $t1, $t4
p_third_ok:

# t0 <= t1 <= t2, so the middle element is the median.
    move    $v0, $t1              # low 32 result bits
    jr      $ra
    nop