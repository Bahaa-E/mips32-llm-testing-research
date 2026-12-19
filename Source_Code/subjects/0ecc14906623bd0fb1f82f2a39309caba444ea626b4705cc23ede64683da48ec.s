probe:
# -------------------------------------------------------------------------
# probe : sum of magnitudes of a read-only word array, modulo 2^32
#
#   $a0 = base address of the word array (read-only, never written)
#   $a1 = element count, 0 .. 16
#   $a2 = address of the supplied magnitude helper
#         helper contract: item word in $a0 -> unsigned magnitude in $v0
#
#   returns: $v0 = low 32 bits of the sum of the magnitudes
#
#   preserves : $s0-$s7, $fp, $gp, caller $ra, caller $sp (8-byte aligned)
#   clobbers  : $a0-$a3, $v0-$v1, $t0-$t9 (caller-saved, helper may too)
# -------------------------------------------------------------------------
        addiu   $sp, $sp, -24          # 8-byte aligned frame (24 % 8 == 0)
        sw      $ra,  20($sp)          # keep the caller return path
        sw      $s0,  16($sp)          # p_cur  : array cursor
        sw      $s1,  12($sp)          # p_left : items remaining
        sw      $s2,   8($sp)          # p_sum  : running total
        sw      $s3,   4($sp)          # p_fn   : magnitude helper address

        move    $s0, $a0               # cursor = base
        move    $s1, $a1               # counter = length (0..16)
        move    $s2, $zero             # total = 0
        move    $s3, $a2               # helper = supplied magnitude routine

p_loop:
        beq     $s1, $zero, p_done     # length 0 or all items consumed
        nop
        lw      $a0, 0($s0)            # fetch one signed element (read only)
        addiu   $s0, $s0, 4            # advance cursor by one word
        addiu   $s1, $s1, -1           # one item consumed
        jalr    $s3                    # exactly one call per item
        nop                            # explicit delay-slot nop
        addu    $s2, $s2, $v0          # accumulate unsigned magnitude, mod 2^32
        b       p_loop                 # next item
        nop                            # explicit delay-slot nop

p_done:
        move    $v0, $s2               # low 32 result bits

        lw      $s3,   4($sp)          # restore callee-saved state
        lw      $s2,   8($sp)
        lw      $s1,  12($sp)
        lw      $s0,  16($sp)
        lw      $ra,  20($sp)          # restore caller return path
        addiu   $sp, $sp, 24           # stack back to 8-byte alignment
        jr      $ra
        nop                            # explicit delay-slot nop