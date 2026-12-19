probe:
# ------------------------------------------------------------------
# probe : $v0 = ( a0[0] + a0[1] + ... + a0[$a1-1] ) mod 2^32
#
#   $a0 = base address of the read-only word array
#   $a1 = element count, 0 <= $a1 <= 16
#
# Clobbers only caller-saved registers ($t0, $a0, $a1).
# $s0-$s7, $fp, $gp are never written, $sp is never moved,
# so the 8-byte-aligned stack and the caller return path
# ($ra) are preserved exactly as received.
# Every control transfer is followed by an explicit nop, so the
# routine behaves identically with or without delay slots.
# ------------------------------------------------------------------

        add     $v0, $zero, $zero             # running sum = 0
        beq     $a1, $zero, p_ret             # length 0 -> result 0
        nop                                   # delay-slot filler

p_loop:
        lw      $t0, 0($a0)                   # fetch element (signed word)
        add     $v0, $v0, $t0                 # accumulate; wraps mod 2^32
        addiu   $a0, $a0, 4                   # advance to next word
        addiu   $a1, $a1, -1                  # one fewer element left
        bne     $a1, $zero, p_loop            # more elements?
        nop                                   # delay-slot filler

p_ret:
        jr      $ra                           # back to caller
        nop                                   # delay-slot filler