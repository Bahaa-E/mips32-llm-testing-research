# ---------------------------------------------------------------------------
# probe: 32-bit left rotation of a word by a variable count.
#
#   in :  $a0 = x   (32-bit word)
#         $a1 = k   (0 <= k <= 31)
#   out:  $v0 = ((x << k) | (x >> (32 - k))) & 0xFFFFFFFF
#
#   Clobbers only caller-saved temporaries $t0-$t4.
#   $s0-$s7, $fp, $gp, $ra and $sp are never written, so the 8-byte-aligned
#   stack and the caller's return path are left exactly as they were found.
#   No I/O, no syscalls, no static data, no coprocessor state.
# ---------------------------------------------------------------------------
probe:
        move    $v0, $a0            # default result: k == 0 leaves x unchanged
        andi    $t0, $a1, 31        # k mod 32 (defensive; k is already in range)
        beq     $t0, $zero, p_probe_done
        nop                         # branch delay slot

        li      $t1, 32
        subu    $t2, $t1, $t0       # 32 - k, guaranteed in 1..31 here
        sllv    $t3, $a0, $t0       # high part: x << k
        srlv    $t4, $a0, $t2       # low part:  x >> (32 - k)
        or      $v0, $t3, $t4       # reassemble the rotated word

p_probe_done:
        jr      $ra                 # return to caller
        nop                         # branch delay slot