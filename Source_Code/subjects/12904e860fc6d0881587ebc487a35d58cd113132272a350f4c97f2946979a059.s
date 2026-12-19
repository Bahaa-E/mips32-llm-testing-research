# ------------------------------------------------------------------
# probe: unsigned (low-32) absolute difference of two signed words
#   in : $a0 = x (signed 32-bit), $a1 = y (signed 32-bit)
#   out: $v0 = |x - y| as an unsigned 32-bit word (low 32 result bits)
#   clobbers caller-saved only ($a0,$a1,$v0); $s0-$s7 and $gp untouched
#   $fp and $ra are saved/restored; $sp stays 8-byte aligned
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16         # frame; keeps $sp 8-byte aligned
        sw      $ra, 12($sp)          # save caller return path
        sw      $fp, 8($sp)           # save incoming frame pointer
        move    $fp, $sp              # establish frame pointer

        subu    $v0, $a0, $a1         # d = x - y (wrapping, low 32 bits)
        bltz    $v0, p_negate         # signed sign test on d
        nop                           # delay slot filler

p_done:
        lw      $fp, 8($sp)           # restore frame pointer
        lw      $ra, 12($sp)          # restore return address
        addiu   $sp, $sp, 16          # drop frame, alignment restored
        jr      $ra                   # return to caller
        nop                           # delay slot filler

p_negate:
        subu    $v0, $zero, $v0       # d = 0 - d  (two's complement magnitude)
        j       p_done                # join common epilogue
        nop                           # delay slot filler
# ------------------------------------------------------------------