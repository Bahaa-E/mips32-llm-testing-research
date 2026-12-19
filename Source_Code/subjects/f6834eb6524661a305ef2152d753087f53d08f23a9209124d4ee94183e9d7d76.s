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
    
    # Move argument to a working register
    move    $t0, $a0
    
    # Isolate the low 12 bits
    andi    $t0, $t0, 0xFFF
    
    # Check if the 12th bit (bit 11, value 0x800) is set for sign extension
    andi    $t1, $t0, 0x800
    beq     $t1, $zero, p_done
    nop
    
    # Sign extend: set bits 12-31 to 1
    ori     $t0, $t0, 0xFFFFF000
    
p_done:
    # Move result to return register
    move    $v0, $t0
    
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
    
    # Return
    jr      $ra
    nop