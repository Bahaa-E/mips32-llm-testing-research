probe:
# ------------------------------------------------------------------
# probe(x)  ->  smallest k >= 0 with 2^k >= x
#
# in   : $a0 = x          (1 <= x <= 0x7FFFFFFF, 32-bit word)
# out  : $v0 = k          (low 32 result bits)
#
# Clobbers only caller-saved $t0, $t1, $t2.
# $s0-$s7, $fp, $gp, $ra and $sp are never written, so the
# 8-byte-aligned stack and the caller's return path stay intact
# (no frame is needed, therefore no frame is created).
#
# Loop bound: x <= 0x7FFFFFFF < 2^31, so the unsigned test
# (2^k < x) is false no later than k = 31 -> at most 31 trips.
# ------------------------------------------------------------------

        li      $t1, 0                  # $t1 = k = 0
        li      $t2, 1                  # $t2 = p = 2^k = 1

p_probe_loop:
        sltu    $t0, $t2, $a0           # $t0 = (2^k < x) ? 1 : 0  (unsigned)
        beq     $t0, $zero, p_probe_done
        nop                             # delay slot after beq

        addiu   $t1, $t1, 1             # k = k + 1
        sll     $t2, $t2, 1             # p = 2^(k+1)
        j       p_probe_loop
        nop                             # delay slot after j

p_probe_done:
        move    $v0, $t1                # return k in $v0
        jr      $ra
        nop                             # delay slot after jr