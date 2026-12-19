probe:
# ------------------------------------------------------------------
# probe: count strict rises between adjacent elements
#   $a0 = base address of read-only word array a[0..n-1]
#   $a1 = n, 0 <= n <= 16
#   returns low 32 bits of the count in $v0
#   a strict rise is a pair (a[i-1], a[i]) with a[i] > a[i-1] (signed)
#   preserves $s0-$s7, $fp, $gp, $ra, and the 8-byte-aligned stack
#   clobbers only caller-saved $t0-$t5 (and $v0 as the result)
# ------------------------------------------------------------------
        addiu   $sp, $sp, -8              # 8-byte-aligned frame (delta is a multiple of 8)
        sw      $ra, 0($sp)               # save caller return path

        li      $v0, 0                    # count = 0
        li      $t0, 1                    # i = 1
        slti    $t1, $a1, 2               # n < 2 ?  (no adjacent pairs exist)
        bne     $t1, $zero, p_probe_exit
        nop                               # delay slot filler after branch

        addiu   $t2, $a0, 4               # $t2 -> &a[i]  (base $a0 never written)

p_probe_loop:
        lw      $t3, -4($t2)              # $t3 = a[i-1]
        lw      $t4, 0($t2)               # $t4 = a[i]
        slt     $t5, $t3, $t4             # $t5 = 1 iff a[i] > a[i-1] (signed)
        addu    $v0, $v0, $t5             # count += $t5
        addiu   $t2, $t2, 4               # advance pointer
        addiu   $t0, $t0, 1               # i++
        blt     $t0, $a1, p_probe_loop    # while (i < n)
        nop                               # delay slot filler after branch

p_probe_exit:
        lw      $ra, 0($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # restore 8-byte-aligned stack pointer
        jr      $ra                       # return to caller
        nop                               # delay slot filler after jump