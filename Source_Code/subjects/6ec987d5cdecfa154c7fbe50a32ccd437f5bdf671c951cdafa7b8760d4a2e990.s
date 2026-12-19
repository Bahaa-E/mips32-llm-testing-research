probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = length n, 0 <= n <= 16)
#   Returns in $v0 the number of indices i, 0 <= i <= n-2,
#   such that a[i+1] > a[i]  (strict signed rise).
#
# Only caller-saved registers ($v0, $t0-$t7) are used, therefore
# $s0-$s7, $fp, $gp and $ra are never modified, $sp is never touched
# (so it stays 8-byte aligned) and the caller return path is intact.
# No memory writes: the array is treated as read-only.
# ------------------------------------------------------------------

        li      $v0, 0                  # result = 0
        slti    $t1, $a1, 2             # n < 2 ?  (no adjacent pair)
        bne     $t1, $zero, p_ret       # nothing to compare -> return 0
        nop                             # delay slot

        li      $t0, 0                  # i = 0
        sll     $t2, $a1, 2             # n * 4
        addiu   $t2, $t2, -4            # byte offset of a[n-1] = (n-1)*4

p_loop:
        sll     $t3, $t0, 2             # i * 4
        addu    $t4, $a0, $t3           # address of a[i]
        lw      $t5, 0($t4)             # a[i]
        lw      $t6, 4($t4)             # a[i+1]
        slt     $t7, $t5, $t6           # 1 if a[i+1] > a[i] (signed compare)
        addu    $v0, $v0, $t7           # accumulate the rise
        addiu   $t0, $t0, 1             # ++i
        sll     $t3, $t0, 2             # new i * 4
        bne     $t3, $t2, p_loop        # stop once i == n-1
        nop                             # delay slot

p_ret:
        jr      $ra                     # return to caller
        nop                             # delay slot