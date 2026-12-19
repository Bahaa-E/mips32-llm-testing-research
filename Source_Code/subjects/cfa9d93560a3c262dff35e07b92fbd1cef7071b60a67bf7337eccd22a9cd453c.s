# -----------------------------------------------------------------------------
# probe: count strict rises between adjacent elements of a word array.
#
#   $a0 = base address of read-only word array (ignored contents-wise: read only)
#   $a1 = element count n, 0 <= n <= 16
#   $v0 = number of indices i with a[i+1] > a[i]   (low 32 bits)
#
# Registers touched: $v0, $t0-$t6 only (all caller-saved).
# $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte-aligned
# stack and the caller's return path are left exactly as found.
# No stack frame is needed because n <= 16 and the loop is a simple scan.
# -----------------------------------------------------------------------------
probe:
        li      $v0, 0                  # result accumulator = 0
        li      $t0, 1                  # i = 1 (compare a[i-1] with a[i])
        slt     $t1, $t0, $a1           # t1 = (1 < n) ? 1 : 0
        beq     $t1, $zero, p_done      # n == 0 or n == 1 -> no pairs
        nop                             # explicit nop after control transfer

p_loop:
        sll     $t2, $t0, 2             # t2 = i * 4  (word offset)
        add     $t3, $a0, $t2           # t3 = &a[i]
        lw      $t4, 0($t3)             # t4 = a[i]
        lw      $t5, -4($t3)            # t5 = a[i-1]
        slt     $t6, $t5, $t4           # t6 = 1 if a[i-1] < a[i]  (strict rise)
        add     $v0, $v0, $t6           # result += t6   (max 15, no overflow)
        addi    $t0, $t0, 1             # i++
        slt     $t1, $t0, $a1           # t1 = (i < n) ? 1 : 0
        bne     $t1, $zero, p_loop      # continue while i < n
        nop                             # explicit nop after control transfer

p_done:
        jr      $ra                     # return; $v0 holds the count
        nop                             # explicit nop after control transfer