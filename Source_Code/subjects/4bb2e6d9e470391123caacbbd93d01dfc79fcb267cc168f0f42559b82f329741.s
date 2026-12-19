probe:
# ------------------------------------------------------------------
# probe(x, lo, hi) -> clamp(x, lo, hi)   (signed 32-bit words)
#   in : $a0 = x , $a1 = lo , $a2 = hi      (lo <= hi, signed order)
#   out: $v0 = low 32 bits of the clamped value
#   uses only caller-saved temps plus $s0 (saved/restored below)
#   no I/O, no syscalls, no static data, no coprocessor state
# ------------------------------------------------------------------

        addiu   $sp, $sp, -16        # 16-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 12($sp)         # save caller return path
        sw      $s0,  8($sp)         # save the only $s register touched

        move    $v0, $a0             # $v0 = x  (default candidate result)

        slt     $s0, $v0, $a1        # $s0 = (x < lo) ? 1 : 0   signed compare
        beq     $s0, $zero, p_check_hi
        nop                          # explicit delay-slot filler after branch

        move    $v0, $a1             # x < lo  ->  result = lo
        j       p_restore
        nop                          # explicit delay-slot filler after jump

p_check_hi:
        slt     $s0, $a2, $v0        # $s0 = (hi < x) ? 1 : 0   signed compare
        beq     $s0, $zero, p_restore
        nop                          # explicit delay-slot filler after branch

        move    $v0, $a2             # x > hi  ->  result = hi
        # lo <= x <= hi : $v0 already holds x

p_restore:
        lw      $s0,  8($sp)         # restore $s0
        lw      $ra, 12($sp)         # restore caller return path
        addiu   $sp, $sp, 16         # restore 8-byte-aligned stack pointer
        jr      $ra                  # return to caller
        nop                          # explicit delay-slot filler after jump