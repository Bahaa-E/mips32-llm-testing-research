probe:
# ------------------------------------------------------------------
# probe : smallest k >= 0 such that 2^k >= x
#   in  : $a0 = x        (1 <= x <= 0x7FFFFFFF, 32-bit word)
#   out : $v0 = k        (0 <= k <= 31, low 32 result bits)
#
# Leaf routine.  Touches only caller-saved $t0/$t1/$v0, so $s0-$s7,
# $fp, $gp and $ra are untouched, no stack frame is created (the
# caller's 8-byte-aligned $sp is therefore returned intact) and the
# return path is a plain $jr $ra.
#
# Invariant: $t0 = 2^$v0.  Loop doubles $t0 while it is still below
# $a0.  Comparison is unsigned (sltu) because 2^31 = 0x80000000 is
# "negative" if read as signed, which would spin forever.
# ------------------------------------------------------------------

        li      $v0, 0                  # k = 0
        li      $t0, 1                  # p = 2^k = 1

p_probe_test:
        sltu    $t1, $t0, $a0           # $t1 = (p < x) unsigned
        beq     $t1, $zero, p_probe_done
        nop                             # explicit filler after branch

p_probe_step:
        sll     $t0, $t0, 1             # p *= 2  (peaks at 0x80000000)
        addiu   $v0, $v0, 1             # k += 1
        j       p_probe_test
        nop                             # explicit filler after jump

p_probe_done:
        jr      $ra                     # return k in $v0
        nop                             # explicit filler after jump-register