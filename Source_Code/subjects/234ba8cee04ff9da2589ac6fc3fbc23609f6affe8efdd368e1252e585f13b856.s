# probe: count distinct signed 32-bit values in array
# $a0 = base address, $a1 = length (0..16)
# returns count in $v0 (low 32 bits)
# preserves $s0-$s7, $fp, $gp; 8-byte-aligned stack

probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    sw      $s4, 0($sp)

    move    $s0, $a0          # array base
    move    $s1, $a1          # length
    li      $s2, 0            # distinct count
    li      $s3, 0            # outer index i

p_outer:
    slt     $t0, $s3, $s1
    beq     $t0, $zero, p_done
    nop

    # Load candidate value
    sll     $t0, $s3, 2
    add     $t1, $s0, $t0
    lw      $t2, 0($t1)       # t2 = array[i]

    # Check if t2 already exists in array[0..i-1]
    li      $s4, 0            # inner index j
    li      $t4, 0            # duplicate flag

p_inner:
    slt     $t0, $s4, $s3
    beq     $t0, $zero, p_inner_done
    nop

    sll     $t3, $s4, 2
    add     $t5, $s0, $t3
    lw      $t6, 0($t5)       # t6 = array[j]
    beq     $t6, $t2, p_dup
    nop
    addiu   $s4, $s4, 1
    j       p_inner
    nop

p_dup:
    li      $t4, 1            # mark as duplicate

p_inner_done:
    beq     $t4, $zero, p_new
    nop
    addiu   $s3, $s3, 1
    j       p_outer
    nop

p_new:
    addiu   $s2, $s2, 1       # increment distinct count
    addiu   $s3, $s3, 1
    j       p_outer
    nop

p_done:
    move    $v0, $s2          # return distinct count

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    lw      $s4, 0($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop