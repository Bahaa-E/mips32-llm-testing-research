probe:
    addiu $sp, $sp, -8          # allocate 8-byte frame (keeps stack 8-byte aligned)
    sw    $ra, 4($sp)           # save caller return path
    move  $v0, $zero            # result accumulator = 0
    move  $t0, $a0              # source word
    li    $t1, 32               # bit counter
p_loop:
    andi  $t2, $t0, 1           # extract LSB of source
    srli  $t0, $t0, 1           # shift source right
    sll   $v0, $v0, 1           # make room in result
    or    $v0, $v0, $t2         # append extracted bit
    addiu $t1, $t1, -1          # decrement counter
    bne   $t1, $zero, p_loop
    nop                         # delay-slot nop after branch
    lw    $ra, 4($sp)           # restore caller return path
    addiu $sp, $sp, 8           # restore 8-byte-aligned stack
    jr    $ra
    nop                         # delay-slot nop after jump