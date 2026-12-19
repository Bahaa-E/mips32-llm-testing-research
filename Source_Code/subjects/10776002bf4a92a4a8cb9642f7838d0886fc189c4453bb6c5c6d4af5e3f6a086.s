# ------------------------------------------------------------------
# probe: sum of a read-only word array, modulo 2^32
#   in :  $a0 = base address of array (word-aligned, read-only)
#         $a1 = length (0 .. 16)
#   out:  $v0 = low 32 bits of the sum
#   clobbers: $t0, $t1, $t2, $t3  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $sp (stack untouched, stays 8-byte
#              aligned), $ra (return path intact)
# ------------------------------------------------------------------
probe:
        move    $v0, $zero            # $v0 = running sum (wraps mod 2^32)
        move    $t0, $zero            # $t0 = element index i = 0
        blez    $a1, p_probe_done     # length 0 (or invalid) -> sum stays 0
        nop                           # explicit nop after control transfer

p_probe_loop:
        sll     $t1, $t0, 2           # $t1 = 4*i  (byte offset of word i)
        addu    $t2, $a0, $t1         # $t2 = address of array[i]
        lw      $t3, 0($t2)           # $t3 = array[i]  (signed element)
        addu    $v0, $v0, $t3         # $v0 = ($v0 + $t3) mod 2^32
        addiu   $t0, $t0, 1           # i = i + 1
        blt     $t0, $a1, p_probe_loop
        nop                           # explicit nop after control transfer

p_probe_done:
        jr      $ra                   # return; $sp and $s-registers untouched
        nop                           # explicit nop after control transfer