probe:
# probe($a0) -> $v0 = number of trailing zero bits of the 32-bit word.
# Returns 32 when the argument is zero.
# Only caller-saved registers are written ($t0, $t1, $a0, $v0, $ra);
# $s0-$s7, $fp and $gp are never touched, and $sp is restored to its
# original 8-byte-aligned value before returning.

    addiu $sp, $sp, -16          # 8-byte-aligned frame
    sw    $ra, 12($sp)           # save caller return path
    jal   p_probe_ctz            # $a0 in, $v0 out
    nop
    lw    $ra, 12($sp)           # restore caller return path
    addiu $sp, $sp, 16           # stack back to 8-byte alignment
    jr    $ra
    nop

p_probe_ctz:
    li    $v0, 32                # default result: no bits set
    move  $t0, $a0               # working copy of the argument
    bne   $t0, $zero, p_probe_scan
    nop
    jr    $ra                    # argument was zero -> 32
    nop

p_probe_scan:
    li    $v0, 0                 # bit index counter
p_probe_loop:
    andi  $t1, $t0, 1            # isolate the lowest bit
    bne   $t1, $zero, p_probe_hit
    nop
    srli  $t0, $t0, 1            # shift candidate bit downward
    addiu $v0, $v0, 1
    b     p_probe_loop
    nop

p_probe_hit:
    jr    $ra                    # $v0 already holds the count
    nop