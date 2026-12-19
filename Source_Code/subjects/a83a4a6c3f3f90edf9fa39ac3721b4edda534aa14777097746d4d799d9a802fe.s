probe:
    # Preserve $s0-$s7, $fp, $gp
    # 10 registers * 4 bytes = 40 bytes. Align to 8 bytes = 48 bytes.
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
    sw      $ra, 40($sp)

    # Calculate (x + y)
    # Use $s0 for sum to ensure safety
    addu    $s0, $a0, $a1

    # Check if sum is negative for floor division
    # If sum >= 0, use logical shift right (arithmetic shift would be wrong for unsigned interpretation)
    # Actually, for signed integers, floor((x+y)/2) is:
    # If sum >= 0: sum >> 1
    # If sum < 0: (sum >> 1) | (sum & 1 ? -1 << 31 : 0) -- or simply arithmetic shift
    
    # MIPS 'sra' (Shift Right Arithmetic) performs floor division for signed integers
    # sra $v0, $s0, 1 is exactly floor((x+y)/2)
    sra     $v0, $s0, 1
    nop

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
    lw      $ra, 40($sp)
    addu    $sp, $sp, 48

    jr      $ra
    nop