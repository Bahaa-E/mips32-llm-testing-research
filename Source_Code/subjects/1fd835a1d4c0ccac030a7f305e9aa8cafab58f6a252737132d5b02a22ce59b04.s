# =================================================================
#  probe  --  reverse the order of all 32 bits of a 32-bit word
#
#  entry : $a0 = argument word (bits are treated as b31..b0)
#  exit  : $v0 = word whose bit i is the caller's bit (31 - i)
#
#  clobbers : $t0, $t1, $t2   (caller-saved temporaries only)
#  preserves : $s0-$s7, $fp, $gp, $ra, $sp
#              (no $s/$fp/$gp register is ever written and the
#               stack pointer is never moved, so the 8-byte
#               aligned stack and the return path are intact)
#  control transfers are each followed by an explicit nop
# =================================================================

probe:
    li      $t0, 0              # $t0 : accumulator = reversed word
    li      $t1, 32             # $t1 : bit counter (32 bits to move)
    andi    $t2, $a0, 0x0001    # $t2 : current (least significant) source bit

p_probe_loop:
    sll     $t0, $t0, 1         # shift partial result up, open low slot
    or      $t0, $t0, $t2       # append the source bit just examined
    srli    $a0, $a0, 1         # advance source toward its next bit
    andi    $t2, $a0, 0x0001    # capture that next bit
    addi    $t1, $t1, -1        # one more bit consumed
    bne     $t1, $zero, p_probe_loop
    nop                         # explicit nop after the branch

    move    $v0, $t0            # low 32 result bits in $v0
    jr      $ra                 # return to the caller
    nop                         # explicit nop after the jump