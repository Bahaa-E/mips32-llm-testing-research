probe:
# ------------------------------------------------------------------
# probe($a0 = word* base, $a1 = length 0..16)
#   returns in $v0 the length of the longest contiguous strictly
#   increasing run (signed compare); empty array -> 0
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte aligned $sp
# ------------------------------------------------------------------
    addiu   $sp, $sp, -24          # 24 bytes keeps $sp 8-byte aligned
    sw      $ra, 20($sp)
    sw      $s0, 16($sp)
    sw      $s1, 12($sp)
    sw      $s2, 8($sp)

    move    $s0, $a0               # base address
    move    $s1, $a1               # element count
    li      $s2, 0                 # best = 0
    blez    $s1, p_done            # length 0 (or less) -> empty
    nop

    li      $t3, 1                 # cur = 1
    li      $s2, 1                 # best = 1
    lw      $t5, 0($s0)            # previous element
    li      $t2, 1                 # i = 1

p_loop:
    sll     $t7, $t2, 2            # byte offset = i*4
    add     $t7, $s0, $t7
    lw      $t6, 0($t7)            # current element
    slt     $t8, $t5, $t6          # signed: prev < cur ?
    beq     $t8, $zero, p_reset    # not increasing -> restart run
    nop
    addi    $t3, $t3, 1            # extend current run
    j       p_have
    nop
p_reset:
    li      $t3, 1                 # run restarts at this element
p_have:
    slt     $t8, $s2, $t3          # cur > best ?
    beq     $t8, $zero, p_next
    nop
    move    $s2, $t3               # record new best
p_next:
    move    $t5, $t6               # prev = cur
    addi    $t2, $t2, 1            # i++
    blt     $t2, $s1, p_loop       # while i < length
    nop

p_done:
    move    $v0, $s2               # low 32 bits of the answer

    lw      $s2, 8($sp)
    lw      $s1, 12($sp)
    lw      $s0, 16($sp)
    lw      $ra, 20($sp)
    addiu   $sp, $sp, 24           # restore 8-byte aligned stack
    jr      $ra
    nop