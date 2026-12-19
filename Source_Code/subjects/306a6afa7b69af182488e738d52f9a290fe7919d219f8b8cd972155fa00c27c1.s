probe:
    # Preserve $s0-$s7, $fp, $gp
    # 10 registers * 4 bytes = 40 bytes. Align to 8 bytes: 48 bytes.
    subu    $sp, $sp, 48
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    sw      $fp, 32($sp)
    sw      $gp, 36($sp)

    # Calculate (x + y)
    addu    $t0, $a0, $a1

    # Check for overflow/sign to handle floor division correctly
    # If (x+y) is non-negative, sra is equivalent to floor division by 2
    # If (x+y) is negative and odd, sra rounds towards -inf (which is floor)
    # MIPS 'sra' performs arithmetic shift right, which is floor division by 2^n
    sra     $v0, $t0, 1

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
    lw      $gp, 36($sp)
    addu    $sp, $sp, 48

    jr      $ra
    nop