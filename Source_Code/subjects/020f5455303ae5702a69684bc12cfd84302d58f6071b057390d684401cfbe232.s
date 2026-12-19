# ---------------------------------------------------------------
# probe - test whether a signed word array is nondecreasing
#   in : $a0 = base address of read-only word array
#        $a1 = element count (0 .. 16)
#   out: $v0 = 1 if a[0] <= a[1] <= ... <= a[n-1], else 0
#   side effects: none
#     - $s0-$s7, $fp, $gp are never written
#     - $sp is never modified, so the 8-byte-aligned stack and the
#       caller's return path ($ra) are left exactly as found
#     - only caller-saved temporaries ($t0-$t4, $v0) are used
# ---------------------------------------------------------------
probe:
        li      $v0, 1                # assume "nondecreasing"
        blez    $a1, p_done           # n == 0 -> vacuously true
        nop                           # delay slot

        move    $t0, $a0              # (kept for clarity) array base
        lw      $t1, 0($t0)           # $t1 = previous element a[i]
        addiu   $t2, $t0, 4           # $t2 = &a[i+1]
        addiu   $t3, $a1, -1          # $t3 = remaining comparisons (n-1)

p_loop:
        lw      $t4, 0($t2)           # $t4 = current element a[i+1]
        blt     $t1, $t4, p_next      # prev < cur  -> still ordered
        nop                           # delay slot

        li      $v0, 0                # prev > cur  -> violation found
        j       p_done                # early exit
        nop                           # delay slot

p_next:
        move    $t1, $t4              # prev = cur
        addiu   $t2, $t2, 4           # advance to next element
        addiu   $t3, $t3, -1          # one fewer comparison
        bnez    $t3, p_loop           # repeat while comparisons remain
        nop                           # delay slot

p_done:
        jr      $ra                   # return to caller
        nop                           # delay slot