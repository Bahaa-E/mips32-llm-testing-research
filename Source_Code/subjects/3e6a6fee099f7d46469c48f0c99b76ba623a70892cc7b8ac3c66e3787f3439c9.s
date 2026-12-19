# =====================================================================
# probe -- alternating digit sum of |x|
#
#   in :  $a0 = x                (32-bit word, signed)
#   out:  $v0 = low 32 bits of the alternating digit sum
#
#   The magnitude of x is read from the units digit upward.
#   The units digit enters with a PLUS sign, the tens digit with a
#   MINUS sign, the hundreds with PLUS, and so on, alternating.
#   Example: x = 1234  ->  +4 -3 +2 -1 = 2
#            x = -507  ->  +7 -0 +5    = 12
#            x = 0     ->  0
#
#   Preserved : $s0-$s7, $fp, $gp, $sp, $ra
#   Clobbered : $t0-$t9  (all caller-saved)
#   Frame     : 16 bytes, keeps the stack on an 8-byte boundary
# =====================================================================
probe:
        addiu   $sp, $sp, -16          # 8-byte aligned local frame
        sw      $ra, 12($sp)           # save caller return path
        sw      $fp,  8($sp)           # save frame pointer (kept intact)

        # ---- $t0 = |x|, viewed as an unsigned magnitude -------------
        #      mask = 0 when x >= 0, mask = -1 when x < 0
        #      (x ^ mask) - mask  ==  |x|
        #      (0x80000000 maps to the unsigned value 2147483648,
        #       which divu below handles correctly)
        sra     $t1, $a0, 31           # sign mask
        xor     $t0, $a0, $t1
        subu    $t0, $t0, $t1          # $t0 = magnitude

        li      $t2, 10                # decimal divisor
        li      $t8, -1                # sign-flip mask (0 <-> -1)
        li      $t3, 0                 # running alternating sum
        li      $t4, 0                 # 0 = add digit, -1 = subtract digit

p_probe_loop:
        divu    $t0, $t2               # unsigned divide magnitude by 10
        mflo    $t5                    # quotient  -> next magnitude
        mfhi    $t6                    # remainder -> current digit

        # signed contribution = (digit ^ mask) - mask
        #   mask =  0 :  digit - 0        = +digit
        #   mask = -1 :  ~digit + 1       = -digit
        xor     $t9, $t6, $t4
        addu    $t3, $t3, $t9
        subu    $t3, $t3, $t4

        xor     $t4, $t4, $t8          # flip the sign for the next digit
        move    $t0, $t5               # magnitude /= 10
        bne     $t0, $zero, p_probe_loop
        nop                            # branch delay slot

        move    $v0, $t3               # low 32 result bits

        lw      $fp,  8($sp)           # restore frame pointer
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # restore 8-byte aligned stack
        jr      $ra
        nop                            # branch delay slot