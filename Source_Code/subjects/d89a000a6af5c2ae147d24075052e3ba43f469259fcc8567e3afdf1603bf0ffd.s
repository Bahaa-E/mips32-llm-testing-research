probe:
# ------------------------------------------------------------------
# probe - count the number of distinct values in a read-only word array
#
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = number of distinct values (low 32 result bits)
#
#   Method: for every index i, scan a[0..i-1]; if a[i] was never seen
#           before it is a new distinct value.  n <= 16, so the O(n^2)
#           scan costs at most 120 comparisons - no scratch buffer and
#           therefore no stack traffic is needed at all.
#
#   Register discipline: only caller-saved temporaries ($t0-$t7) plus
#   $v0/$a0/$a1 are touched, so $s0-$s7, $fp, $gp, $ra and $sp are
#   already intact; $sp is never modified, hence the 8-byte stack
#   alignment and the caller return path are preserved exactly.
# ------------------------------------------------------------------
    li      $v0, 0                  # distinct = 0
    blez    $a1, p_ret              # n <= 0  ->  answer is 0
    nop
    move    $t0, $zero              # i = 0

p_i:
    sll     $t2, $t0, 2             # byte offset = 4*i
    add     $t3, $a0, $t2
    lw      $t1, 0($t3)             # x = a[i]
    move    $t4, $zero              # j = 0

p_j:
    sll     $t5, $t4, 2             # byte offset = 4*j
    add     $t6, $a0, $t5
    lw      $t7, 0($t6)             # a[j]
    beq     $t7, $t1, p_next        # a[j] == x -> x already counted
    nop
    addi    $t4, $t4, 1             # ++j
    blt     $t4, $t0, p_j           # while j < i
    nop
    addi    $v0, $v0, 1             # first occurrence -> distinct++

p_next:
    addi    $t0, $t0, 1             # ++i
    blt     $t0, $a1, p_i           # while i < n
    nop

p_ret:
    jr      $ra                     # return to caller
    nop