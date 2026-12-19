# ------------------------------------------------------------------
# probe : trailing zero-bit count (ctz)
#   in  : $a0 = 32-bit word
#   out : $v0 = number of low-order zero bits (32 when $a0 == 0)
#   clobbers : $v0, $t0, $t1, $t2  (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp (stack untouched, so the
#               8-byte alignment the caller established is intact)
#   method : binary search over the bit positions 16, 8, 4, 2, 1
# ------------------------------------------------------------------
probe:
        li      $v0, 32                 # default result: no bits set
        beq     $a0, $zero, p_probe_ret # zero input -> 32
        nop

        li      $t0, 0                  # running trailing-zero count

        # ---- low 16 bits -----------------------------------------
        li      $t1, 0xFFFF
        and     $t2, $a0, $t1
        bne     $t2, $zero, p_probe_b8
        nop
        addiu   $t0, $t0, 16
        srl     $a0, $a0, 16

        # ---- low 8 bits ------------------------------------------
p_probe_b8:
        li      $t1, 0xFF
        and     $t2, $a0, $t1
        bne     $t2, $zero, p_probe_b4
        nop
        addiu   $t0, $t0, 8
        srl     $a0, $a0, 8

        # ---- low 4 bits ------------------------------------------
p_probe_b4:
        li      $t1, 0xF
        and     $t2, $a0, $t1
        bne     $t2, $zero, p_probe_b2
        nop
        addiu   $t0, $t0, 4
        srl     $a0, $a0, 4

        # ---- low 2 bits ------------------------------------------
p_probe_b2:
        andi    $t2, $a0, 3
        bne     $t2, $zero, p_probe_b1
        nop
        addiu   $t0, $t0, 2
        srl     $a0, $a0, 2

        # ---- low 1 bit -------------------------------------------
p_probe_b1:
        andi    $t2, $a0, 1
        bne     $t2, $zero, p_probe_done
        nop
        addiu   $t0, $t0, 1

p_probe_done:
        move    $v0, $t0                # exact count in the return reg

p_probe_ret:
        jr      $ra                     # caller return path unchanged
        nop