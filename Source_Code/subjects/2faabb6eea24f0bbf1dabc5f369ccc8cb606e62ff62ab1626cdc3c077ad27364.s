probe:
# ------------------------------------------------------------------
# probe(x = $a0, lo = $a1, hi = $a2)  ->  $v0 = clamp(x, lo, hi)
#
# Signed 32-bit clamp, inclusive bounds, precondition lo <= hi.
# Only caller-saved registers are disturbed ($t0, $t1, $v0);
# $s0-$s7, $fp and $gp are never written, so they are preserved.
# The frame is 8 bytes, therefore $sp keeps its 8-byte alignment,
# and $ra is stored/restored so the caller return path is intact.
# No I/O, no syscalls, no static data, no coprocessor usage.
# ------------------------------------------------------------------

    addiu   $sp, $sp, -8             # 8-byte aligned frame
    sw      $ra, 4($sp)              # save caller return path

    move    $v0, $a0                 # default result: x already in range
    slt     $t0, $a0, $a1            # $t0 = 1 if (x < lo), signed
    beq     $t0, $zero, p_probe_hi
    nop                              # delay-slot nop after branch

    move    $v0, $a1                 # x < lo  ->  clamp to lo
    j       p_probe_ret
    nop                              # delay-slot nop after jump

p_probe_hi:
    slt     $t1, $a2, $a0            # $t1 = 1 if (hi < x), signed
    beq     $t1, $zero, p_probe_ret
    nop                              # delay-slot nop after branch

    move    $v0, $a2                 # x > hi  ->  clamp to hi

p_probe_ret:
    lw      $ra, 4($sp)              # restore caller return path
    addiu   $sp, $sp, 8              # pop frame, alignment restored
    jr      $ra
    nop                              # delay-slot nop after jump