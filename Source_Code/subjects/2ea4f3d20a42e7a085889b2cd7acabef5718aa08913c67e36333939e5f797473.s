probe:
# ------------------------------------------------------------------
# probe(x):  $a0 = x (32-bit word)   ->   $v0 = sign-extended low 12 bits of x
#
#   result = (x & 0x00000FFF) with bit 11 replicated into bits [31:12]
#
# Preserved: $s0-$s7, $fp, $gp (never written), $sp (frame removed before
#            return, so the caller's 8-byte-aligned stack is restored),
#            and the caller return path ($ra saved in the frame).
# Clobbered: $v0, $t0-$t9, $a0-$a3 (caller-saved only).
# ------------------------------------------------------------------
    addiu  $sp, $sp, -8          # entry $sp is 8-byte aligned -> frame stays aligned
    sw     $ra, 0($sp)           # save caller return path
    jal    p_signext12           # helper may freely use caller-saved registers
    nop                          # explicit nop after control transfer (jal)
    lw     $ra, 0($sp)           # restore caller return path
    addiu  $sp, $sp, 8           # restore 8-byte-aligned stack
    jr     $ra                   # return to caller
    nop                          # explicit nop after control transfer (jr)

p_signext12:
# helper: $a0 = x  ->  $v0 = sign-extended low 12 bits of x
    sll    $v0, $a0, 20          # bring bit 11 of x into bit 31 (the sign slot)
    sra    $v0, $v0, 20          # arithmetic shift right: sign-fills bits [31:12]
    jr     $ra                   # low 32 result bits already in $v0
    nop                          # explicit nop after control transfer (jr)