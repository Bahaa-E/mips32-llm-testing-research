probe:
# ------------------------------------------------------------------
# probe : sum of a[0..n-1] modulo 2^32
#   in  : $a0 = base address of the read-only word array
#         $a1 = n, with 0 <= n <= 16
#   out : $v0 = low 32 bits of the sum
#   clobbers : $v0, $t0, $t1, $t2, $t3   (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $sp, $ra
#   no stack frame is built, so $sp keeps its incoming 8-byte
#   alignment and the return path through $ra is untouched.
#   unsigned adds are used so the accumulator wraps mod 2^32
#   instead of raising an arithmetic-overflow exception.
# ------------------------------------------------------------------
        addu    $v0, $zero, $zero      # accumulator = 0
        addu    $t0, $zero, $zero      # index i = 0
        beq     $a1, $t0, p_probe_done # n == 0 -> result stays 0
        nop                           # explicit delay-slot filler

p_probe_loop:
        sll     $t1, $t0, 2            # byte offset = 4 * i
        addu    $t2, $a0, $t1          # address of a[i]
        lw      $t3, 0($t2)            # a[i] (32 bits, sign irrelevant mod 2^32)
        addu    $v0, $v0, $t3          # accumulator += a[i], wraps mod 2^32
        addiu   $t0, $t0, 1            # i = i + 1
        bne     $t0, $a1, p_probe_loop # repeat while i != n
        nop                           # explicit delay-slot filler

p_probe_done:
        jr      $ra                    # return to caller
        nop                           # explicit delay-slot filler