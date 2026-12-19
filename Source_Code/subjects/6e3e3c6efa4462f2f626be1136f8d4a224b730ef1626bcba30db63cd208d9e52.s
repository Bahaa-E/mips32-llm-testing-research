probe:
    subu    $sp, $sp, 4
    sw      $ra, 0($sp)
    move    $t0, $a0
    sra     $t1, $a0, 31
    xor     $t0, $t0, $t1
    subu    $t0, $t0, $t1          # $t0 = |x|
    li      $t2, 0                 # running sum
    li      $t3, 1                 # sign: +1
    li      $t4, 0                 # digit count
p_loop:
    beq     $t4, 10, p_done
    nop
    li      $t5, 10
    divu    $t0, $t5
    mflo    $t0                    # $t0 = x / 10
    mfhi    $t6                    # $t6 = x % 10 (digit)
    mul     $t7, $t6, $t3
    addu    $t2, $t2, $t7
    subu    $t3, $t3, 1
    subu    $t3, $t3, 1            # $t3 = -sign (toggle)
    addi    $t4, $t4, 1
    j       p_loop
    nop
p_done:
    move    $v0, $t2
    lw      $ra, 0($sp)
    addiu   $sp, $sp, 4
    jr      $ra
    nop