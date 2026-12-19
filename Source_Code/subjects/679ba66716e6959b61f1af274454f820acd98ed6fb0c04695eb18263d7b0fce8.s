probe:
# ---------------------------------------------------------------
# probe: count strict rises between adjacent elements
#   in : $a0 = base address of word array (read-only)
#        $a1 = length, 0..16
#   out: $v0 = low 32 bits of the number of indices i with a[i+1] > a[i]
#   uses only caller-saved registers ($v0, $t0-$t6);
#   $s0-$s7, $fp, $gp, $sp and $ra are never modified.
# ---------------------------------------------------------------
        li      $v0, 0                  # result = 0
        blez    $a1, p_probe_ret        # length 0 or 1 -> no adjacent pairs
        nop                             # explicit nop after control transfer

        sll     $t0, $a1, 2             # $t0 = 4 * length (byte span)
        add     $t4, $a0, $t0           # $t4 = one past the last element
        lw      $t2, 0($a0)             # $t2 = previous element = a[0]
        addi    $t3, $a0, 4             # $t3 = address of a[1]

p_probe_loop:
        lw      $t5, 0($t3)             # $t5 = current element
        slt     $t6, $t2, $t5           # $t6 = 1 iff current > previous (signed)
        add     $v0, $v0, $t6           # accumulate strict rises
        move    $t2, $t5                # previous = current
        addi    $t3, $t3, 4             # advance one word
        bne     $t3, $t4, p_probe_loop  # continue until end pointer reached
        nop                             # explicit nop after control transfer

p_probe_ret:
        jr      $ra                     # return through saved link register
        nop                             # explicit nop after control transfer