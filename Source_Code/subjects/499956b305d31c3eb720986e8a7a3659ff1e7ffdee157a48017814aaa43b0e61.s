probe:
    # Prologue
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)

    # Handle length == 0: return 0
    bne     $a1, $zero, p_loop_init
    nop
    li      $v0, 0
    j       p_restore
    nop

p_loop_init:
    # $s0 = current index (starts at 1)
    # $s1 = current value (array[0])
    # $s2 = distinct count (starts at 1)
    # $s3 = array base address
    li      $s0, 1
    sll     $t0, $a1, 2
    add     $s3, $a0, $t0          # $s3 = end pointer
    lw      $s1, 0($a0)            # $s1 = array[0]
    li      $s2, 1

p_outer:
    beq     $s0, $a1, p_done
    nop

    # Load current element
    sll     $t0, $s0, 2
    add     $t1, $a0, $t0
    lw      $t1, 0($t1)            # $t1 = array[$s0]

    # Compare $t1 against all previous elements array[0..$s0-1]
    li      $t2, 0                 # inner index
    li      $t3, 0                 # found flag

p_inner:
    beq     $t2, $s0, p_inner_done
    nop

    sll     $t4, $t2, 2
    add     $t4, $a0, $t4
    lw      $t4, 0($t4)            # $t4 = array[$t2]
    beq     $t4, $t1, p_found
    nop
    addiu   $t2, $t2, 1
    j       p_inner
    nop

p_found:
    li      $t3, 1

p_inner_done:
    beq     $t3, $zero, p_new_val
    nop
    # Duplicate found; skip incrementing count
    addiu   $s0, $s0, 1
    j       p_outer
    nop

p_new_val:
    addiu   $s2, $s2, 1            # increment distinct count
    addiu   $s0, $s0, 1
    j       p_outer
    nop

p_done:
    move    $v0, $s2

p_restore:
    lw      $ra, 20($sp)
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24
    jr      $ra
    nop