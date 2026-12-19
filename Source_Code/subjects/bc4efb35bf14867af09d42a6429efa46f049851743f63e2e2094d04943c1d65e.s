probe:
# ------------------------------------------------------------------
# probe(x, y)
#   in :  $a0 = x  (unsigned 32-bit word)
#         $a1 = y  (unsigned 32-bit word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of that unsigned addition, as 0 or 1
#   keeps: $s0-$s7, $fp, $gp, $sp (frame is 8-byte aligned),
#          caller return path via $ra
#   clobbers: caller-saved only ($a0-$a3, $t0-$t9, $v0-$v1)
# ------------------------------------------------------------------

    # ---------------- prologue ----------------
    addiu   $sp, $sp, -8          # allocate 8 bytes: $sp stays doubleword aligned
    sw      $ra, 4($sp)           # save caller return address
    sw      $fp, 0($sp)           # save caller frame pointer
    move    $fp, $sp              # establish this frame's base

    # ---------------- body -------------------
    addu    $v0, $a0, $a1         # low 32 result bits (addu: no overflow trap)
    sltu    $v1, $v0, $a0         # carry out is 1 exactly when the sum wrapped,
                                  # i.e. when (x+y) mod 2^32 < x  (unsigned)

    # ---------------- epilogue ----------------
    move    $sp, $fp              # no locals to release, frame pointer is the base
    lw      $fp, 0($sp)           # restore caller frame pointer
    lw      $ra, 4($sp)           # restore caller return address
    addiu   $sp, $sp, 8           # pop frame: alignment preserved
    jr      $ra                   # hand control back to the caller
    nop                           # explicit delay-slot filler