probe:
    # Prologue
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Initialize
    li      $s0, 0              # $s0 = count of distinct values
    li      $s1, 0              # $s1 = index i
    beq     $a1, $zero, p_done
    nop

p_outer:
    # Load array[i] into $t0
    sll     $t1, $s1, 2
    add     $t2, $a0, $t1
    lw      $t0, 0($t2)

    # Compare $t0 with array[0..i-1]
    li      $s2, 0              # inner index j
p_inner:
    sll     $t3, $s2, 2
    add     $t4, $a0, $t3
    lw      $t5, 0($t4)
    beq     $t0, $t5, p_found_dup
    nop
    addiu   $s2, $s2, 1
    blt     $s2, $s1, p_inner
    nop

    # $t0 is distinct from all previous elements
    addiu   $s0, $s0, 1
    j       p_next
    nop

p_found_dup:
    # Duplicate found; do not increment count
    nop

p_next:
    addiu   $s1, $s1, 1
    blt     $s1, $a1, p_outer
    nop

p_done:
    # Result: low 32 bits of count in $v0
    move    $v0, $s0

    # Epilogue
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop