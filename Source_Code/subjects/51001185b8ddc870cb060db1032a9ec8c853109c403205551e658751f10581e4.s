probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)

    # Sign-extend low 12 bits of $a0 into $s0
    andi    $s0, $a0, 0x000F
    sll     $s0, $s0, 20
    sra     $s0, $s0, 20

    # Compute 2^12 = 4096 in $s1 for masking
    li      $s1, 4096
    nop

    # Mask: keep only low 12 bits of original $a0
    and     $t0, $a0, $s1
    nop

    # Result = sign-extended low 12 bits XOR low 12 bits
    xor     $v0, $s0, $t0
    nop

    lw      $ra, 20($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop