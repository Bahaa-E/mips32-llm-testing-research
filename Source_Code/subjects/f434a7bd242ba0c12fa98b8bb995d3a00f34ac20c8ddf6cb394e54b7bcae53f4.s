probe:
# ------------------------------------------------------------------
# probe($a0 = base of A, $a1 = base of B, $a2 = n)  ->  $v0
#
#   Lexicographic signed comparison of two equal-length word arrays.
#       $v0 = -1  (0xFFFFFFFF)  if A <  B
#       $v0 =   0               if A == B
#       $v0 =  +1               if A >  B
#
#   n is in [0,16]; elements are arbitrary signed 32-bit words.
#   Clobbers only caller-saved $t0-$t5.
#   $s0-$s7, $fp, $gp are never touched, so they are preserved.
#   $ra is saved/restored and $sp is kept 8-byte aligned.
#   Every control transfer is followed by an explicit nop.
# ------------------------------------------------------------------

        addiu   $sp, $sp, -8          # 8-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 4($sp)           # save caller return path

        addu    $t0, $a0, $zero       # $t0 = cursor into A
        addu    $t1, $a1, $zero       # $t1 = cursor into B
        addu    $t2, $a2, $zero       # $t2 = remaining element count

        beq     $t2, $zero, p_probe_equal       # n == 0  ->  arrays equal
        nop                                     # delay-slot nop

p_probe_loop:
        lw      $t3, 0($t0)           # $t3 = A[i]
        lw      $t4, 0($t1)           # $t4 = B[i]

        slt     $t5, $t3, $t4         # signed test: A[i] < B[i] ?
        bne     $t5, $zero, p_probe_less
        nop                                     # delay-slot nop

        slt     $t5, $t4, $t3         # signed test: B[i] < A[i] ?
        bne     $t5, $zero, p_probe_greater
        nop                                     # delay-slot nop

        addiu   $t0, $t0, 4           # advance A cursor
        addiu   $t1, $t1, 4           # advance B cursor
        addiu   $t2, $t2, -1          # one fewer element to compare
        bne     $t2, $zero, p_probe_loop        # elements tied so far
        nop                                     # delay-slot nop

p_probe_equal:                        # all n elements compared equal
        addiu   $v0, $zero, 0         # $v0 = 0
        j       p_probe_exit
        nop                                     # delay-slot nop

p_probe_less:                         # first differing element: A[i] < B[i]
        addiu   $v0, $zero, -1        # $v0 = -1  (0xFFFFFFFF)
        j       p_probe_exit
        nop                                     # delay-slot nop

p_probe_greater:                      # first differing element: A[i] > B[i]
        addiu   $v0, $zero, 1         # $v0 = +1
        j       p_probe_exit
        nop                                     # delay-slot nop

p_probe_exit:
        lw      $ra, 4($sp)           # restore caller return path
        addiu   $sp, $sp, 8           # restore 8-byte-aligned stack
        jr      $ra                    # return to caller
        nop                                     # delay-slot nop