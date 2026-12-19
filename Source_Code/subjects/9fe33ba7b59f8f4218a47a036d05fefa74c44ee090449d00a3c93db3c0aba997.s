# ---------------------------------------------------------------------
# probe : 32-bit rotate-left of a word
#   in   : $a0 = x   (32-bit word)
#          $a1 = k   (0 <= k <= 31)
#   out  : $v0 = low 32 bits of ((x << k) | (x >> (32 - k)))
#   clobbers : $t0, $t1, $v0   (caller-saved only)
#   preserves : $s0-$s7, $fp, $gp, $ra, $sp
#               (no stack traffic at all, so $sp keeps its 8-byte
#                alignment and the caller return path is untouched)
# ---------------------------------------------------------------------
probe:
    beq     $a1, $zero, p_rot_zero   # k == 0 -> identity rotation
    nop                              # explicit nop after control transfer

    # general case: 1 <= k <= 31
    subu    $t0, $zero, $a1          # $t0 = -k
    addiu   $t0, $t0, 32             # $t0 = 32 - k   (1..31)
    sllv    $v0, $a0, $a1            # $v0 = x << k
    srlv    $t1, $a0, $t0            # $t1 = x >> (32 - k)   (logical)
    or      $v0, $v0, $t1            # $v0 = (x << k) | (x >> (32 - k))
    jr      $ra                      # return to caller
    nop                              # explicit nop after control transfer

p_rot_zero:
    move    $v0, $a0                 # rotate by 0 leaves the word unchanged
    jr      $ra                      # return to caller
    nop                              # explicit nop after control transfer