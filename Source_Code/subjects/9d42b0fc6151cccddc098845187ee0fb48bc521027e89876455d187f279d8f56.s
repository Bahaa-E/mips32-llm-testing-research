probe:
# ---------------------------------------------------------------
# probe: count distinct signed words in arr[0..n-1]
#   in :  $a0 = base address of word array (read only)
#         $a1 = length n, 0 <= n <= 16
#   out:  $v0 = number of distinct values (low 32 bits)
#   uses only caller-saved temporaries; $s0-$s7, $fp, $gp, $ra,
#   $sp and the return path are never modified.
# ---------------------------------------------------------------
    li    $v0, 0                    # count = 0
    blez  $a1, p_ret                # n == 0 (or invalid) -> 0
    nop

    li    $t0, 0                    # $t0 = i  (outer index)

p_outer:
    sll   $t5, $t0, 2               # byte offset of arr[i]
    add   $t5, $a0, $t5
    lw    $t2, 0($t5)               # $t2 = arr[i]  (pivot value)

    addi  $t1, $t0, 1               # $t1 = j = i + 1
    li    $t4, 0                    # $t4 = 0 -> no equal element yet

p_inner:
    bge   $t1, $a1, p_inner_end     # j >= n -> scan finished
    nop
    sll   $t6, $t1, 2               # byte offset of arr[j]
    add   $t6, $a0, $t6
    lw    $t3, 0($t6)               # $t3 = arr[j]
    beq   $t3, $t2, p_dup           # duplicate found -> stop scanning
    nop
    addi  $t1, $t1, 1               # j++
    j     p_inner
    nop

p_dup:
    li    $t4, 1                    # mark: arr[i] already seen

p_inner_end:
    beqz  $t4, p_count              # unique so far -> bump counter
    nop

p_next:
    addi  $t0, $t0, 1               # i++
    blt   $t0, $a1, p_outer         # more elements -> next outer step
    nop
    j     p_ret
    nop

p_count:
    addi  $v0, $v0, 1               # distinct count++
    j     p_next
    nop

p_ret:
    jr    $ra                       # $ra untouched, stack untouched
    nop