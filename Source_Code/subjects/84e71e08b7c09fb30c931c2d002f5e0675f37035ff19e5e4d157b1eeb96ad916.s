probe:
    # Maximum sum over contiguous subarrays, empty subarray allowed (result >= 0).
    # Kadane scan: running = max(0, running + A[i]); best = max(best, running).
    #
    # Register contract: only caller-saved temporaries ($t0-$t5) are used and no
    # nested call is made, so $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp
    # are untouched by construction; the return path is a plain jr $ra.
    #
    # Entry: $a0 = base address of read-only word array, $a1 = length (0..16)
    # Exit : $v0 = low 32 bits of the maximum subarray sum (0 when length is 0)

    move    $t0, $a0                    # $t0 = cursor over A
    li      $t1, 0                      # $t1 = best   (empty allowed -> starts at 0)
    li      $t2, 0                      # $t2 = running (best sum ending here, >= 0)
    li      $t3, 0                      # $t3 = i
    beq     $t3, $a1, p_probe_done      # length 0 -> answer is 0
    nop

p_probe_loop:
    lw      $t4, 0($t0)                 # $t4 = A[i]
    add     $t5, $t2, $t4               # $t5 = running + A[i]
    bltz    $t5, p_probe_reset          # negative -> discard the prefix
    nop
    move    $t2, $t5                    # running = running + A[i]
    j       p_probe_best
    nop

p_probe_reset:
    li      $t2, 0                      # running = 0 (start a fresh empty prefix)

p_probe_best:
    bgt     $t2, $t1, p_probe_next      # if running > best, keep best
    nop
    move    $t1, $t2                    # best = running

p_probe_next:
    addi    $t0, $t0, 4                 # advance word pointer
    addi    $t3, $t3, 1                 # advance index
    blt     $t3, $a1, p_probe_loop      # loop while i < length
    nop

p_probe_done:
    move    $v0, $t1                    # return low 32 result bits
    jr      $ra                         # back to caller
    nop