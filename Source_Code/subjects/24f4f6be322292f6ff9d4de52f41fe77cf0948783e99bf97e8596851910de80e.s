probe:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    jal     p_floor_div2
    nop
    move    $v0, $v1
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra
    nop

# p_floor_div2: floor((a0 + a1) / 2) for signed 32-bit integers.
# Returns result in $v1.  Clobbers $t0-$t2.  Preserves $ra.
p_floor_div2:
    add     $t0, $a0, $a1          # t0 = a0 + a1  (32-bit wrap)
    sra     $t1, $t0, 31           # t1 = sign mask (0 or 0xFFFFFFFF)
    and     $t2, $t0, $t1          # t2 = -1 if negative, else 0
    add     $t0, $t0, $t2          # bias toward -inf when odd negative
    sra     $v1, $t0, 1            # arithmetic shift = floor division by 2
    jr      $ra
    nop