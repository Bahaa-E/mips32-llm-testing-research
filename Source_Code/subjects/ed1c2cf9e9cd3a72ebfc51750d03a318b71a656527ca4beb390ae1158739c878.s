probe:
# ------------------------------------------------------------------
# probe : sum of a read-only word array, modulo 2^32
#   in : $a0 = base address of the word array (read-only)
#        $a1 = element count, 0 .. 16
#   out: $v0 = low 32 bits of the sum
#   clobbers: $t0, $t1, $t2  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp
#   no stack frame is created, so the 8-byte-aligned caller stack
#   and the return path are left exactly as they were found.
# ------------------------------------------------------------------
        move    $t0, $a0        # $t0 = p_ptr : address of current element
        move    $t1, $a1        # $t1 = p_cnt : elements still to process
        move    $v0, $zero      # $v0 = p_sum : running total (mod 2^32)
        beq     $t1, $zero, p_probe_done      # length 0 -> result is 0
        nop                                    # explicit delay-slot filler

p_probe_loop:
        lw      $t2, 0($t0)     # load element (bit pattern is all that matters)
        addu    $v0, $v0, $t2   # unsigned add == low 32 bits of the sum
        addiu   $t0, $t0, 4     # advance to the next word
        addiu   $t1, $t1, -1    # one element consumed
        bne     $t1, $zero, p_probe_loop      # continue while count != 0
        nop                                    # explicit delay-slot filler

p_probe_done:
        jr      $ra             # return to caller
        nop                                    # explicit delay-slot filler