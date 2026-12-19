# =================================================================
#  probe  --  signed inclusive clamp of a 32-bit word
#
#  Prototype :  $v0 = probe( $a0 = x, $a1 = lo, $a2 = hi )
#               result = ( x < lo ) ? lo : ( ( x > hi ) ? hi : x )
#
#  Pre-condition : lo <= hi in signed order (guaranteed by caller)
#  Post-condition: low 32 bits of the clamped value in $v0
#
#  Clobbers : $t0 only (caller-saved / scratch)
#  Preserves: $s0-$s7, $fp, $gp, $ra, and $sp (never modified, so the
#             8-byte stack alignment established by the caller is
#             restored exactly as found; no frame is required because
#             no callee-saved register is used and no helper is called)
#
#  Every control transfer is followed by an explicit nop delay slot.
# =================================================================

probe:
        move    $v0, $a0             # default answer: x already in range
        slt     $t0, $a0, $a1        # $t0 = 1  <=>  x < lo   (signed)
        beq     $t0, $zero, p_above  # x >= lo  -> test the upper bound
        nop                          #   delay-slot nop

        # ---- lower clamp: x < lo ---------------------------------
        move    $v0, $a1             # result = lo
        j       p_ret                # finished
        nop                          #   delay-slot nop

        # ---- upper bound test ------------------------------------
p_above:
        slt     $t0, $a2, $a0        # $t0 = 1  <=>  hi < x   (signed)
        beq     $t0, $zero, p_ret    # lo <= x <= hi -> keep x in $v0
        nop                          #   delay-slot nop

        # ---- upper clamp: x > hi ---------------------------------
        move    $v0, $a2             # result = hi

        # ---- common exit -----------------------------------------
p_ret:
        jr      $ra                  # return through the saved link
        nop                          #   delay-slot nop