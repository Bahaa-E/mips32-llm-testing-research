# ------------------------------------------------------------------
# probe:  $v0 = gcd(abs($a0), abs($a1))   (unsigned, low 32 bits)
#         gcd(0,0) = 0
# Uses only caller-saved temporaries; $s0-$s7, $fp, $gp untouched.
# Stack frame is 8 bytes (keeps $sp 8-byte aligned) and is restored.
# Algorithm: binary GCD (Stein) - no division, no coprocessor, no I/O.
# ------------------------------------------------------------------
probe:
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)

    # ---------- a = abs(x) ----------
    bltz    $a0, p_neg_x
    nop
p_x_abs:
    # ---------- b = abs(y) ----------
    bltz    $a1, p_neg_y
    nop
p_y_abs:
    move    $t0, $a0
    move    $t1, $a1
    li      $t2, 0

    beq     $t0, $zero, p_ret_b          # gcd(0,b) = b  (also gcd(0,0)=0)
    nop
    beq     $t1, $zero, p_ret_a          # gcd(a,0) = a
    nop

    # ---------- strip common factors of two ----------
p_cnt:
    or      $t3, $t0, $t1
    andi    $t3, $t3, 1
    bne     $t3, $zero, p_astrip
    nop
    srli    $t0, $t0, 1
    srli    $t1, $t1, 1
    addiu   $t2, $t2, 1
    j       p_cnt
    nop

p_astrip:
    andi    $t3, $t0, 1
    bne     $t3, $zero, p_bstrip
    nop
    srli    $t0, $t0, 1
    j       p_astrip
    nop

p_bstrip:
    andi    $t3, $t1, 1
    bne     $t3, $zero, p_cmp
    nop
    srli    $t1, $t1, 1
    j       p_bstrip
    nop

    # ---------- main reduction loop ----------
p_cmp:
    sltu    $t3, $t1, $t0                # $t3 = (b < a) i.e. a > b
    beq     $t3, $zero, p_sub            # keep a <= b
    nop
    move    $t4, $t0
    move    $t0, $t1
    move    $t1, $t4

p_sub:
    subu    $t1, $t1, $t0                # b = b - a  (non-negative)
    bne     $t1, $zero, p_restrip
    nop
    move    $v0, $t0                     # b == 0 -> gcd is a
    j       p_scale
    nop

p_restrip:
    andi    $t3, $t1, 1
    bne     $t3, $zero, p_cmp
    nop
    srli    $t1, $t1, 1
    j       p_restrip
    nop

    # ---------- early exits ----------
p_ret_a:
    move    $v0, $t0
    j       p_scale
    nop

p_ret_b:
    move    $v0, $t1

    # ---------- undo the common shift ----------
p_scale:
    beq     $t2, $zero, p_epilogue
    nop
    sllv    $v0, $v0, $t2

p_epilogue:
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop

    # ---------- absolute value helpers ----------
p_neg_x:
    neg     $a0, $a0
    j       p_x_abs
    nop

p_neg_y:
    neg     $a1, $a1
    j       p_y_abs
    nop