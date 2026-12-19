probe:
# ---------------------------------------------------------------
# probe: sum of a0[0 .. a1-1] modulo 2^32
#   in :  $a0 = base address of read-only word array
#         $a1 = element count, 0 <= $a1 <= 16
#   out:  $v0 = low 32 bits of the sum
#   clobbers: $t0, $t1, $t2, $v0  (caller-saved only)
#   keeps:    $s0-$s7, $fp, $gp, $ra, $sp (8-byte aligned)
# ---------------------------------------------------------------
        addiu   $sp, $sp, -16           # 16-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 12($sp)            # save caller return path
        sw      $a1, 8($sp)             # save length (scratch copy)

        move    $t0, $a0                # $t0 = p_cur = array base
        lw      $t1, 8($sp)             # $t1 = p_n   = length
        li      $v0, 0                  # $v0 = accumulator = 0

        b       p_test                  # test first: length may be 0
        nop                             # explicit delay-slot nop

p_loop:                                 # --- loop body ---
        lw      $t2, 0($t0)             # $t2 = signed word element
        addu    $v0, $v0, $t2           # accumulate; addu wraps mod 2^32, never traps
        addiu   $t0, $t0, 4             # p_cur += 4 (word stride)
        addiu   $t1, $t1, -1            # p_n -= 1

p_test:                                 # --- loop condition ---
        bgtz    $t1, p_loop             # while (p_n > 0) repeat
        nop                             # explicit delay-slot nop

        lw      $ra, 12($sp)            # restore caller return address
        addiu   $sp, $sp, 16            # restore original 8-byte-aligned stack
        jr      $ra                     # return to caller
        nop                             # explicit delay-slot nop