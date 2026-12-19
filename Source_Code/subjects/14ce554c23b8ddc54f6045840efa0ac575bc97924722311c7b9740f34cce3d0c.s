probe:
# ---------------------------------------------------------------------------
# probe -- sum of a read-only word array, modulo 2^32
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum (wrap-around addition == mod 2^32)
#   ABI:  $s0-$s7, $fp, $gp are preserved; $sp is left 8-byte aligned and
#         unchanged; control returns through the saved $ra.
#   Only caller-saved $t0-$t3 are used as scratch, so no $s register needs
#   saving; a small 8-byte frame keeps $sp doubleword aligned and stores the
#   caller return path plus $fp for symmetry with helper-calling variants.
# ---------------------------------------------------------------------------

        subu    $sp, $sp, 8             # 8-byte frame: $sp stays 8-byte aligned
        sw      $ra, 0($sp)             # save caller return path
        sw      $fp, 4($sp)             # save frame pointer

        li      $v0, 0                  # accumulator, starts at 0
        move    $t0, $a0                # $t0 = current word pointer
        move    $t1, $a1                # $t1 = element count
        sll     $t1, $t1, 2             # byte size = 4 * count
        addu    $t1, $a0, $t1           # $t1 = end pointer (one past last word)
        beq     $t0, $t1, p_probe_done  # count == 0 -> nothing to accumulate
        nop                             # explicit nop after control transfer

p_probe_loop:
        lw      $t2, 0($t0)             # load element (bit pattern is what matters)
        addu    $v0, $v0, $t2           # unsigned add = sum modulo 2^32
        addiu   $t0, $t0, 4             # advance to next word
        bne     $t0, $t1, p_probe_loop  # more words remaining?
        nop                             # explicit nop after control transfer

p_probe_done:
        lw      $fp, 4($sp)             # restore $fp
        lw      $ra, 0($sp)             # restore caller return address
        addiu   $sp, $sp, 8             # pop frame, $sp 8-byte aligned again
        jr      $ra                     # return to caller
        nop                             # explicit nop after control transfer