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
    li      $s2, 1
p_.L2:
    div     $s0, $s1
    mflo    $s0
    mfhi    $t0
    beq     $t0, $zero, p_.L3
    nop
    addiu   $v0, $v0, 1
    mult    $s1, $s1
    mflo    $s1
    j       p_.L2
    nop
p_.L3:
    addiu   $v0, $v0, 1
    j       p_.Ldone
    nop
p_.L1:
    move    $v0, $s1
p_.Ldone:
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop