probe:
    # Prologue
    addiu   $sp, $sp, -8
    sw      $ra, 4($sp)
    beq     $a1, $zero, p_empty
    nop

    # --- Phase 1: Find minimum ---
    sll     $t0, $a1, 2
    sub     $t0, $t0, 4
    add     $t1, $a0, $t0
    lw      $t2, 0($t1)           # t2 = min_val
    li      $t3, 0                # t3 = count
    li      $t4, 0                # t4 = index

p_loop_min:
    sll     $t5, $t4, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)
    bge     $t7, $t2, p_min_next
    nop
    move    $t2, $t7              # new minimum found
    li      $t3, 1
    j       p_min_next
    nop

p_min_next:
    addiu   $t4, $t4, 1
    blt     $t4, $a1, p_loop_min
    nop

    # --- Phase 2: Find maximum ---
    li      $t4, 0
    lw      $t2, 0($a0)           # t2 = max_val

p_loop_max:
    sll     $t5, $t4, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)
    ble     $t7, $t2, p_max_next
    nop
    move    $t2, $t7              # new maximum found
    li      $t3, 1
    j       p_max_next
    nop

p_max_next:
    addiu   $t4, $t4, 1
    blt     $t4, $a1, p_loop_max
    nop

    # --- Phase 3: Count distinct values ---
    li      $t4, 0                # t4 = i

p_loop_outer:
    sll     $t5, $t4, 2
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)           # t7 = arr[i]

    addiu   $t0, $t4, 1           # t0 = j = i + 1

p_loop_inner:
    bge     $t0, $a1, p_outer_next
    nop
    sll     $t1, $t0, 2
    add     $t2, $a0, $t1
    lw      $t3, 0($t2)
    beq     $t3, $t7, p_found_dup
    nop
    addiu   $t0, $t0, 1
    j       p_loop_inner
    nop

p_found_dup:
    addiu   $t3, $t3, 1           # skip this duplicate
    j       p_loop_outer
    nop

p_outer_next:
    addiu   $t3, $t3, 1           # arr[i] is distinct
    addiu   $t4, $t4, 1
    blt     $t4, $a1, p_loop_outer
    nop
    j       p_done
    nop

p_empty:
    li      $t3, 0

p_done:
    move    $v0, $t3

    # Epilogue
    lw      $ra, 4($sp)
    addiu   $sp, $sp, 8
    jr      $ra
    nop