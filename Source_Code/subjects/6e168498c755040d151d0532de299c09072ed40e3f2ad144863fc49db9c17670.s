# -----------------------------------------------------------------------------
# probe - longest contiguous strictly increasing run (by element count)
#
#   in :  $a0 = base address of word array (read only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = length of the longest strictly increasing contiguous run
#               (0 for an empty array, 1 for a single element)
#
#   Uses only caller-saved temporaries ($t0-$t7, $v0).
#   $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are never touched,
#   so the caller's frame and return path are restored automatically.
#   Signed comparison is done with slt (full 32-bit signed range is safe).
#   Every control transfer is followed by an explicit nop delay slot.
# -----------------------------------------------------------------------------
probe:
        li      $v0, 0                   # default result: empty -> 0
        blez    $a1, p_ret               # count <= 0 : nothing to scan
        nop

        li      $v0, 1                   # count >= 1 : run of one element
        li      $t0, 1                   # $t0 = current run length
        li      $t1, 1                   # $t1 = best  run length
        li      $t2, 0                   # $t2 = index i
        sll     $t3, $a0, 2              # $t3 = byte address of a[i]

p_loop:
        addi    $t2, $t2, 1              # i = i + 1
        beq     $t2, $a1, p_done         # i == count : scan finished
        nop

        lw      $t4, 0($t3)              # $t4 = a[i]
        lw      $t5, -4($t3)             # $t5 = a[i-1]
        addi    $t3, $t3, 4              # advance pointer

        slt     $t6, $t5, $t4            # signed: a[i-1] < a[i] ?
        beq     $t6, $zero, p_reset      # not strictly increasing
        nop

        addi    $t0, $t0, 1              # extend the current run
        slt     $t7, $t1, $t0            # best < current ?
        beq     $t7, $zero, p_loop       # no : keep the old best
        nop

        move    $t1, $t0                 # yes : new best
        j       p_loop
        nop

p_reset:
        li      $t0, 1                   # break the chain, run restarts here
        j       p_loop
        nop

p_done:
        move    $v0, $t1                 # return the longest run length

p_ret:
        jr      $ra                      # caller-saved only, stack untouched
        nop