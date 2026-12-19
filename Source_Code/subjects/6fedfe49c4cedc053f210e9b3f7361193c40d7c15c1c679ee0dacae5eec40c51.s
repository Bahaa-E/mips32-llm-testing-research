probe:
        beq     $a2, $zero, p_probe_equal     # n == 0 : arrays are equal
        nop
        move    $t0, $a0                      # $t0 = cursor into A
        move    $t1, $a1                      # $t1 = cursor into B
        sll     $t2, $a2, 2                   # $t2 = 4 * n
        addu    $t2, $t0, $t2                 # $t2 = one-past-end of A

p_probe_loop:
        lw      $t3, 0($t0)                   # a[i]
        lw      $t4, 0($t1)                   # b[i]
        slt     $t5, $t3, $t4                 # signed a[i] < b[i] ?
        beq     $t5, $zero, p_probe_notlt     # no : could be greater
        nop
        li      $v0, -1                       # yes : A < B
        j       p_probe_ret
        nop

p_probe_notlt:
        bne     $t3, $t4, p_probe_greater     # a[i] > b[i]
        nop
        addiu   $t0, $t0, 4                   # advance both cursors
        addiu   $t1, $t1, 4
        bltu    $t0, $t2, p_probe_loop        # more elements remain ?
        nop
        j       p_probe_equal                 # scanned all n : equal
        nop

p_probe_greater:
        li      $v0, 1                        # A > B
        j       p_probe_ret
        nop

p_probe_equal:
        li      $v0, 0                        # A == B

p_probe_ret:
        jr      $ra                           # $sp, $s0-$s7, $fp, $gp untouched
        nop