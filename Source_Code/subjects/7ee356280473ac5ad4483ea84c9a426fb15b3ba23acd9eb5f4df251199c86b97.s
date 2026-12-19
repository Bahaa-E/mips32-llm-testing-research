# ------------------------------------------------------------------
# probe: sum of |element| over a read-only word array, mod 2^32
#   in :  $a0 = base address of word array (read-only)
#         $a1 = element count (0 .. 16)
#   out:  $v0 = low 32 bits of the sum of magnitudes
#   uses: external routine "magnitude"  ($a0 = item -> $v0 = |item|)
#   keeps: $s0-$s7, $fp, $gp, 8-byte-aligned $sp, $ra return path
# ------------------------------------------------------------------
probe:
# ---- prologue: 24-byte frame keeps $sp 8-byte aligned ----
        addiu   $sp, $sp, -24
        sw      $ra, 20($sp)         # caller return path
        sw      $s0, 16($sp)
        sw      $s1, 12($sp)
        sw      $s2, 8($sp)
        sw      $s3, 4($sp)

        move    $s0, $a0             # $s0 = array base
        move    $s1, $a1             # $s1 = length n
        li      $s2, 0               # $s2 = index i
        li      $s3, 0               # $s3 = running total (mod 2^32)

p_probe_loop:
        slt     $t0, $s2, $s1        # $t0 = (i < n)
        beq     $t0, $zero, p_probe_end
        nop                          # delay slot

        sll     $t1, $s2, 2          # byte offset = 4*i
        addu    $t1, $s0, $t1
        lw      $a0, 0($t1)          # argument: signed element

        jal     magnitude            # exactly one call per item
        nop                          # delay slot

        addu    $s3, $s3, $v0        # accumulate low 32 bits
        addiu   $s2, $s2, 1
        j       p_probe_loop
        nop                          # delay slot

p_probe_end:
        move    $v0, $s3             # result: low 32 bits of the sum

# ---- epilogue: restore state, stack and return ----
        lw      $ra, 20($sp)
        lw      $s0, 16($sp)
        lw      $s1, 12($sp)
        lw      $s2, 8($sp)
        lw      $s3, 4($sp)
        addiu   $sp, $sp, 24
        jr      $ra
        nop                          # delay slot