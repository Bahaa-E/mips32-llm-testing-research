# =====================================================================
# probe -- reverse the order of all 32 bits of a 32-bit word
#
#   in :  $a0  = scalar argument (32-bit word)
#   out:  $v0  = low 32 result bits (bit-reversed $a0)
#
#   clobbers : $t0-$t3 only (caller-saved scratch)
#   preserves: $s0-$s7, $fp, $gp, $ra, and $sp (never touched, so the
#              8-byte-aligned caller stack frame is left intact)
#   control transfers: beq / j / jr, each followed by an explicit nop
# =====================================================================
probe:
        move    $t0, $a0             # $t0 = working copy of the input word
        li      $t1, 0               # $t1 = accumulator holding reversed bits
        li      $t2, 32              # $t2 = bit counter (32 passes)

p_probe_loop:
        beq     $t2, $zero, p_probe_done
        nop                          # delay slot of the exit branch

        sll     $t1, $t1, 1          # shift accumulator left, open low bit
        andi    $t3, $t0, 1          # $t3 = current lowest input bit
        or      $t1, $t1, $t3        # append that bit to the accumulator
        srl     $t0, $t0, 1          # logical right shift: next bit to test
        addi    $t2, $t2, -1         # one more bit consumed

        j       p_probe_loop
        nop                          # delay slot of the loop branch

p_probe_done:
        move    $v0, $t1             # $v0 = reversed word (low 32 bits)
        jr      $ra                  # return through the saved link
        nop                          # delay slot of the return jump