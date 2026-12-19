# ------------------------------------------------------------------
# probe : clamp $a0 (x) into the inclusive signed range [$a1,$a2]
#         with the invariant lo <= hi.  Result (low 32 bits) -> $v0
#
# Register policy:
#   $a0,$a1,$a2  in   : x, lo, hi (32-bit words, signed compare)
#   $v0          out  : clamped value
#   $t0,$t1      used as scratch (caller-saved, free to clobber)
#   $ra          used only for the return path, never modified
#   $sp          never modified, so the 8-byte alignment of the
#                caller's frame is left exactly as it was found
#   $s0-$s7,$fp,$gp untouched
#
# No I/O, no syscalls, no static data, no coprocessor, no main.
# Every branch/jump is followed by an explicit nop (delay slot).
# ------------------------------------------------------------------
probe:
        move    $v0, $a0              # start from x
        slt     $t0, $a1, $v0         # $t0 = (lo < x) ? x is above low edge
        beq     $t0, $zero, p_low     # x <= lo  -> clamp to lo
        nop
        slt     $t1, $v0, $a2         # $t1 = (x < hi) ? x is inside the band
        bne     $t1, $zero, p_done    # lo < x < hi -> keep x unchanged
        nop
        move    $v0, $a2              # x >= hi -> clamp to hi
        j       p_done                # (x == hi would give the same value)
        nop
p_low:
        move    $v0, $a1              # x <= lo -> clamp to lo
p_done:
        jr      $ra                   # caller return path, $ra unmodified
        nop