# probe: count distinct signed 32-bit values in array
# $a0 = base address, $a1 = length (0..16)
# returns count of distinct values in $v0
# preserves $s0-$s7, $fp, $gp; stack 8-byte aligned

probe:
    addiu   $sp, $sp, -40
    sw      $ra, 36($sp)
    sw      $s0, 32($sp)
    sw      $s1, 28($sp)
    sw      $s2, 24($sp)
    sw      $s3, 20($sp)
    sw      $s4, 16($sp)
    sw      $s5, 12($sp)
    sw      $s6, 8($sp)
    sw      $s7, 4($sp)

    # s0 = base address
    move    $s0, $a0
    # s1 = length
    move    $s1, $a1
    # s2 = outer index (i)
    li      $s2, 0
    # s3 = distinct count
    li      $s3, 0
    # s4 = inner index (j)
    li      $s4, 0

    # If length is 0, return 0 immediately
    beq     $s1, $zero, p_.ret
    nop

p_.outer:
    # Check if outer index >= length; if so, done
    bge     $s2, $s1, p_.ret
    nop

    # s5 = current element (array[i])
    sll     $t0, $s2, 2
    add     $t0, $s0, $t0
    lw      $s5, 0($t0)

    # s6 = is_duplicate flag (initially 0 = not duplicate)
    li      $s6, 0
    # s4 = inner index reset to 0
    li      $s4, 0

p_.inner:
    # If inner index >= outer index, no duplicate found
    bge     $s4, $s2, p_.not_dup
    nop

    # Compare array[j] with array[i]
    sll     $t0, $s4, 2
    add     $t0, $s0, $t0
    lw      $t1, 0($t0)
    beq     $t1, $s5, p_.dup_found
    nop
    # Continue inner loop
    addiu   $s4, $s4, 1
    j       p_.inner
    nop

p_.dup_found:
    # Mark as duplicate
    li      $s6, 1

p_.not_dup:
    # If not a duplicate, increment distinct count
    bne     $s6, $zero, p_.skip_inc
    nop
    addiu   $s3, $s3, 1
    nop

p_.skip_inc:
    # Advance outer index
    addiu   $s2, $s2, 1
    j       p_.outer
    nop

p_.ret:
    # Return distinct count in $v0
    move    $v0, $s3

    # Restore saved registers
    lw      $s0, 32($sp)
    lw      $s1, 28($sp)
    lw      $s2, 24($sp)
    lw      $s3, 20($sp)
    lw      $s4, 16($sp)
    lw      $s5, 12($sp)
    lw      $s6, 8($sp)
    lw      $s7, 4($sp)
    lw      $ra, 36($sp)
    addiu   $sp, $sp, 40

    jr      $ra
    nop