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
    
    # Move $a0 to a temporary register
    move    $t0, $a0
    
    # Extract low 12 bits
    andi    $t1, $t0, 0xFFF
    
    # Sign-extend from bit 11 (value 0x800)
    # If bit 11 is set, fill bits 12-31 with 1s
    andi    $t2, $t1, 0x800
    beq     $t2, $zero, p_done
    nop
    
    ori     $t1, $t1, 0xFFFFF000
    
p_done:
    move    $v0, $t1
    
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