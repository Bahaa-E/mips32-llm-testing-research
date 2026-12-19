# ------------------------------------------------------------------
# probe: count the indices at which two equal-length word arrays hold
#        identical 32-bit words.
#
#   in :  $a0 = base address of array A (read only)
#         $a1 = base address of array B (read only)
#         $a2 = common element count (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching indices
#
#   clobbers only caller-saved temporaries ($t0-$t5), so $s0-$s7,
#   $fp, $gp and the 8-byte-aligned $sp are left untouched.
#   $ra is used only as the return target, never overwritten.
# ------------------------------------------------------------------
probe:
        move    $t0, $a0             # $t0 = running pointer into A
        move    $t1, $a1             # $t1 = running pointer into B
        move    $t2, $a2             # $t2 = elements still to inspect
        move    $t3, $zero           # $t3 = match counter

        blez    $t2, p_probe_done    # length 0 (or degenerate) -> nothing to do
        nop                          # delay slot

p_probe_loop:
        lw      $t4, 0($t0)          # word of A
        lw      $t5, 0($t1)          # word of B
        addiu   $t0, $t0, 4          # advance A
        addiu   $t1, $t1, 4          # advance B
        bne     $t4, $t5, p_probe_next
        nop                          # delay slot (words differ: no count)

        addiu   $t3, $t3, 1          # words equal: bump counter

p_probe_next:
        addiu   $t2, $t2, -1         # one fewer element
        bnez    $t2, p_probe_loop
        nop                          # delay slot

p_probe_done:
        move    $v0, $t3             # result (count fits in 32 bits)
        jr      $ra                  # back to caller
        nop                          # delay slot