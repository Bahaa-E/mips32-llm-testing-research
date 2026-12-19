# probe: count strict rises (a[i+1] > a[i]) over a[0..n-1]
#   in : $a0 = word-array base (read-only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the count
#   uses only caller-saved temporaries; $s0-$s7, $fp, $gp, $sp, $ra untouched

probe:
        move    $v0, $zero                    # result = 0
        slti    $t0, $a1, 2                   # fewer than 2 elements -> no pairs
        beq     $t0, $zero, p_loop            # n >= 2, enter the scan
        nop                                   # delay-slot nop after branch

p_ret:
        jr      $ra                           # return to caller (stack untouched)
        nop                                   # delay-slot nop after jump

p_loop:
        move    $t1, $zero                    # i = 0

p_next:
        sll     $t2, $t1, 2                   # byte offset = 4*i
        add     $t3, $a0, $t2                 # address of a[i]
        lw      $t4, 0($t3)                   # a[i]
        lw      $t5, 4($t3)                   # a[i+1]
        slt     $t6, $t4, $t5                 # signed: a[i] < a[i+1] ?
        add     $v0, $v0, $t6                 # accumulate the rise
        addiu   $t1, $t1, 1                   # i = i + 1
        slt     $t7, $t1, $a1                 # i < n ?
        bne     $t7, $zero, p_next            # loop while i < n
        nop                                   # delay-slot nop after branch

        j       p_ret                         # scan finished
        nop                                   # delay-slot nop after jump