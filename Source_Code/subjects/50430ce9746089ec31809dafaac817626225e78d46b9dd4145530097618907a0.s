probe:
# ------------------------------------------------------------------
# probe: count the number of distinct signed words in arr[0..n-1]
#   in :  $a0 = base address of the word array (read only)
#         $a1 = n, 0 <= n <= 16
#   out:  $v0 = low 32 bits of the distinct-value count
#   side effects: none.  Only caller-saved temporaries ($t0-$t8) and
#         $v0 are used, so $s0-$s7, $fp, $gp and $sp are never
#         touched and the stack stays 8-byte aligned.  $ra is only
#         branched through, never modified.
#   cost : O(n^2) word compares, n <= 16, no data writes.
# ------------------------------------------------------------------
    addi    $v0, $zero, 0          # distinct = 0
    addi    $t0, $zero, 0          # i = 0
    beq     $a1, $zero, p_done     # n == 0 -> answer is 0
    nop

p_outer:                           # for each index i
    sll     $t1, $t0, 2            # byte offset = 4*i
    add     $t2, $a0, $t1          # address of arr[i]
    lw      $t3, 0($t2)            # v = arr[i]
    beq     $t0, $zero, p_count    # i == 0 -> first element is new
    nop

    addi    $t4, $zero, 0          # j = 0

p_inner:                           # scan arr[0..i-1] for a copy of v
    sll     $t5, $t4, 2            # byte offset = 4*j
    add     $t6, $a0, $t5          # address of arr[j]
    lw      $t7, 0($t6)            # w = arr[j]
    beq     $t7, $t3, p_next       # v already seen -> not distinct
    nop
    addi    $t4, $t4, 1            # j++
    slt     $t8, $t4, $t0          # j < i ?
    bne     $t8, $zero, p_inner    # keep scanning
    nop

p_count:                           # v is new to the prefix
    addi    $v0, $v0, 1            # distinct++

p_next:
    addi    $t0, $t0, 1            # i++
    slt     $t8, $t0, $a1          # i < n ?
    bne     $t8, $zero, p_outer    # next element
    nop

p_done:
    jr      $ra                    # return to caller
    nop