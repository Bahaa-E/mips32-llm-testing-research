probe:
        addiu   $sp, $sp, -8              # allocate 8-byte frame (keeps $sp 8-byte aligned)
        sw      $ra, 4($sp)               # save caller return path
        move    $t0, $a1                  # $t0 = element counter (0..16)
        move    $v0, $zero                # $v0 = accumulator, starts at 0
        beq     $t0, $zero, p_ret         # length 0 -> result is 0
        nop                               # delay-slot nop
p_loop:
        lw      $t1, 0($a0)               # fetch signed element (read-only array)
        addu    $v0, $v0, $t1             # accumulate; unsigned add wraps mod 2^32
        addiu   $a0, $a0, 4               # advance to next word
        addiu   $t0, $t0, -1              # one fewer element
        bne     $t0, $zero, p_loop        # loop while counter != 0
        nop                               # delay-slot nop
p_ret:
        lw      $ra, 4($sp)               # restore caller return address
        addiu   $sp, $sp, 8               # restore original 8-byte-aligned stack
        jr      $ra                       # return to caller
        nop                               # delay-slot nop