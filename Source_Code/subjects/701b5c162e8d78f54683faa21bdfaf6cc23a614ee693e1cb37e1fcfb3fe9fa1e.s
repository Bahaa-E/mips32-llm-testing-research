probe:
    li      $v0, 0              # result = 0
    ble     $a1, 1, p_.ret      # length 0 or 1 → trivially 1
    nop

    li      $t0, 1              # current run length
    li      $v0, 1              # best run length
    li      $t1, 0              # index i = 0
    addi    $t2, $a1, -1        # last valid index

p_.loop:
    sll     $t3, $t1, 2
    add     $t4, $a0, $t3
    lw      $t5, 0($t4)         # arr[i]
    addi    $t6, $t1, 1
    bge     $t6, $t2, p_.done   # i+1 >= last → finished
    nop

    sll     $t7, $t6, 2
    add     $t8, $a0, $t7
    lw      $t9, 0($t8)         # arr[i+1]
    bne     $t5, $t9, p_.reset  # not equal → reset run
    nop

    addi    $t0, $t0, 1         # extend current run
    move    $t1, $t6            # advance i
    b       p_.cmp
    nop

p_.reset:
    move    $t0, 1              # restart run at length 1
    move    $t1, $t6            # advance i

p_.cmp:
    ble     $t0, $v0, p_.loop   # current ≤ best → keep scanning
    nop
    move    $v0, $t0            # new best

p_.done:
    # fall through

p_.ret:
    jr      $ra
    nop