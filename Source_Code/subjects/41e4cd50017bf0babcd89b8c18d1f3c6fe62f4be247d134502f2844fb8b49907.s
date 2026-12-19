# ------------------------------------------------------------------
# probe : largest a[i]-a[j] over i<j, else 0
#   in : $a0 = base address of word array (read only)
#        $a1 = length (0..16), elements signed -1000..1000
#   out: $v0 = low 32 bits of the answer
#   uses only caller-saved temporaries ($t0-$t5);
#   $s0-$s7, $fp, $gp, $sp and $ra are never modified,
#   so the 8-byte-aligned stack and the return path stay intact.
# ------------------------------------------------------------------
probe:
    move  $v0, $zero           # best difference starts at 0
    slti  $t0, $a1, 2          # length < 2 ?
    bne   $t0, $zero, p_ret    # no pair exists -> return 0
    nop

    sll   $t1, $a1, 2          # byte size of the array
    add   $t1, $a0, $t1        # $t1 = one-past-the-last address
    lw    $t2, 0($a0)          # $t2 = running maximum of a[0..j-1]
    addi  $t3, $a0, 4          # $t3 = address of a[1]

p_loop:
    lw    $t4, 0($t3)          # $t4 = a[j]
    sub   $t5, $t2, $t4        # $t5 = (best earlier value) - a[j]
    ble   $t5, $v0, p_check    # not better than current best
    nop
    move  $v0, $t5             # record new best difference
p_check:
    bge   $t4, $t2, p_next     # a[j] already the running maximum
    nop
    move  $t2, $t4             # raise running maximum to a[j]
p_next:
    addi  $t3, $t3, 4          # advance to next element
    bne   $t3, $t1, p_loop     # more elements to scan
    nop

p_ret:
    jr    $ra                  # back to caller
    nop