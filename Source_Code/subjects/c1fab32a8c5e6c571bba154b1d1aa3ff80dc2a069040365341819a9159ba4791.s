probe:
    addiu   $sp, $sp, -8            # allocate 8 bytes, keep 8-byte alignment
    sw      $ra, 4($sp)             # save return address
    sw      $s0, 0($sp)             # save $s0 (callee-saved)
    move    $s0, $a0                # $s0 = input word
    li      $v0, 0                  # result accumulator = 0
    li      $t0, 32                 # bit counter = 32
p_loop:
    sll     $v0, $v0, 1             # make room for next bit in result
    andi    $t1, $s0, 1             # isolate low bit of input
    or      $v0, $v0, $t1           # append bit to result
    srl     $s0, $s0, 1             # advance to next input bit
    addiu   $t0, $t0, -1            # decrement counter
    bne     $t0, $zero, p_loop      # repeat while counter != 0
    nop                             # delay slot
p_done:
    lw      $s0, 0($sp)             # restore $s0
    lw      $ra, 4($sp)             # restore return address
    addiu   $sp, $sp, 8             # restore stack pointer (8-byte aligned)
    jr      $ra                     # return to caller
    nop                             # delay slot