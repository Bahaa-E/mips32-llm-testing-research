probe:
# ------------------------------------------------------------------
# $a0 = base address of read-only word array a[]
# $a1 = length n (0 .. 16)
# $v0 = max( 0 , max over i<j of ( a[i] - a[j] ) )
#
# Only caller-saved temporaries ($t0-$t9, $v0) are used.
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched.
# ------------------------------------------------------------------

    li      $v0, 0                  # best = 0 (also the "no pair" answer)
    slti    $t0, $a1, 2             # fewer than two elements ?
    bne     $t0, $zero, p_done      # yes -> nothing to compare
    nop

    li      $t1, 0                  # i = 0

p_outer:
    sll     $t2, $t1, 2             # i * 4
    add     $t2, $a0, $t2           # &a[i]
    lw      $t3, 0($t2)             # $t3 = a[i]
    addi    $t4, $t1, 1             # j = i + 1

p_inner:
    sll     $t5, $t4, 2             # j * 4
    add     $t5, $a0, $t5           # &a[j]
    lw      $t6, 0($t5)             # $t6 = a[j]
    sub     $t7, $t3, $t6           # $t7 = a[i] - a[j]
    slt     $t8, $v0, $t7           # best < diff ?
    beq     $t8, $zero, p_next      # no  -> keep current best
    nop
    move    $v0, $t7                # yes -> best = diff

p_next:
    addi    $t4, $t4, 1             # ++j
    slt     $t9, $t4, $a1           # j < n ?
    bne     $t9, $zero, p_inner     # yes -> next j
    nop

    addi    $t1, $t1, 1             # ++i
    slt     $t9, $t1, $a1           # i < n ?
    bne     $t9, $zero, p_outer     # yes -> next i
    nop

p_done:
    jr      $ra                     # return to caller
    nop