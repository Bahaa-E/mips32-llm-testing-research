# ------------------------------------------------------------------
# probe : decimal digit count of abs(x), x is the 32-bit word in $a0
#         zero counts as one digit.  Result (low 32 bits) in $v0.
# Clobbers only caller-saved $t0, $t1 (plus $v0).
# $s0-$s7, $fp, $gp, $ra and $sp are never touched, so the
# 8-byte-aligned stack and the caller return path are preserved.
# ------------------------------------------------------------------
probe:
        bgez    $a0, p_pos          # x >= 0 ?
        nop
        sub     $t0, $zero, $a0     # x < 0 : magnitude = -x
                                    # (0x80000000 stays 0x80000000 = 2147483648u)
        j       p_scan
        nop
p_pos:
        move    $t0, $a0            # x >= 0 : magnitude = x (0 -> 0)
p_scan:
        li      $v0, 1              # at least one digit (covers x == 0)
        li      $t1, 10             # decimal divisor
p_loop:
        bltu    $t0, $t1, p_out     # unsigned: value < 10 -> last digit done
        nop
        divu    $t0, $t1            # unsigned quotient (never divides by 0)
        mflo    $t0                 # value /= 10
        addiu   $v0, $v0, 1         # one more decimal digit
        j       p_loop
        nop
p_out:
        jr      $ra                 # return to caller
        nop