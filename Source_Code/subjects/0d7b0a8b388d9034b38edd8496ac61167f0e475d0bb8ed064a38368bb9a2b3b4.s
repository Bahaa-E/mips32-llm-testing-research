# ------------------------------------------------------------------
# probe: signed median of three 32-bit words
#   in :  $a0 = x , $a1 = y , $a2 = z
#   out:  $v0 = median(x, y, z)   (low 32 result bits)
#
# Method: the exact integer identity
#             median = x + y + z - min - max
#   holds over the integers, so it also holds modulo 2^32; therefore
#   the 32-bit wrap-around sums/subtractions give the correct low
#   32 bits of the median.  min/max are found with signed (slt) tests.
#
# Clobbers only caller-saved $t0-$t3 and $v0-$v1.
# $s0-$s7, $fp, $gp, $ra and $sp (already 8-byte aligned) are untouched.
# ------------------------------------------------------------------
probe:
        move    $v0, $a0                 # $v0 = running minimum
        move    $t0, $a0                 # $t0 = running maximum
        move    $t1, $a1                 # $t1 = second sample
        move    $t2, $a2                 # $t2 = third sample

        # ---- fold sample $t1 into (min, max) ----
        slt     $t3, $t1, $v0            # $t1 < min ?
        beq     $t3, $zero, p_1_not_min
        nop
        move    $v0, $t1                 # new minimum
p_1_not_min:
        slt     $t3, $t0, $t1            # max < $t1 ?
        beq     $t3, $zero, p_1_not_max
        nop
        move    $t0, $t1                 # new maximum
p_1_not_max:

        # ---- fold sample $t2 into (min, max) ----
        slt     $t3, $t2, $v0            # $t2 < min ?
        beq     $t3, $zero, p_2_not_min
        nop
        move    $v0, $t2                 # new minimum
p_2_not_min:
        slt     $t3, $t0, $t2            # max < $t2 ?
        beq     $t3, $zero, p_2_not_max
        nop
        move    $t0, $t2                 # new maximum
p_2_not_max:

        # ---- median = (x + y + z) - min - max  (mod 2^32) ----
        addu    $v1, $a0, $a1            # wrap-safe partial sum
        addu    $v1, $v1, $a2            # wrap-safe total sum
        subu    $v1, $v1, $v0            # drop the minimum
        subu    $v0, $v1, $t0            # drop the maximum -> median

        jr      $ra                      # return to caller
        nop                              # branch delay slot filler