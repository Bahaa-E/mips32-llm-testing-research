probe:
    subu    $sp, $sp, 16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    move    $s0, $a0
    bgez    $s0, p_pos
    nop
    subu    $s0, $zero, $s0
p_pos:
    li      $v0, 1
    li      $t0, 10
    divu    $s0, $t0
    mflo    $s0
    beq     $s0, $zero, p_done
    nop
p_loop:
    addiu   $v0, $v0, 1
    divu    $s0, $t0
    mflo    $s0
    bne     $s0, $zero, p_loop
    nop
p_done:
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addiu   $sp, $sp, 16
    jr      $ra
    nop