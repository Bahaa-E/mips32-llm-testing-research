probe:
# -------------------------------------------------------------------------
# probe($a0 = const int *base, $a1 = unsigned n, 0 <= n <= 16)
#   returns $v0 = (sum of the n signed words) modulo 2^32
#   touches no callee-saved register ($s0-$s7, $fp, $gp stay intact)
#   keeps $sp on an 8-byte boundary and restores the caller return path
# -------------------------------------------------------------------------
        addiu   $sp, $sp, -8                # doubleword frame: $sp stays 8-byte aligned
        sw      $ra, 0($sp)                 # save caller return path

        move    $v0, $zero                  # accumulator = 0
        move    $t0, $a0                    # cursor = base
        move    $t1, $a1                    # counter = n
        blez    $t1, p_probe_epilogue       # n == 0 -> result is 0
        nop                                 # branch delay slot

        jal     p_probe_accumulate          # helper may clobber caller-saved regs
        nop                                 # branch delay slot

p_probe_epilogue:
        lw      $ra, 0($sp)                 # restore caller return path
        addiu   $sp, $sp, 8                 # restore caller's 8-byte-aligned $sp
        jr      $ra                         # back to caller
        nop                                 # branch delay slot


# -------------------------------------------------------------------------
# p_probe_accumulate
#   in : $t0 = cursor, $t1 = count (> 0), $v0 = accumulator
#   out: $v0 = running sum mod 2^32
#   clobbers: $t2 only (caller-saved, permitted)
# -------------------------------------------------------------------------
p_probe_accumulate:
        lw      $t2, 0($t0)                 # fetch element (bit pattern is what matters)
        addu    $v0, $v0, $t2               # unsigned add == low 32 bits of the sum
        addiu   $t0, $t0, 4                 # advance to next word
        addiu   $t1, $t1, -1                # one element consumed
        bnez    $t1, p_probe_accumulate     # loop while elements remain
        nop                                 # branch delay slot
        jr      $ra                         # return to probe
        nop                                 # branch delay slot