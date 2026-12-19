probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Sign-extend low 12 bits of $a0
    sll     $s0, $a0, 20
    sra     $s0, $s0, 20

    # s0 = sign-extended value
    # Compute s0 * s0 (low 32 bits)
    mul     $s1, $s0, $s0

    # Compute s0 + s1
    add     $s2, $s0, $s1

    # Compute s2 ^ s0
    xor     $s3, $s2, $s0

    # Return s3
    add     $v0, $s3, $zero

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop