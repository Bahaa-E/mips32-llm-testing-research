probe:
# -----------------------------------------------------------------------
# probe : lexicographic signed compare of two equal-length word arrays
#   in : $a0 = base of array A (read-only), $a1 = base of array B (read-only)
#        $a2 = element count n, 0 <= n <= 16
#   out: $v0 = -1 if A < B, 0 if A == B, +1 if A > B   (low 32 bits)
#   uses only caller-saved temporaries ($t0-$t8) plus $v0, so
#   $s0-$s7, $fp and $gp are never touched.
# -----------------------------------------------------------------------
        addiu   $sp, $sp, -8               # 8-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 4($sp)                # save caller return path
        move    $t0, $a0                   # base of A
        move    $t1, $a1                   # base of B
        move    $t2, $zero                 # index i = 0
        move    $v0, $zero                 # default verdict: equal
        beq     $a2, $t2, p_probe_ret      # n == 0 -> lexicographically equal
        nop

p_probe_loop:
        sll     $t3, $t2, 2                # byte offset = 4*i
        addu    $t4, $t0, $t3              # &A[i]
        addu    $t5, $t1, $t3              # &B[i]
        lw      $t6, 0($t4)                # A[i] (signed word)
        lw      $t7, 0($t5)                # B[i] (signed word)
        slt     $t8, $t6, $t7              # signed: A[i] < B[i] ?
        beq     $t8, $zero, p_probe_greater
        nop
        li      $v0, -1                    # A < B  -> -1 (0xFFFFFFFF)
        j       p_probe_ret
        nop

p_probe_greater:
        slt     $t8, $t7, $t6              # signed: A[i] > B[i] ?
        beq     $t8, $zero, p_probe_next   # elements equal, keep scanning
        nop
        li      $v0, 1                     # A > B  -> +1
        j       p_probe_ret
        nop

p_probe_next:
        addiu   $t2, $t2, 1                # i = i + 1
        blt     $t2, $a2, p_probe_loop     # i < n ?
        nop
        j       p_probe_ret                # scanned all n: still equal
        nop

p_probe_ret:
        lw      $ra, 4($sp)                # restore caller return path
        addiu   $sp, $sp, 8                # restore 8-byte-aligned stack
        jr      $ra
        nop