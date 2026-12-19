# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements of a word array
#
#   $a0 = base address of read-only word array (never written)
#   $a1 = element count, 0 .. 16 inclusive
#   $v0 = low 32 bits of the number of indices i with a[i+1] > a[i]
#
# Leaf procedure:
#   * $s0-$s7, $fp, $gp are never written
#   * $sp is never written, so the 8-byte-aligned caller frame is intact
#   * $ra is never written and is used for the return path
#   * only caller-saved $t registers are used
# ------------------------------------------------------------------
probe:
        addiu   $t0, $zero, 0         # $t0 = rise counter = 0

        slti    $t2, $a1, 2           # length < 2  ->  no adjacent pairs
        bne     $t2, $zero, p_ret
        nop

        addiu   $t3, $a1, -1          # $t3 = number of adjacent pairs
        addiu   $t4, $a0, 4           # $t4 = &a[1] (window head)

p_loop:
        lw      $t5, -4($t4)          # $t5 = a[i]
        lw      $t6, 0($t4)           # $t6 = a[i+1]
        slt     $t7, $t5, $t6         # signed strict rise?  a[i] < a[i+1]
        addu    $t0, $t0, $t7         # counter += (1 if rise else 0)
        addiu   $t4, $t4, 4           # slide window one element right
        addiu   $t3, $t3, -1          # pairs remaining -= 1
        bne     $t3, $zero, p_loop
        nop

p_ret:
        addu    $v0, $t0, $zero       # result (low 32 bits) in $v0
        jr      $ra                   # back to caller
        nop