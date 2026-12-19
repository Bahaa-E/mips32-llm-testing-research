probe:
# ------------------------------------------------------------------
# probe : sum of a read-only word array, modulo 2^32
#   in : $a0 = base address of the word array (read-only)
#        $a1 = element count, 0 <= $a1 <= 16
#   out: $v0 = low 32 bits of the sum
#   clobbers: $t0-$t3 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (leaf routine, no stack use)
# ------------------------------------------------------------------

        move    $v0, $zero              # $v0 = 0 : running sum (mod 2^32)
        move    $t0, $zero              # $t0 = 0 : element index i
        beq     $a1, $zero, p_probe_ret # empty array -> sum is 0
        nop                             # explicit filler after branch

p_probe_loop:
        sll     $t1, $t0, 2             # $t1 = i * 4  (byte offset)
        addu    $t2, $a0, $t1           # $t2 = address of array[i]
        lw      $t3, 0($t2)             # $t3 = array[i] (raw 32-bit pattern)
        addu    $v0, $v0, $t3           # $v0 = $v0 + $t3, wraps mod 2^32
        addiu   $t0, $t0, 1             # i = i + 1
        bne     $t0, $a1, p_probe_loop  # more elements left?
        nop                             # explicit filler after branch

p_probe_ret:
        jr      $ra                     # return to caller
        nop                             # explicit filler after jump