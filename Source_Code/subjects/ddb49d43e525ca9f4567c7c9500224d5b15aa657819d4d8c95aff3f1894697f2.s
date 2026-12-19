probe:
# ------------------------------------------------------------------
# probe - length of the longest contiguous strictly increasing run
#   in : $a0 = base address of read-only word array
#        $a1 = element count (0..16), signed 32-bit elements
#   out: $v0 = low 32 bits of the run length (0 when array is empty)
#   Only caller-saved temporaries ($t0-$t7) are used, therefore
#   $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack are left
#   exactly as they were found.  No calls, no I/O, no data section.
# ------------------------------------------------------------------
        li      $t0, 0              # i   = 0
        li      $t1, 0              # best = 0
        move    $t2, $a1            # n    = length
        blez    $t2, p_done         # n <= 0  ->  empty  ->  0
        nop
        li      $t3, 1              # cur  = 1  (one element is a run)
        move    $t1, $t3            # best = 1
        sll     $t4, $t0, 2         # byte offset of a[0]
        add     $t4, $t4, $a0
        lw      $t5, 0($t4)         # prev = a[0]
        li      $t0, 1              # i    = 1
p_loop:
        bge     $t0, $t2, p_done    # i >= n  ->  scan finished
        nop
        sll     $t6, $t0, 2         # byte offset of a[i]
        add     $t6, $t6, $a0
        lw      $t7, 0($t6)         # cur  = a[i]
        slt     $t4, $t5, $t7       # signed compare: prev < cur ?
        beq     $t4, $zero, p_reset # not increasing -> restart run
        nop
        addi    $t3, $t3, 1         # cur = cur + 1
        j       p_track
        nop
p_reset:
        li      $t3, 1              # cur = 1
p_track:
        move    $t5, $t7            # prev = cur
        slt     $t4, $t1, $t3       # best < cur ?
        beq     $t4, $zero, p_next  # no -> keep old best
        nop
        move    $t1, $t3            # best = cur
p_next:
        addi    $t0, $t0, 1         # i = i + 1
        j       p_loop
        nop
p_done:
        move    $v0, $t1            # return low 32 result bits
        jr      $ra                 # back to caller
        nop