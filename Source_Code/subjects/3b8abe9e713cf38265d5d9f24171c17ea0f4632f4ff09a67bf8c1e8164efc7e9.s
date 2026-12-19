probe:
# ------------------------------------------------------------------
# probe: count the indices i (0 <= i < n) for which A[i] == B[i]
#
#   in :  $a0 = base address of word array A (read only)
#         $a1 = base address of word array B (read only)
#         $a2 = n, common length (0 .. 16)
#   out:  $v0 = low 32 bits of the number of matching positions
#
#   clobbers only caller-saved registers ($v0, $t0, $t1, $t2, $a0, $a1)
#   $s0-$s7, $fp, $gp, $sp and $ra are never written, so the
#   8-byte-aligned stack frame and the caller return path are intact.
#   No stack traffic is needed at all: the whole scan is register based.
# ------------------------------------------------------------------

    li      $v0, 0                  # count = 0
    blez    $a2, p_probe_ret        # n <= 0  ->  nothing to compare
    nop                             # branch delay slot

    li      $t0, 0                  # i = 0

p_probe_loop:
    lw      $t1, 0($a0)             # x = A[i]
    lw      $t2, 0($a1)             # y = B[i]
    beq     $t1, $t2, p_probe_eq    # words equal?
    nop                             # branch delay slot

p_probe_next:                       # advance both cursors
    addiu   $a0, $a0, 4             # A += 1 word
    addiu   $a1, $a1, 4             # B += 1 word
    addiu   $t0, $t0, 1             # ++i
    bne     $t0, $a2, p_probe_loop  # i != n ?  (n >= 1 here)
    nop                             # branch delay slot

    jr      $ra                     # done: result already in $v0
    nop                             # branch delay slot

p_probe_eq:
    addiu   $v0, $v0, 1             # count++
    b       p_probe_next            # common tail
    nop                             # branch delay slot

p_probe_ret:
    jr      $ra                     # empty / trivial case, $v0 = 0
    nop                             # branch delay slot