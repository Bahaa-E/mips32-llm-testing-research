probe:
    li      $t0, 0                   # i = 0
    li      $t2, 0                   # distinct count = 0
    beq     $a1, $zero, p_probe_empty
    nop                              # delay slot fill

# ---- outer loop: consider element i ----
p_probe_outer:
    sll     $t1, $t0, 2              # i * 4
    addu    $t3, $a0, $t1
    lw      $t3, 0($t3)              # v = a[i]
    li      $t4, 0                   # duplicate flag = 0
    li      $t5, 0                   # j = 0

# ---- inner loop: scan a[0 .. i-1] for a copy of v ----
p_probe_inner:
    slt     $t8, $t5, $t0            # j < i ?
    beq     $t8, $zero, p_probe_inner_done
    nop                              # delay slot fill
    sll     $t6, $t5, 2              # j * 4
    addu    $t7, $a0, $t6
    lw      $t7, 0($t7)              # a[j]
    beq     $t7, $t3, p_probe_dup    # equal -> already seen
    nop                              # delay slot fill
    addiu   $t5, $t5, 1              # j++
    j       p_probe_inner
    nop                              # delay slot fill

p_probe_dup:
    li      $t4, 1                   # mark as duplicate

p_probe_inner_done:
    bne     $t4, $zero, p_probe_advance
    nop                              # delay slot fill
    addiu   $t2, $t2, 1              # first occurrence: count++

p_probe_advance:
    addiu   $t0, $t0, 1              # i++
    blt     $t0, $a1, p_probe_outer
    nop                              # delay slot fill
    move    $v0, $t2                 # low 32 bits of the result
    jr      $ra
    nop                              # delay slot fill

# ---- empty array: zero distinct values ----
p_probe_empty:
    li      $v0, 0
    jr      $ra
    nop                              # delay slot fill