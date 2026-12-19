probe:
# ------------------------------------------------------------------
# probe : count the indices at which two equal-length word arrays
#         hold identical words.
#   in  : $a0 = base address of array A (word aligned, read only)
#         $a1 = base address of array B (word aligned, read only)
#         $a2 = common element count (0 .. 16)
#   out : $v0 = low 32 bits of the number of matching indices
#   uses (caller saved) : $t0-$t4
#   preserved : $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra
# ------------------------------------------------------------------
    addiu   $sp, $sp, -8            # open an 8-byte aligned frame
    sw      $ra, 0($sp)             # save the caller return path

    addu    $v0, $zero, $zero       # $v0 = running count = 0
    blez    $a2, p_probe_exit       # n <= 0 : nothing to compare
    nop

    or      $t0, $zero, $a0         # $t0 = &A[i]
    or      $t1, $zero, $a1         # $t1 = &B[i]
    addu    $t2, $zero, $zero       # $t2 = i

p_probe_loop:
    lw      $t3, 0($t0)             # $t3 = A[i]
    lw      $t4, 0($t1)             # $t4 = B[i]
    bne     $t3, $t4, p_probe_next  # words differ : do not count
    nop
    addiu   $v0, $v0, 1             # words equal : bump the count

p_probe_next:
    addiu   $t0, $t0, 4             # next word of A
    addiu   $t1, $t1, 4             # next word of B
    addiu   $t2, $t2, 1             # next index
    blt     $t2, $a2, p_probe_loop  # i < n ? keep scanning
    nop

p_probe_exit:
    lw      $ra, 0($sp)             # restore the caller return path
    addiu   $sp, $sp, 8             # restore the 8-byte aligned stack
    jr      $ra
    nop