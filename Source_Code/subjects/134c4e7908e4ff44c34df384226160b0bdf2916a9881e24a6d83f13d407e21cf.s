# ---------------------------------------------------------------
# probe: largest a[i]-a[j] with i<j, or 0 if none is positive.
#   in : $a0 = word array base (read-only), $a1 = length (0..16)
#   out: $v0 = low 32 bits of the answer
#   clobbers caller-saved regs only; $s0-$s7, $fp, $gp untouched
#   stack pointer never modified, so it stays 8-byte aligned
# ---------------------------------------------------------------
probe:
    li      $v0, 0                  # default answer: no positive difference
    slti    $t0, $a1, 2             # length < 2  ->  no pair (i<j) exists
    bne     $t0, $zero, p_ret       # nothing to scan
    nop                             # delay slot

    lw      $t1, 0($a0)             # $t1 = running minimum = a[0]
    li      $t2, 1                  # $t2 = i = 1

p_loop:
    sll     $t3, $t2, 2             # byte offset = 4*i
    add     $t4, $a0, $t3           # address of a[i]
    lw      $t5, 0($t4)             # $t5 = a[i]
    sub     $t6, $t5, $t1           # $t6 = a[i] - min(a[0..i-1])
    ble     $t6, $zero, p_upd       # difference not positive -> keep best
    nop                             # delay slot
    move    $v0, $t6                # new best difference
p_upd:
    bge     $t5, $t1, p_next        # a[i] >= min -> minimum unchanged
    nop                             # delay slot
    move    $t1, $t5                # new minimum
p_next:
    addi    $t2, $t2, 1             # advance index
    blt     $t2, $a1, p_loop        # while i < length
    nop                             # delay slot

p_ret:
    jr      $ra                     # return to caller
    nop                             # delay slot