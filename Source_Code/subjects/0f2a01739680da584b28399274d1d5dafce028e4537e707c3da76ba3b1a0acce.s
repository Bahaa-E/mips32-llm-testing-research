# ---------------------------------------------------------------
# probe: longest contiguous strictly increasing run (by element count)
#   in :  $a0 = base address of word array (read only)
#         $a1 = length (0..16), signed elements
#   out:  $v0 = low 32 bits of the longest strictly increasing run length
#               (empty array -> 0)
#   uses: $s0..$s3 (saved/restored), $t0..$t5 (caller saved)
#   stack: 24 bytes, keeps $sp 8-byte aligned, $ra restored
# ---------------------------------------------------------------
probe:
    addiu   $sp, $sp, -24           # frame: ra,s0,s1,s2,s3 + 4 pad (8-byte aligned)
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)
    sw      $s3, 4($sp)
    nop                             # delay slot after store-free prologue

    move    $s0, $a0                # $s0 = array base
    move    $s1, $a1                # $s1 = length n
    li      $v0, 0                  # default answer for empty array
    blez    $s1, p_done             # n <= 0 -> return 0
    nop                             # explicit delay slot nop

    li      $s2, 1                  # $s2 = current run length
    li      $s3, 1                  # $s3 = best run length so far
    li      $t0, 1                  # $t0 = index i (start at 1)

p_loop:
    bge     $t0, $s1, p_end         # i >= n -> scan finished
    nop                             # explicit delay slot nop

    sll     $t1, $t0, 2             # byte offset of a[i]
    add     $t2, $s0, $t1           # $t2 = &a[i]
    lw      $t3, 0($t2)             # $t3 = a[i]
    lw      $t4, -4($t2)            # $t4 = a[i-1]  (i >= 1, always valid)
    slt     $t5, $t4, $t3           # signed: a[i-1] < a[i] ?
    beq     $t5, $zero, p_reset     # not strictly increasing -> break run
    nop                             # explicit delay slot nop

    addiu   $s2, $s2, 1             # run continues: grow current run
    j       p_next
    nop                             # explicit delay slot nop

p_reset:
    slt     $t5, $s3, $s2           # best < current ?
    beq     $t5, $zero, p_next      # no update needed
    nop                             # explicit delay slot nop
    move    $s3, $s2                # record new best
    nop

p_next:
    addiu   $t0, $t0, 1             # i++
    j       p_loop
    nop                             # explicit delay slot nop

p_end:
    slt     $t5, $s3, $s2           # trailing run beats recorded best ?
    beq     $t5, $zero, p_store
    nop                             # explicit delay slot nop
    move    $s3, $s2                # record trailing run
    nop

p_store:
    move    $v0, $s3                # return low 32 bits of best length

p_done:
    lw      $ra, 20($sp)            # restore caller return path
    lw      $s0, 16($sp)
    lw      $s1, 12($sp)
    lw      $s2, 8($sp)
    lw      $s3, 4($sp)
    addiu   $sp, $sp, 24            # restore 8-byte-aligned stack pointer
    jr      $ra
    nop                             # explicit delay slot nop