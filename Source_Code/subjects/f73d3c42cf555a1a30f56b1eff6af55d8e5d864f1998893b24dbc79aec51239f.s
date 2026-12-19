probe:
    # Preserve $s0-$s7 and $fp on the stack
    # 9 registers * 4 bytes = 36 bytes. Align to 8 bytes = 40 bytes.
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

    # Move argument to a working register
    move    $t0, $a0

    # Sign-extend the low 12 bits of x
    # Shift left 20 bits to put bit 11 at the sign bit position (31)
    sll     $t0, $t0, 20
    # Shift right arithmetic 20 bits to perform sign extension
    sra     $v0, $t0, 20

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

    # Return to caller
    jr      $ra
    nop