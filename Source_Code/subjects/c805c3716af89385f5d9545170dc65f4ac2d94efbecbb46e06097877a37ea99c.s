probe:
# ------------------------------------------------------------------
# probe:  $a0 = base address of read-only word array
#         $a1 = element count (0 .. 16)
# returns $v0 = (sum of all signed elements) mod 2^32  (low 32 bits)
#
# Clobbers only caller-saved $t0-$t2 (plus $v0).
# $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are untouched,
# so the caller's stack frame and return path are left intact.
# ------------------------------------------------------------------

        addu    $v0, $zero, $zero             # accumulator = 0 (no overflow trap)
        beq     $a1, $zero, p_probe_done      # length 0 -> result 0
        nop                                   # delay-slot filler

        addu    $t0, $a0, $zero               # $t0 = cursor p = base
        addu    $t1, $a1, $zero               # $t1 = counter n = length

p_probe_loop:
        lw      $t2, 0($t0)                   # load element (bit pattern kept as-is)
        addu    $v0, $v0, $t2                 # addu: wraps naturally mod 2^32
        addiu   $t0, $t0, 4                   # advance to next word
        addiu   $t1, $t1, -1                  # n = n - 1
        bne     $t1, $zero, p_probe_loop      # repeat while n != 0
        nop                                   # delay-slot filler

p_probe_done:
        jr      $ra                           # return to caller
        nop                                   # delay-slot filler