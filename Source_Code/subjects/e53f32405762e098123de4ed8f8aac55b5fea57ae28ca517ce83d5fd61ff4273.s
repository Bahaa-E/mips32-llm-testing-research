# probe: count distinct signed 32-bit values in array
#   $a0 = base address of word array (read-only)
#   $a1 = length (0..16)
#   returns: number of distinct values in $v0 (low 32 bits)
#
# Strategy: insertion sort the array in-place on the stack,
# then scan for transitions between adjacent elements.

probe:
    addiu   $sp, $sp, -40
    sw      $ra, 36($sp)
    sw      $s0, 28($sp)
    sw      $s1, 24($sp)
    sw      $s2, 20($sp)
    sw      $s3, 16($sp)
    sw      $s4, 12($sp)
    sw      $s5, 8($sp)
    sw      $s6, 4($sp)
    sw      $s7, 0($sp)

    # Guard: length <= 0 → 0 distinct values
    blez    $a1, p_.zero
     nop

    # Copy array elements onto stack (words 0..n-1 at 0($sp)..)
    li      $s0, 0
p_.copy:
    sll     $t0, $s0, 2
    add     $t1, $a0, $t0
    lw      $t2, 0($t1)
    sw      $t2, 0($sp)
    addiu   $s0, $s0, 1
    blt     $s0, $a1, p_.copy
     nop

    # Insertion sort: for i = 1 to n-1
    li      $s0, 1
p_.sort_outer:
    bge     $s0, $a1, p_.sort_done
     nop

    # key = arr[i]
    sll     $t0, $s0, 2
    add     $t1, $sp, $t0
    lw      $s1, 0($t1)          # s1 = key

    # j = i - 1
    addiu   $s2, $s0, -1

p_.sort_inner:
    bltz    $s2, p_.sort_insert
     nop

    # Load arr[j]
    sll     $t0, $s2, 2
    add     $t1, $sp, $t0
    lw      $t3, 0($t1)

    # If arr[j] > key, shift arr[j] → arr[j+1]
    ble     $t3, $s1, p_.sort_insert
     nop

    addiu   $t4, $t1, 4
    sw      $t3, 0($t4)
    addiu   $s2, $s2, -1
    j       p_.sort_inner
     nop

p_.sort_insert:
    # Place key at position j+1
    sll     $t0, $s2, 2
    add     $t1, $sp, $t0
    addiu   $t1, $t1, 4
    sw      $s1, 0($t1)

    addiu   $s0, $s0, 1
    j       p_.sort_outer
     nop

p_.sort_done:
    # Count distinct: start with 1 (array is non-empty)
    li      $s3, 1
    li      $s4, 1

p_.count:
    bge     $s4, $a1, p_.count_done
     nop

    # Compare sorted[s4] with sorted[s4 - 1]
    sll     $t0, $s4, 2
    add     $t1, $sp, $t0
    lw      $t2, 0($t1)

    sll     $t3, $s4, 2
    add     $t3, $t3, -4
    add     $t3, $sp, $t3
    lw      $t4, 0($t3)

    bne     $t2, $t4, p_.diff
     nop

p_.same:
    addiu   $s4, $s4, 1
    j       p_.count
     nop

p_.diff:
    addiu   $s3, $s3, 1
    addiu   $s4, $s4, 1
    j       p_.count
     nop

p_.count_done:
    move    $v0, $s3
    j       p_.restore
     nop

p_.zero:
    li      $v0, 0

p_.restore:
    lw      $ra, 36($sp)
    lw      $s0, 28($sp)
    lw      $s1, 24($sp)
    lw      $s2, 20($sp)
    lw      $s3, 16($sp)
    lw      $s4, 12($sp)
    lw      $s5, 8($sp)
    lw      $s6, 4($sp)
    lw      $s7, 0($sp)
    addiu   $sp, $sp, 40
    jr      $ra
     nop