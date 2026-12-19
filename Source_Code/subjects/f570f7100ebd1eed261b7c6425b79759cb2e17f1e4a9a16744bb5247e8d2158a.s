probe:
# $a0 = base of word array, $a1 = length (0..16)
# returns in $v0: max over i<j of (a[i]-a[j]), or 0 if none is positive
# uses only caller-saved temporaries; stack untouched (sp stays 8-byte aligned)

    li      $v0, 0                # result = 0 (also the "no pair" answer)
    slti    $t0, $a1, 2           # length < 2 ?
    bne     $t0, $zero, p_ret     # no pair possible -> return 0
    nop

    sll     $t1, $a1, 2           # byte size of array
    add     $t2, $a0, $t1         # $t2 = end pointer (base + 4*n)
    lw      $t3, 0($a0)           # $t3 = running max of a[0..j-1], start a[0]
    addi    $t4, $a0, 4           # $t4 = &a[1]

p_loop:
    lw      $t5, 0($t4)           # $t5 = a[j]
    sub     $t6, $t3, $t5         # $t6 = pmax - a[j]
    slt     $t7, $v0, $t6         # best < candidate ?
    beq     $t7, $zero, p_upd     # no -> keep best
    nop
    move    $v0, $t6              # best = candidate
p_upd:
    slt     $t7, $t3, $t5         # pmax < a[j] ?
    beq     $t7, $zero, p_next    # no -> pmax unchanged
    nop
    move    $t3, $t5              # pmax = a[j]
p_next:
    addiu   $t4, $t4, 4           # advance to next element
    bne     $t4, $t2, p_loop      # loop while pointer < end
    nop

p_ret:
    jr      $ra                   # return low 32 bits of result in $v0
    nop