# ---------------------------------------------------------------------
# probe: lexicographic signed compare of two equal-length word arrays
#   $a0 = base of array A (read-only)
#   $a1 = base of array B (read-only)
#   $a2 = common element count (0..16)
#   returns $v0 = -1 (A < B), 0 (A == B), +1 (A > B)
#
# Clobbers only caller-saved $t0-$t4.
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are untouched.
# ---------------------------------------------------------------------
probe:
        blez    $a2, p_ret_zero            # empty (or degenerate) arrays compare equal
        nop
        move    $t0, $a0                   # cursor into A
        move    $t1, $a1                   # cursor into B
        move    $t2, $a2                   # elements still to examine

p_loop:
        lw      $t3, 0($t0)                # A[i]
        lw      $t4, 0($t1)                # B[i]
        bgt     $t3, $t4, p_ret_one        # signed: A[i] > B[i]  ->  1
        nop
        blt     $t3, $t4, p_ret_mone       # signed: A[i] < B[i]  -> -1
        nop
        addiu   $t0, $t0, 4                # advance A cursor
        addiu   $t1, $t1, 4                # advance B cursor
        addiu   $t2, $t2, -1               # one fewer element
        bne     $t2, $zero, p_loop         # all equal so far, keep scanning
        nop

p_ret_zero:
        li      $v0, 0                     # identical element sequences
        jr      $ra
        nop

p_ret_one:
        li      $v0, 1                     # A is lexicographically greater
        jr      $ra
        nop

p_ret_mone:
        li      $v0, -1                    # A is lexicographically smaller
        jr      $ra
        nop