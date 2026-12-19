probe:
# ------------------------------------------------------------------
# probe($a0 = base of word array, $a1 = n, 0 <= n <= 16)
#   -> $v0 = number of strict rises a[i+1] > a[i], low 32 bits
#   Preserves $s0-$s7, $fp, $gp; keeps $sp 8-byte aligned; returns via $ra
# ------------------------------------------------------------------
        addiu   $sp, $sp, -16         # 16-byte frame keeps $sp 8-byte aligned
        sw      $ra, 12($sp)          # save caller return path
        sw      $s0, 8($sp)
        sw      $s1, 4($sp)
        sw      $s2, 0($sp)

        move    $s0, $a1              # $s0 = n
        li      $v0, 0                # $v0 = running rise count
        slti    $t0, $s0, 2           # n < 2 ? no adjacent pairs exist
        bne     $t0, $zero, p_ret     # short-circuit for n = 0 or n = 1
        nop

        li      $s1, 0                # $s1 = i
        addiu   $s2, $s0, -1          # $s2 = n-1 = last valid index i

    p_loop:
        sll     $t1, $s1, 2           # byte offset = 4*i
        add     $t2, $a0, $t1         # $t2 = &a[i]
        lw      $t3, 0($t2)           # $t3 = a[i]
        lw      $t4, 4($t2)           # $t4 = a[i+1]
        slt     $t5, $t3, $t4         # signed compare: 1 iff a[i] < a[i+1]
        add     $v0, $v0, $t5         # count += rise (max 15, no overflow)
        addiu   $s1, $s1, 1           # ++i
        slt     $t6, $s1, $s2         # continue while i < n-1
        bne     $t6, $zero, p_loop    # next adjacent pair
        nop

    p_ret:
        lw      $s2, 0($sp)           # restore callee-saved state
        lw      $s1, 4($sp)
        lw      $s0, 8($sp)
        lw      $ra, 12($sp)
        addiu   $sp, $sp, 16          # restore 8-byte-aligned stack
        jr      $ra                   # back to caller
        nop