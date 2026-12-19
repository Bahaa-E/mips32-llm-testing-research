probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    li      $s0, 0
    li      $s1, 32
    li      $v0, 0
p_loop:
    beq     $s1, $zero, p_done
    nop
    andi    $t0, $a0, 1
    nop
    add     $v0, $v0, $t0
    nop
    sra     $a0, $a0, 1
    nop
    addiu   $s1, $s1, -1
    nop
    j       p_loop
    nop
p_done:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop