probe:
# ---------------------------------------------------------------------------
# probe -- 32-bit rotate-left of a word by a variable count
#
#   in :  $a0 = x    (32-bit word to be rotated)
#         $a1 = k    (rotation count, 0 <= k <= 31)
#   out:  $v0 = ((x << k) | (x >> (32 - k)))   -- low 32 result bits
#
#   Clobbers only caller-saved temporaries ($t0-$t2) plus the return
#   register $v0.  $s0-$s7, $fp, $gp, $ra and $sp are never written, so
#   the 8-byte-aligned stack pointer and the caller's return path are
#   preserved without needing a frame.
#
#   No syscalls, no I/O, no static data, no coprocessor state.
# ---------------------------------------------------------------------------

        beq     $a1, $zero, p_zero        # k == 0 -> rotation is identity
        nop                               # explicit delay-slot filler

# --- general case: 1 <= k <= 31 --------------------------------------------
        li      $t0, 32                   # $t0 = 32
        subu    $t1, $t0, $a1             # $t1 = 32 - k   (range 1..31)

        sllv    $v0, $a0, $a1             # $v0 = x << k          (high part)
        srlv    $t2, $a0, $t1             # $t2 = x >> (32 - k)   (low part)

        or      $v0, $v0, $t2             # stitch halves -> rotated word

        jr      $ra                       # return to caller
        nop                               # explicit delay-slot filler

# --- special case: k == 0 ---------------------------------------------------
p_zero:
        move    $v0, $a0                  # $v0 = x, unchanged
        jr      $ra                       # return to caller
        nop                               # explicit delay-slot filler