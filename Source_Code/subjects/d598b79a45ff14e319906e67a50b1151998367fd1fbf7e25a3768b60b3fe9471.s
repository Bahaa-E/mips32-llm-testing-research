probe:
# ------------------------------------------------------------------
# probe(x):  $a0 = x (32-bit word)
#            $v0 = number of decimal digits of |x|   (|0| == 1 digit)
#
# Clobbers only caller-saved registers ($t0-$t4, $v0, $at).
# $s0-$s7, $fp, $gp are never written.
# $sp is kept 8-byte aligned and is restored before returning.
# ------------------------------------------------------------------
    addiu  $sp, $sp, -16          # 8-byte aligned frame
    sw     $ra, 12($sp)           # save caller return path
    move   $t0, $a0               # argument -> caller-saved register
    jal    p_abs_digits           # $t0 -> $v0
    nop                           # explicit delay-slot filler
    lw     $ra, 12($sp)           # restore caller return path
    addiu  $sp, $sp, 16           # restore 8-byte aligned stack
    jr     $ra                    # back to caller
    nop                           # explicit delay-slot filler


# ------------------------------------------------------------------
# p_abs_digits:  $t0 = x  (signed word)  ->  $v0 = decimal digit count
#                of the unsigned magnitude of x.
#                0x80000000 is treated as 2147483648 (10 digits).
# ------------------------------------------------------------------
p_abs_digits:
    sra    $t1, $t0, 31           # mask = 0xFFFFFFFF if x < 0 else 0
    xor    $t2, $t0, $t1          # conditional complement
    subu   $t2, $t2, $t1          # $t2 = |x| as unsigned magnitude
    li     $v0, 1                 # digit counter (zero contributes 1)
    li     $t3, 10                # decimal divisor
p_ad_loop:
    sltu   $t4, $t2, 10           # unsigned: value already single digit?
    bne    $t4, $zero, p_ad_done  # yes -> finished
    nop                           # explicit delay-slot filler
    divu   $t2, $t3               # unsigned divide by 10
    mflo   $t2                    # quotient back into $t2
    addiu  $v0, $v0, 1            # one more decimal position
    j      p_ad_loop              # repeat
    nop                           # explicit delay-slot filler
p_ad_done:
    jr     $ra                    # return to probe
    nop                           # explicit delay-slot filler