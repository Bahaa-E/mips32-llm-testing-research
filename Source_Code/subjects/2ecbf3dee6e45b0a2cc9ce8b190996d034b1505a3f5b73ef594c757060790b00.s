# probe: count distinct signed 32-bit values in array
# $a0 = base address, $a1 = length (0..16)
# returns count in $v0 (low 32 bits)
# Preserves $s0-$s7, $fp, $gp; 8-byte-aligned stack

probe:
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    move    $s0, $a0           # array base
    move    $s1, $a1           # length
    li      $s2, 0             # distinct count
    li      $s3, 0             # outer index i

p_outer:
    slt     $t0, $s3, $s1
    beq     $t0, $zero, p_done
    nop

    # Load array[i] into $t1
    sll     $t2, $s3, 2
    add     $t3, $s0, $t2
    lw      $t1, 0($t3)        # $t1 = array[i]

    # Check if array[i] already appeared in array[0..i-1]
    li      $t4, 0             # inner index j

p_inner:
    slt     $t0, $t4, $s3
    beq     $t0, $zero, p_not_found
    nop

    sll     $t5, $t4, 2
    add     $t6, $s0, $t5
    lw      $t7, 0($t6)        # $t7 = array[j]
    beq     $t1, $t7, p_dup
    nop

    addiu   $t4, $t4, 1
    j       p_inner
    nop

p_dup:
    # Duplicate found; skip increment, advance outer
    addiu   $s3, $s3, 1
    j       p_outer
    nop

p_not_found:
    # New distinct value found
    addiu   $s2, $s2, 1
    addiu   $s3, $s3, 1
    j       p_outer
    nop

p_done:
    move    $v0, $s2

    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop