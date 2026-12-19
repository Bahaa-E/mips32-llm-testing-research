probe:
# ------------------------------------------------------------------
# probe: sum of a read-only word array, reduced modulo 2^32
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum
#   clobbers: $t0, $t1, $t2  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, $sp (stack never touched,
#              so its 8-byte alignment is left exactly as received)
# ------------------------------------------------------------------
        li      $v0, 0                  # accumulator = 0 (pseudo-instruction)
        blez    $a1, p_probe_ret        # count 0 (or non-positive) -> sum 0
        nop                             # explicit delay-slot filler

        li      $t0, 0                  # $t0 = loop index i = 0

p_probe_loop:
        sll     $t1, $t0, 2             # $t1 = 4*i  (word -> byte offset)
        addu    $t1, $a0, $t1           # $t1 = address of element i
        lw      $t2, 0($t1)             # $t2 = array[i]  (read-only load)
        addu    $v0, $v0, $t2           # $v0 = $v0 + $t2, wraps mod 2^32
        addiu   $t0, $t0, 1             # i = i + 1
        bne     $t0, $a1, p_probe_loop  # more elements?
        nop                             # explicit delay-slot filler

p_probe_ret:
        jr      $ra                     # return to caller via saved link
        nop                             # explicit delay-slot filler