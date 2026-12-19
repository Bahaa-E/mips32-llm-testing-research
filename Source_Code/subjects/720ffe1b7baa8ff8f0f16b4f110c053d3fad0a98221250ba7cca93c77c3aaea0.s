# -----------------------------------------------------------------------
# probe : clamp x into the inclusive range [lo, hi]
#
#   $a0 = x    (32-bit word, signed interpretation)
#   $a1 = lo   (32-bit word)
#   $a2 = hi   (32-bit word)      precondition: lo <= hi (signed)
#
#   returns $v0 = low 32 bits of  lo <= x <= hi ? x : (x < lo ? lo : hi)
#
#   Clobbers only caller-saved registers ($a0-$a3, $t0-$t9, $v0-$v1).
#   $s0-$s7, $fp, $gp are saved/restored around the frame, $sp is left
#   exactly as it was found (8-byte aligned), and $ra is stored in the
#   frame and reloaded before returning, so the caller's return path is
#   intact.  Leaf routine: no jal, no syscalls, no I/O, no static data.
# -----------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16          # 16-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 12($sp)           # save caller return path
        sw      $s0,  8($sp)           # save the one callee-saved reg we borrow

        move    $s0, $a0               # $s0 = x  (working copy)

        blt     $s0, $a1, p_.below     # signed: x <  lo ?
        nop                            #   delay slot filler
        bgt     $s0, $a2, p_.above     # signed: x >  hi ?
        nop                            #   delay slot filler

        # lo <= x <= hi : x is already the answer
        move    $v0, $s0
        j       p_.epilogue
        nop                            #   delay slot filler

p_.below:
        move    $v0, $a1               # clamp up to lo
        j       p_.epilogue
        nop                            #   delay slot filler

p_.above:
        move    $v0, $a2               # clamp down to hi
        j       p_.epilogue
        nop                            #   delay slot filler

p_.epilogue:
        lw      $s0,  8($sp)           # restore callee-saved register
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # pop frame, $sp back to entry value
        jr      $ra                    # tail back to caller
        nop                            #   delay slot filler