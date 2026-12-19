# ---------------------------------------------------------------------------
# probe:  $v0 = gcd( abs($a0), abs($a1) )   (unsigned, low 32 bits)
#         gcd(0,0) = 0
# Uses only caller-saved temporaries ($t0-$t4, $v0); $s0-$s7, $fp, $gp,
# $ra and the 8-byte-aligned $sp are preserved.  Binary (Stein) GCD.
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16              # frame, keeps $sp 8-byte aligned
        sw      $ra, 12($sp)
        sw      $fp, 8($sp)

# ---- $t0 = |x| -------------------------------------------------------------
        bltz    $a0, p_neg_x
        nop
        move    $t0, $a0
        j       p_u_ready
        nop
p_neg_x:
        subu    $t0, $zero, $a0            # -x ; 0x80000000 maps to itself
p_u_ready:

# ---- $t1 = |y| -------------------------------------------------------------
        bltz    $a1, p_neg_y
        nop
        move    $t1, $a1
        j       p_v_ready
        nop
p_neg_y:
        subu    $t1, $zero, $a1
p_v_ready:

# ---- zero cases: gcd(0,0)=0, gcd(0,v)=v, gcd(u,0)=u ------------------------
        beq     $t0, $zero, p_ret_v
        nop
        beq     $t1, $zero, p_ret_u
        nop

# ---- pull out the common power of two, count = $t2 -------------------------
        move    $t2, $zero
p_pair_shift:
        andi    $t3, $t0, 1
        bne     $t3, $zero, p_reduce
        nop
        andi    $t3, $t1, 1
        bne     $t3, $zero, p_reduce
        nop
        srli    $t0, $t0, 1
        srli    $t1, $t1, 1
        addiu   $t2, $t2, 1
        j       p_pair_shift
        nop

# ---- Stein reduction: both operands odd, both nonzero ----------------------
p_reduce:
        beq     $t0, $t1, p_final
        nop
        sltu    $t3, $t0, $t1
        beq     $t3, $zero, p_sub
        nop
        move    $t4, $t0                   # keep the larger in $t0
        move    $t0, $t1
        move    $t1, $t4
p_sub:
        subu    $t0, $t0, $t1              # nonzero even difference
p_strip:
        andi    $t3, $t0, 1
        bne     $t3, $zero, p_reduce
        nop
        srli    $t0, $t0, 1
        j       p_strip
        nop

# ---- result = odd core << common shift -------------------------------------
p_final:
        sllv    $v0, $t0, $t2
        j       p_out
        nop
p_ret_v:
        move    $v0, $t1
        j       p_out
        nop
p_ret_u:
        move    $v0, $t0
        j       p_out
        nop

# ---- epilogue --------------------------------------------------------------
p_out:
        lw      $ra, 12($sp)
        lw      $fp, 8($sp)
        addiu   $sp, $sp, 16
        jr      $ra
        nop