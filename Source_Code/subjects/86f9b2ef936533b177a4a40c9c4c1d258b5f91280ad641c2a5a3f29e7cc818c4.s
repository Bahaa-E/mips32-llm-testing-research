# =================================================================
# probe  --  maximum forward difference  a[i] - a[j]  with i < j
#
#   $a0 = base address of read-only word array a[0 .. n-1]
#   $a1 = n,  0 <= n <= 16,  elements in [-1000, 1000]
#
#   returns $v0 = max{ a[i]-a[j] : 0 <= i < j < n }
#                 0 if every such difference is negative, or if
#                   fewer than two elements exist (no pair).
#
#   Register policy: only $v0 and caller-saved $t0-$t9 are used.
#                    $s0-$s7, $fp, $gp are never written.
#                    The stack frame is never touched, so the
#                    caller's 8-byte aligned $sp is preserved.
#                    $ra is only used for the return path.
# =================================================================

probe:
        li      $v0, 0               # best = 0  (floor: never report negative)
        slti    $t0, $a1, 2          # n < 2 ?  -> no pair (i<j) can exist
        bne     $t0, $zero, p_ret    # yes -> return 0 immediately
        nop                          # delay slot

        move    $t1, $a0             # $t1 = array base
        move    $t2, $a1             # $t2 = n
        li      $t3, 1               # j = 1  (j must have a predecessor i)

# ---------------- outer loop: pick j = 1 .. n-1 -------------------
p_outer:
        sll     $t4, $t3, 2          # byte offset 4*j
        add     $t5, $t1, $t4
        lw      $t5, 0($t5)          # $t5 = a[j]
        li      $t6, 0               # i = 0

# ---------------- inner loop: pick i = 0 .. j-1 -------------------
p_inner:
        sll     $t7, $t6, 2          # byte offset 4*i
        add     $t8, $t1, $t7
        lw      $t8, 0($t8)          # $t8 = a[i]
        sub     $t9, $t8, $t5        # $t9 = a[i] - a[j]   (signed 32-bit)
        slt     $t0, $v0, $t9        # best < diff ?
        beq     $t0, $zero, p_skip   # no -> keep current best
        nop                          # delay slot
        move    $v0, $t9             # best = diff
p_skip:
        addiu   $t6, $t6, 1          # i++
        blt     $t6, $t3, p_inner    # i < j -> test next i
        nop                          # delay slot

        addiu   $t3, $t3, 1          # j++
        blt     $t3, $t2, p_outer    # j < n -> next j
        nop                          # delay slot

# ---------------- exit -------------------------------------------
p_ret:
        jr      $ra                  # return to caller
        nop                          # delay slot