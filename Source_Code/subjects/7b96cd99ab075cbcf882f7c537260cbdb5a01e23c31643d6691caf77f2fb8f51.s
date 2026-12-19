probe:
    subu    $sp, $sp, 24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    move    $s0, $a0
    sra     $s1, $s0, 31
    xor     $s0, $s0, $s1
    subu    $s0, $s0, $s1
    li      $s1, 1
    beq     $s0, $s1, p_.L1
    nop
    li      $s1, 10
    blt     $s0, $s1, p_.L1
    nop
    li      $v0, 1
    li      $s1, 10
    move    $s0, $a0
    sra     $a0, $s0, 31
    xor     $a0, $a0, $s1
    subu    $a0, $a0, $s1
p_.L2:
    ble     $a0, $s1, p_.L3
    nop
    addiu   $v0, $v0, 1
    div     $a0, $s1
    mflo    $a0
    j       p_.L2
    nop
p_.L3:
    j       p_.L4
    nop
p_.L1:
    li      $v0, 1
p_.L4:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addu    $sp, $sp, 24
    jr      $ra
    nop