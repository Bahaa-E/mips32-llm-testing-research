probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $s0, 0($sp)

    # Edge case: length 0
    beq     $a1, $zero, p_.ret_zero
    nop

    # Edge case: length 1 -> run of 1
    li      $t0, 1
    beq     $a1, $t0, p_.ret_v0

    # Initialize
    li      $s0, 1           # current run length
    li      $s1, 1           # best run length
    move    $t1, $a0         # pointer to current element
    addi    $t2, $t1, 4      # pointer to next element

p_.loop:
    # Compare *$t1 with *$t2
    lw      $t3, 0($t1)
    lw      $t4, 0($t2)
    bne     $t3, $t4, p_.mismatch
    nop

    # Match: extend current run
    addi    $s0, $s0, 1
    move    $t1, $t2
    addi    $t2, $t2, 4
    bne     $t2, $a0, p_.loop_cond
    nop
    j       p_.update_best
    nop

p_.loop_cond:
    blt     $t2, $a0, p_.loop
    nop

p_.update_best:
    # Update best if current run is longer
    ble     $s0, $s1, p_.advance
    nop
    move    $s1, $s0

p_.advance:
    # Reset current run, advance start pointer
    li      $s0, 1
    addi    $t1, $t1, 4
    add     $t2, $t1, 4

    # Check if we still have at least 2 elements left
    blt     $t2, $a0, p_.loop_cond
    nop
    j       p_.loop
    nop

p_.mismatch:
    # Mismatch: update best, reset, advance start by 1
    ble     $s0, $s1, p_.adv_mis
    nop
    move    $s1, $s0

p_.adv_mis:
    li      $s0, 1
    addi    $t1, $t1, 4
    add     $t2, $t1, 4
    blt     $t2, $a0, p_.loop_cond
    nop
    j       p_.loop
    nop

p_.ret_zero:
    li      $v0, 0
    j       p_.ret
    nop

p_.ret_v0:
    li      $v0, 1

p_.ret:
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop