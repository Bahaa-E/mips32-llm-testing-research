probe:
# ------------------------------------------------------------------
# probe : maximum sum over all contiguous subarrays, empty allowed
#   in  : $a0 = base address of word array (read-only), $a1 = n (0..16)
#   out : $v0 = low 32 bits of the maximum sum (always >= 0)
#   uses: $t0-$t5 only (caller-saved); $s0-$s7, $fp, $gp, $ra untouched
#   stack: 16-byte frame, 8-byte alignment preserved
#   algorithm: Kadane scan, cur clamped at 0 so the empty subarray
#              (sum 0) is the floor of the answer
# ------------------------------------------------------------------
    addiu   $sp, $sp, -16          # frame is a multiple of 8 -> alignment kept
    sw      $ra, 12($sp)           # save caller return path

    li      $t0, 0                 # $t0 = i (loop index)
    li      $t2, 0                 # $t2 = cur (running sum, never negative)
    li      $t3, 0                 # $t3 = best (empty subarray gives 0)
    move    $t4, $a1               # $t4 = n
    move    $t5, $a0               # $t5 = base address
    beq     $t4, $zero, p_probe_done
    nop                            # n == 0 -> result is 0

p_probe_loop:
    sll     $t1, $t0, 2            # byte offset = 4 * i
    add     $t1, $t5, $t1          # address of a[i]
    lw      $t1, 0($t1)            # $t1 = a[i]   (read-only load)
    add     $t2, $t2, $t1          # cur = cur + a[i]
    bgez    $t2, p_probe_keep      # if cur < 0 the prefix is useless
    nop
    move    $t2, $zero             # cur = 0 (restart after the negative prefix)

p_probe_keep:
    blez    $t2, p_probe_next      # cur <= 0 cannot improve best (best >= 0)
    nop
    move    $t3, $t2               # best = cur

p_probe_next:
    addiu   $t0, $t0, 1            # i = i + 1
    blt     $t0, $t4, p_probe_loop # while i < n
    nop

p_probe_done:
    move    $v0, $t3               # return low 32 bits of the maximum sum
    lw      $ra, 12($sp)           # restore caller return path
    addiu   $sp, $sp, 16           # pop frame, alignment restored
    jr      $ra
    nop