probe:
        li      $v0, 0              # trailing-zero count accumulator
        li      $t1, 1              # single-bit mask, also shift amount 1
        li      $t2, 32             # guard: at most 32 bit tests
p_probe_scan:
        and     $t0, $a0, $t1       # isolate the candidate low bit
        bne     $t0, $zero, p_probe_exit
        nop                         # delay-slot nop
        addiu   $v0, $v0, 1         # bit was 0: extend the count
        srl     $a0, $a0, $t1       # shift the word right by one
        addiu   $t2, $t2, -1        # one fewer bit left to test
        bne     $t2, $zero, p_probe_scan
        nop                         # delay-slot nop
        li      $v0, 32             # no 1-bit found: all 32 bits were zero
p_probe_exit:
        jr      $ra                 # return to caller
        nop                         # delay-slot nop