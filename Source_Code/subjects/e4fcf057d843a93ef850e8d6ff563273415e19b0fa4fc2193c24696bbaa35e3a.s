probe:
    # Preserve $s0-$s7, $fp, $gp (9 registers) + $ra (1 register) = 10 words
    # Align stack to 8 bytes (10 words -> 12 words = 48 bytes)
    subu    $sp, $sp, 48
    sw      $ra, 44($sp)
    sw      $fp, 40($sp)
    sw      $gp, 36($sp)
    sw      $s7, 32($sp)
    sw      $s6, 28($sp)
    sw      $s5, 24($sp)
    sw      $s4, 20($sp)
    sw      $s3, 16($sp)
    sw      $s2, 12($sp)
    sw      $s1, 8($sp)
    sw      $s0, 4($sp)
    move    $fp, $sp

    # Calculate (x + y) / 2 using floor division
    # To handle potential overflow of (x+y), we use arithmetic shifts
    # x + y = (x & y) + (x | y)
    # (x + y) / 2 = (x & y) + ((x ^ y) >> 1)
    and     $t0, $a0, $a1
    xor     $t1, $a0, $a1
    sra     $t1, $t1, 1
    addu    $v0, $t0, $t1

p_restore:
    lw      $s0, 4($sp)
    lw      $s1, 8($sp)
    lw      $s2, 12($sp)
    lw      $s3, 16($sp)
    lw      $s4, 20($sp)
    lw      $s5, 24($sp)
    lw      $s6, 28($sp)
    lw      $s7, 32($sp)
    lw      $gp, 36($sp)
    lw      $fp, 40($sp)
    lw      $ra, 44($sp)
    addu    $sp, $sp, 48
    jr      $ra
    nop