probe:
# probe: $v0 = gcd(abs($a0), abs($a1)), unsigned, low 32 bits.
# Uses only caller-saved registers ($a0, $a1, $t0); no stack frame,
# so the 8-byte-aligned stack and $s0-$s7, $fp, $gp, $ra are untouched.

    # --- abs(x): negate if negative (INT_MIN maps to 0x80000000,
    #     which is the correct unsigned magnitude) ---
    bge   $a0, $zero, p_abs_y
    nop
    subu  $a0, $zero, $a0
    b     p_abs_y
    nop

p_abs_y:
    # --- abs(y) ---
    bge   $a1, $zero, p_gcd_loop
    nop
    subu  $a1, $zero, $a1

p_gcd_loop:
    # Euclidean algorithm on unsigned values:
    # while (y != 0) { r = x % y; x = y; y = r; }
    beq   $a1, $zero, p_done
    nop
    divu  $a0, $a1
    mfhi  $t0              # t0 = x mod y
    move  $a0, $a1         # x = y
    move  $a1, $t0         # y = r
    b     p_gcd_loop
    nop

p_done:
    move  $v0, $a0         # gcd (0 when both inputs were 0)
    jr    $ra
    nop