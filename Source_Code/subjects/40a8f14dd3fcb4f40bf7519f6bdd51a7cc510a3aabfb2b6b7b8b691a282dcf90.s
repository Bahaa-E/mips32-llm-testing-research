# probe: count distinct signed 32-bit values in array
# $a0 = base address, $a1 = length (0..16)
# returns count of distinct values in $v0
# compatible with QtSPIM and MARS (MIPS32)

probe:
    beq     $a1, $zero, p_ret_zero
     nop

    # Allocate 136 bytes (17 slots × 8 bytes) for (value, seen_flag) pairs
    addiu   $sp, $sp, -136
     nop

    # Zero all 17 seen-flag words (offset 4 within each 8-byte slot)
    li      $t0, 0
    li      $t1, 0
p_zero:
    sw      $t0, 4($sp, $t1)
    addiu   $t1, $t1, 8
    blt     $t1, 136, p_zero
     nop

    # Outer loop: for i = 0 to length-1
    li      $t0, 0
p_outer:
    beq     $t0, $a1, p_done
     nop

    # Load array[i]
    sll     $t2, $t0, 2
    add     $t3, $a0, $t2
    lw      $t4, 0($t3)

    # Inner loop: scan slots 0..i-1 for matching value
    li      $t5, 0
p_inner:
    beq     $t5, $t0, p_new
     nop

    sll     $t6, $t5, 3
    add     $t7, $sp, $t6
    lw      $t8, 0($t7)
    bne     $t8, $t4, p_inner_next
     nop

    # Match found — mark slot as seen
    li      $t9, 1
    sw      $t9, 4($t7)
    j       p_outer_next
     nop

p_inner_next:
    addiu   $t5, $t5, 1
    j       p_inner
     nop

p_new:
    # No match — store value in slot i, leave seen_flag = 0
    sll     $t6, $t0, 3
    add     $t7, $sp, $t6
    sw      $t4, 0($t7)

p_outer_next:
    addiu   $t0, $t0, 1
    j       p_outer
     nop

p_done:
    # Count slots whose seen_flag is non-zero
    li      $v0, 0
    li      $t0, 0
p_count:
    beq     $t0, $a1, p_pop
     nop

    sll     $t1, $t0, 3
    add     $t2, $sp, $t1
    lw      $t3, 4($t2)
    beq     $t3, $zero, p_count_next
     nop

    addiu   $v0, $v0, 1

p_count_next:
    addiu   $t0, $t0, 1
    j       p_count
     nop

p_pop:
    addiu   $sp, $sp, 136
     nop
    jr      $ra
     nop

p_ret_zero:
    li      $v0, 0
    jr      $ra
     nop