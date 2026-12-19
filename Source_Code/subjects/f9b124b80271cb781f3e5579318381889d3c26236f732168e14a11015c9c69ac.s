probe:
    # Save $s0 to preserve it as per requirements
    subu    $sp, $sp, 4
    sw      $s0, 0($sp)
    nop

    # $a0 = x, $a1 = k
    # Rotate left: (x << k) | (x >> (32 - k))
    
    # Handle k=0 case to avoid shift by 32 (undefined behavior in some architectures)
    beq     $a1, $zero, p_done
    nop

    # Calculate (x << k)
    sllv    $t0, $a0, $a1
    nop

    # Calculate (x >> (32 - k))
    # 32 - k
    li      $t1, 32
    subu    $t1, $t1, $a1
    srlv    $t2, $a0, $t1
    nop

    # Combine
    or      $v0, $t0, $t2
    nop
    j       p_exit
    nop

p_done:
    move    $v0, $a0
    nop

p_exit:
    # Restore $s0
    lw      $s0, 0($sp)
    nop
    addu    $sp, $sp, 4
    nop
    
    jr      $ra
    nop