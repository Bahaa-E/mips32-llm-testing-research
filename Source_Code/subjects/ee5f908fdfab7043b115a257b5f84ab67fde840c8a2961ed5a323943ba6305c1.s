probe:
    # Preserve $s0-$s7 on the stack
    subu    $sp, $sp, 36        # Allocate 36 bytes (8-byte aligned)
    sw      $s0, 0($sp)
    sw      $s1, 4($sp)
    sw      $s2, 8($sp)
    sw      $s3, 12($sp)
    sw      $s4, 16($sp)
    sw      $s5, 20($sp)
    sw      $s6, 24($sp)
    sw      $s7, 28($sp)
    # $fp is preserved by the caller convention, but we save it if we modify it
    sw      $fp, 32($sp)
    move    $fp, $sp

    # Compare unsigned $a0 and $a1
    # sltu sets $v0 to 1 if $a0 < $a1, else 0
    sltu    $t0, $a0, $a1
    bne     $t0, $zero, p_less
    nop

    # If not less, check if equal
    beq     $a0, $a1, p_equal
    nop

    # If not less and not equal, then $a0 > $a1
    li      $v0, 1
    j       p_exit
    nop

p_less:
    li      $v0, -1
    j       p_exit
    nop

p_equal:
    li      $v0, 0
    j       p_exit
    nop

p_exit:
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
    addu    $sp, $sp, 36
    
    jr      $ra
    nop