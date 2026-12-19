probe:
    # Preserve $s0-$s7 and $fp on the stack
    # 9 registers * 4 bytes = 36 bytes. Align to 8 bytes: 40 bytes.
    subu    $sp, $sp, 40
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $fp, 32($sp)
    addu    $fp, $sp, 40

    # Sign-extend low 12 bits of $a0
    # Shift left 20 bits to move bit 11 to bit 31
    sll     $v0, $a0, 20
    # Arithmetic shift right 20 bits to sign-extend
    sra     $v0, $v0, 20

    # Restore registers
    lw      $s0, 0($sp)
    lw      $s1, 4($sp)
    lw      $s2, 8($sp)
    lw      $s3, 12($sp)
    lw      $s4, 16($sp)
    lw      $s5, 20($sp)
    lw      $s6, 24($sp)
    lw      $s7, 28($sp)
    lw      $fp, 32($sp)
    addu    $sp, $sp, 40

    jr      $ra
    nop