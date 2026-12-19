probe:
# ------------------------------------------------------------------
# probe : reverse the order of all 32 bits of the argument word.
#
#   in  : $a0 = 32-bit argument word
#   out : $v0 = low 32 bits of the bit-reversed word
#
#   clobbers : $t0, $t1, $t2  (caller-saved temporaries only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp
#
#   The stack pointer is never modified, so the 8-byte-aligned
#   frame of the caller is left exactly as it was found, and the
#   return path is restored by a plain jr $ra.
#
#   Algorithm: consume the source word from its least significant
#   bit upward, shifting each consumed bit into the accumulator
#   from the top, so the bit order comes out reversed.
# ------------------------------------------------------------------

        li      $v0, 0              # accumulator = 0
        li      $t0, 32             # 32 bits to consume
        move    $t1, $a0            # private working copy of the source

p_probe_loop:
        sll     $v0, $v0, 1         # shift accumulator left, open low slot
        andi    $t2, $t1, 1         # isolate lowest remaining source bit
        or      $v0, $v0, $t2       # append that bit to the accumulator
        srl     $t1, $t1, 1         # advance to the next source bit
        addi    $t0, $t0, -1        # one more bit processed
        bne     $t0, $zero, p_probe_loop
        nop                         # branch delay slot

        jr      $ra                 # hand control back to the caller
        nop                         # branch delay slot