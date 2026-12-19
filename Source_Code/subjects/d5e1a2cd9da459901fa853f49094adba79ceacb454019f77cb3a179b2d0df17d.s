probe:
# ------------------------------------------------------------------
# probe : maximum sum over all contiguous subarrays, empty allowed
#         (so the result is always >= 0)
#   in  : $a0 = base address of read-only word array
#         $a1 = length, 0 .. 16, elements in [-1000, 1000]
#   out : $v0 = low 32 bits of the maximum sum
#   clobbers only caller-saved temporaries $t0-$t7
#   $s0-$s7, $fp, $gp, $sp and $ra are never touched, so the
#   8-byte-aligned stack and the caller return path stay intact
#   algorithm: Kadane with restart-at-zero (empty subarray allowed)
# ------------------------------------------------------------------
        addiu   $t0, $zero, 0          # $t0 = best : best sum so far, starts 0
        addiu   $t1, $zero, 0          # $t1 = cur  : best sum ending at i, starts 0
        addiu   $t2, $zero, 0          # $t2 = i    : loop index
        beq     $a1, $zero, p_done     # length == 0 -> answer is 0
        nop

p_loop:
        sll     $t3, $t2, 2            # byte offset = 4 * i
        addu    $t4, $a0, $t3          # address of a[i]
        lw      $t5, 0($t4)            # $t5 = a[i]   (array is read-only)
        addu    $t6, $t1, $t5          # $t6 = cur + a[i]
        slti    $t7, $t6, 0            # $t7 = 1 when cur + a[i] < 0
        beq     $t7, $zero, p_keep     # extending is not worse than restarting
        nop
        addiu   $t1, $zero, 0          # cur = 0 : drop the prefix, start empty
        j       p_best
        nop

p_keep:
        addu    $t1, $t6, $zero        # cur = cur + a[i]

p_best:
        slt     $t7, $t0, $t1          # $t7 = 1 when best < cur
        beq     $t7, $zero, p_next     # keep old best
        nop
        addu    $t0, $t1, $zero        # best = cur

p_next:
        addiu   $t2, $t2, 1            # i = i + 1
        bne     $t2, $a1, p_loop       # repeat while i != length
        nop

p_done:
        addu    $v0, $t0, $zero        # return low 32 bits of best
        jr      $ra                    # back to caller, $sp unchanged
        nop