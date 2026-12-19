probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)

    # Sign-extend low 12 bits of $a0 into $s0
    andi    $s0, $a0, 0x000F
    sll     $s0, $s0, 20
    sra     $s0, $s0, 20

    # Compute 2^12 = 4096 for masking
    li      $s1, 4096
    nop

    # result = sign_extend(x[11:0]) XOR (x >> 12)
    srl     $v0, $a0, 12
    xor     $v0, $v0, $s0
    nop

    # Mask to low 12 bits
    and     $v0, $v0, $s1
    nop

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop