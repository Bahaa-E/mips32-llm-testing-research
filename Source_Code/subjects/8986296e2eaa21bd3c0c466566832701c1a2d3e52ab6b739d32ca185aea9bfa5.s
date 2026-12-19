# =================================================================
#  probe : unsigned 32-bit word comparison
#
#  Entry : $a0 = x   (32-bit unsigned word)
#          $a1 = y   (32-bit unsigned word)
#  Exit  : $v0 = -1  if x <u y
#                0  if x == y
#                1  if x >u y          (low 32 result bits)
#
#  Clobbers : $t0, $t1  (caller-saved scratch only)
#  Preserves: $s0-$s7, $fp, $gp, $ra, and $sp
#             (no frame is opened, so the 8-byte-aligned stack
#              pointer and the caller return path are untouched)
# =================================================================

probe:
        beq     $a0, $a1, p_probe_eq        # x == y ?
        nop                                 # explicit nop after control transfer

        sltu    $t0, $a0, $a1               # $t0 = 1 iff x <u y  (unsigned)
        bne     $t0, $zero, p_probe_less    # x <u y ?
        nop                                 # explicit nop after control transfer

        # ---- x >u y : result = 1 ----
        addiu   $v0, $zero, 1
        j       p_probe_ret
        nop                                 # explicit nop after control transfer

p_probe_less:
        # ---- x <u y : result = -1 (0xFFFFFFFF) ----
        addiu   $v0, $zero, -1
        j       p_probe_ret
        nop                                 # explicit nop after control transfer

p_probe_eq:
        # ---- x == y : result = 0 ----
        addiu   $v0, $zero, 0

p_probe_ret:
        jr      $ra                         # caller return path
        nop                                 # explicit nop after control transfer