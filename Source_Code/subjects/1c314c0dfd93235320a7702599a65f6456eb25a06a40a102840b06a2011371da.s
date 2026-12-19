probe:
# ------------------------------------------------------------------
# probe: returns  sum( (i+1) * a[i] )  mod 2^32   for i = 0 .. n-1
#   in : $a0 = base address of read-only word array a[]
#        $a1 = n  (0 .. 16)
#   out: $v0 = low 32 bits of the sum
#   each item is multiplied by the supplied helper lowmul:
#        $a0 = a[i], $a1 = i+1  ->  $v0 = low word of the product
#   preserves $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned stack
# ------------------------------------------------------------------

        # ---- prologue: save return path and the $s registers used ----
        addiu   $sp, $sp, -24          # 24 bytes keeps $sp 8-byte aligned
        sw      $ra, 20($sp)           # caller return path
        sw      $s3, 16($sp)
        sw      $s2, 12($sp)
        sw      $s1, 8($sp)
        sw      $s0, 4($sp)

        move    $s0, $a0               # $s0 = array base (never written)
        move    $s1, $a1               # $s1 = element count n
        or      $s2, $zero, $zero      # $s2 = i  (zero-based index)
        or      $s3, $zero, $zero      # $s3 = running sum (mod 2^32)

        beq     $s1, $zero, p_probe_done   # n == 0 -> result 0, no calls
        nop

p_probe_loop:
        sll     $t0, $s2, 2            # byte offset = 4*i
        addu    $t0, $s0, $t0          # address of a[i]
        lw      $t1, 0($t0)            # $t1 = a[i] (signed word)
        addiu   $t2, $s2, 1            # $t2 = i+1 (one-based index)

        move    $a0, $t1               # helper argument 1: the item
        move    $a1, $t2               # helper argument 2: one-based index
        jal     lowmul                 # $v0 = low 32 bits of (i+1)*a[i]
        nop                            # delay slot

        addu    $s3, $s3, $v0          # accumulate, wrapping mod 2^32
        addiu   $s2, $s2, 1            # i++
        blt     $s2, $s1, p_probe_loop # while (i < n)
        nop

p_probe_done:
        move    $v0, $s3               # low 32 result bits

        # ---- epilogue: restore state and the 8-byte-aligned stack ----
        lw      $s0, 4($sp)
        lw      $s1, 8($sp)
        lw      $s2, 12($sp)
        lw      $s3, 16($sp)
        lw      $ra, 20($sp)
        addiu   $sp, $sp, 24
        jr      $ra                    # back to the caller
        nop