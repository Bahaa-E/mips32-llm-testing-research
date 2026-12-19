probe:
# Count distinct signed 32-bit values in arr[0..$a1-1] (base $a0).
# O(n^2) scan, n <= 16, so no stack frame is needed at all:
# $sp stays untouched (8-byte alignment preserved) and $ra is
# returned through, so the caller's return path is intact.
# Only $v0 and caller-saved $t0-$t5 are written; $a0/$a1 are read
# only; $s0-$s7, $fp, $gp are never touched.

    li      $v0, 0                  # distinct = 0
    blez    $a1, p_probe_ret        # length 0 (or bad) -> 0 distinct
    nop                             # delay slot

    move    $t0, $a0                # $t0 = &arr[i]
    li      $t1, 0                  # $t1 = i

p_probe_outer:
    lw      $t2, 0($t0)             # $t2 = x = arr[i]
    move    $t3, $a0                # $t3 = &arr[j]
    li      $t4, 0                  # $t4 = j

p_probe_inner:                      # scan j = 0 .. i-1 for a duplicate
    lw      $t5, 0($t3)             # $t5 = arr[j]
    beq     $t5, $t2, p_probe_seen  # equal -> x already counted
    nop                             # delay slot
    addi    $t3, $t3, 4             # advance pointer
    addi    $t4, $t4, 1             # j++
    blt     $t4, $t1, p_probe_inner # while j < i
    nop                             # delay slot

    addi    $v0, $v0, 1             # no duplicate: distinct++

p_probe_seen:
    addi    $t0, $t0, 4             # advance outer pointer
    addi    $t1, $t1, 1             # i++
    blt     $t1, $a1, p_probe_outer # while i < length
    nop                             # delay slot

p_probe_ret:
    jr      $ra                     # return low 32 bits of count in $v0
    nop                             # delay slot