probe:
# ------------------------------------------------------------------
# probe  --  count strict rises between adjacent elements
#
#   $a0 = base address of a word array (treated as read-only)
#   $a1 = element count, 0 <= n <= 16
#   $v0 = low 32 bits of the number of indices i, 0 <= i <= n-2,
#         for which a[i+1] > a[i]  (signed comparison)
#
# Register discipline:
#   * only caller-saved temporaries are used ($t0-$t4, $v0, $a0, $a1)
#   * $s0-$s7, $fp, $gp are never written
#   * $sp is never written, so the 8-byte-aligned stack is left intact
#   * $ra is never written, so the caller return path is preserved
# ------------------------------------------------------------------

    li      $v0, 0                  # count = 0
    slti    $t0, $a1, 2             # n < 2  ->  no adjacent pairs exist
    bne     $t0, $zero, p_ret       # nothing to scan, return 0
    nop                             # explicit nop after control transfer

    addi    $t1, $a1, -1            # number of adjacent pairs = n - 1
    sll     $t1, $t1, 2             # byte distance base -> a[n-1]
    add     $t1, $a0, $t1           # $t1 = address of a[n-1] (end marker)

p_loop:
    lw      $t2, 0($a0)             # cur = a[i]
    lw      $t3, 4($a0)             # nxt = a[i+1]
    slt     $t4, $t2, $t3           # 1 if a[i] < a[i+1] (strict rise)
    add     $v0, $v0, $t4           # count += rise
    addi    $a0, $a0, 4             # slide window one element forward
    bne     $a0, $t1, p_loop        # stop once cur reaches a[n-1]
    nop                             # explicit nop after control transfer

p_ret:
    jr      $ra                     # return to caller (count in $v0)
    nop                             # explicit nop after control transfer