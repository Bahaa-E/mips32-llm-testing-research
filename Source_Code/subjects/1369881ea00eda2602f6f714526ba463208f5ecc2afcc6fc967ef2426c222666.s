# ---------------------------------------------------------------
# probe: 32-bit rotate-left of x by k bits
#   in :  $a0 = x   (32-bit word)
#         $a1 = k   (0 <= k <= 31)
#   out:  $v0 = rotate_left(x, k)
#   clobbers: $t0-$t5 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
# ---------------------------------------------------------------
probe:
        addiu   $sp, $sp, -8              # open an 8-byte frame (stays 8-aligned)
        sw      $ra, 4($sp)               # save caller return path
        move    $t0, $a0                  # t0 = x
        andi    $t1, $a1, 0x1f            # t1 = k mod 32 (defensive, k already 0..31)
        li      $t2, 32                   # t2 = 32
        subu    $t3, $t2, $t1             # t3 = 32 - k
        beq     $t1, $zero, p_rot_zero    # k == 0 -> result is x unchanged
        nop                               # branch delay slot

        # general case: (x << k) | (x >> (32 - k))
        sllv    $v0, $t0, $t1             # v0 = x << k
        nop
        srlv    $t4, $t0, $t3             # t4 = x >> (32 - k)   (logical, zero fill)
        nop
        or      $v0, $v0, $t4             # v0 = low 32 bits of the rotation
        nop
        j       p_rot_done                # done with the general path
        nop                               # branch delay slot

p_rot_zero:
        move    $v0, $t0                  # rotate by 0 is the identity

p_rot_done:
        lw      $ra, 4($sp)               # restore caller return path
        addiu   $sp, $sp, 8               # close frame, $sp back to 8-byte alignment
        jr      $ra                       # return to caller
        nop                               # branch delay slot