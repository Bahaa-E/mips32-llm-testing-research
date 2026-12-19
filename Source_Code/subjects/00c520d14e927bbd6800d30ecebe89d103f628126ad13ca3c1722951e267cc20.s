probe:
# ---------------------------------------------------------------
# probe - length of the longest contiguous strictly increasing run
#   in : $a0 = base address of read-only signed word array
#        $a1 = element count (0..16)
#   out: $v0 = low 32 bits of the run length (0 for an empty array)
#   keeps: $s0-$s7, $fp, $gp, $sp (untouched, 8-byte alignment kept),
#          $ra (returned through)
#   clobbers only caller-saved $t0-$t5
# ---------------------------------------------------------------

        li      $v0, 0              # empty array -> result 0
        blez    $a1, p_ret          # n <= 0 : nothing to scan
        nop

        li      $v0, 1              # one element is already a run of 1
        li      $t2, 1              # $t2 = current run length
        sll     $t3, $a1, 2         # byte size of the array
        add     $t3, $a0, $t3       # $t3 = one-past-the-end address
        addi    $t0, $a0, 4         # $t0 = &a[1]
        lw      $t1, -4($t0)        # $t1 = a[i-1]  (signed word)

p_loop:
        lw      $t4, 0($t0)         # $t4 = a[i]
        slt     $t5, $t1, $t4       # signed compare: a[i-1] < a[i] ?
        beq     $t5, $zero, p_break # not strictly increasing
        nop
        addi    $t2, $t2, 1         # extend the current run
        j       p_track
        nop

p_break:
        li      $t2, 1              # run restarts at a[i]

p_track:
        slt     $t5, $v0, $t2       # current > best ?
        beq     $t5, $zero, p_step
        nop
        move    $v0, $t2            # best = current

p_step:
        move    $t1, $t4            # prev = a[i]
        addi    $t0, $t0, 4         # advance to a[i+1]
        bne     $t0, $t3, p_loop    # stop at one-past-the-end
        nop

p_ret:
        jr      $ra                 # caller return path
        nop