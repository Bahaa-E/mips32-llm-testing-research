probe:
    subu    $sp, $sp, 20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    li      $s0, 0          # i = 0
    li      $s1, 0          # accumulator = 0
    li      $s2, 0          # element address
    beq     $a1, $zero, p_done
    nop
p_loop:
    lw      $a0, $s2        # load a[i]
    addi    $a1, $s0, 1     # one-based index
    jal     lowmul
    nop
    addu    $s1, $s1, $v0   # accumulate product
    addiu   $s0, $s0, 1     # i++
    addiu   $s2, $s2, 4     # advance pointer
    bne     $s0, $a1, p_loop
    nop
p_done:
    move    $v0, $s1
    lw      $ra, 16($sp)
    lw      $s0, 12($sp)
    lw      $s1, 8($sp)
    lw      $s2, 4($sp)
    addiu   $sp, $sp, 20
    jr      $ra
    nop