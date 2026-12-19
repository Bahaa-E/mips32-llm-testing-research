probe:                                  # $a0 = base of word array, $a1 = length (0..16)
                                        # returns in $v0 the length (low 32 bits) of the
                                        # longest contiguous strictly increasing run;
                                        # empty array (or no run) yields 0.
        move    $t1, $a1                # $t1 = n
        move    $t2, $a0                # $t2 = base address
        move    $v0, $zero              # best = 0  (empty input -> 0)
        beq     $t1, $zero, p_ret       # n == 0 ? nothing to scan
        nop
        li      $t5, 1                  # cur = 1 (one element is a run of length 1)
        move    $v0, $t5                # best = 1
        li      $t0, 1                  # i = 1
        j       p_test
        nop

p_loop:                                 # body: compare a[i-1] with a[i]
        sll     $t3, $t0, 2             # byte offset of a[i]
        add     $t3, $t3, $t2           # $t3 = &a[i]
        lw      $t4, -4($t3)            # $t4 = a[i-1]
        lw      $t6, 0($t3)             # $t6 = a[i]
        slt     $t7, $t4, $t6           # signed: a[i-1] < a[i] ?
        beq     $t7, $zero, p_reset     # not strictly increasing -> break run
        nop
        addi    $t5, $t5, 1             # extend current run
        j       p_have
        nop

p_reset:
        li      $t5, 1                  # start a fresh run at a[i]

p_have:
        slt     $t7, $v0, $t5           # best < cur ?
        beq     $t7, $zero, p_next
        nop
        move    $v0, $t5                # record new best

p_next:
        addi    $t0, $t0, 1             # ++i

p_test:
        slt     $t7, $t0, $t1           # i < n ?
        bne     $t7, $zero, p_loop
        nop

p_ret:                                  # $sp untouched (8-byte alignment kept),
        jr      $ra                     # $ra, $s0-$s7, $fp, $gp untouched
        nop