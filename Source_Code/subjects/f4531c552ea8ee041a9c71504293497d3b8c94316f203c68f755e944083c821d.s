# =====================================================================
# probe -- count the number of distinct values in a word array
#
#   in :  $a0 = base address of the (read-only) word array
#         $a1 = element count, 0 <= $a1 <= 16
#   out:  $v0 = number of distinct values (low 32 result bits)
#
#   Register policy:
#       only caller-saved registers are used ($a0-$a3, $t0-$t9, $v0-$v1)
#       $s0-$s7, $fp, $gp, $sp and $ra are never written
#       no stack frame is needed, therefore the caller's 8-byte
#       aligned stack pointer is preserved automatically and the
#       return path through $ra is left intact
#
#   Algorithm: O(n^2) scan, n <= 16, so no scratch memory is required.
#   Element i is counted only when no earlier element equals it.
# =====================================================================
probe:
        li      $v0, 0                          # distinct = 0
        blez    $a1, p_probe_ret                # length 0 -> 0 distinct
        nop

        li      $t0, 0                          # i = 0

p_probe_outer:
        sll     $t1, $t0, 2                     # byte offset of arr[i]
        add     $t2, $a0, $t1
        lw      $t3, 0($t2)                     # x = arr[i]

        li      $t4, 0                          # j = 0
        li      $v1, 0                          # duplicate flag = 0

p_probe_inner:
        beq     $t4, $t0, p_probe_inner_done    # j reached i: all checked
        nop
        sll     $t5, $t4, 2                     # byte offset of arr[j]
        add     $t6, $a0, $t5
        lw      $t7, 0($t6)                     # y = arr[j]
        beq     $t7, $t3, p_probe_dup           # y == x -> duplicate
        nop
        addi    $t4, $t4, 1                     # j++
        j       p_probe_inner
        nop

p_probe_dup:
        li      $v1, 1                          # mark arr[i] as duplicate

p_probe_inner_done:
        beq     $v1, $zero, p_probe_unique      # skip when duplicate
        nop
        addi    $v0, $v0, 1                     # first occurrence: count it
p_probe_unique:
        addi    $t0, $t0, 1                     # i++
        blt     $t0, $a1, p_probe_outer         # loop while i < length
        nop

p_probe_ret:
        jr      $ra                             # $sp, $s*, $fp, $gp untouched
        nop