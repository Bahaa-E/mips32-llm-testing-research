# ------------------------------------------------------------------
# probe : alternating digit sum of |x|, sign starts positive at the
#         units digit (units +, tens -, hundreds +, ...).
#   in  : $a0 = x  (32-bit word)
#   out : $v0 = low 32 bits of the alternating digit sum
#   preserves : $s0-$s7, $fp, $gp, 8-byte-aligned $sp, $ra
#   clobbers  : $t0-$t5 (caller-saved)
# ------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -16            # keep $sp 8-byte aligned
        sw      $ra, 12($sp)             # save caller return path
        sw      $fp, 8($sp)              # $fp preserved (never used)

        # ---- $t0 = |x| treated as an unsigned magnitude ----
        sra     $t1, $a0, 31             # $t1 = 0 (x>=0) or -1 (x<0)
        xor     $t0, $a0, $t1            # conditional complement
        subu    $t0, $t0, $t1            # conditional increment  -> |x|

        li      $t2, 0                   # sign flag: 0 = add, 1 = subtract
        li      $t3, 0                   # running alternating sum
        li      $t4, 10                  # decimal base

p_loop:
        beq     $t0, $zero, p_end        # no digits left (also covers x==0)
        nop

        divu    $t0, $t4                 # unsigned split by 10
        mflo    $t1                      # $t1 = quotient  (remaining digits)
        mfhi    $t5                      # $t5 = remainder (current digit)

        beq     $t2, $zero, p_pos        # flag 0 -> digit counts positive
        nop
        subu    $t3, $t3, $t5            # odd position: subtract
        j       p_flip
        nop
p_pos:
        addu    $t3, $t3, $t5            # even position: add
p_flip:
        xori    $t2, $t2, 1              # alternate the sign for next digit
        move    $t0, $t1                 # drop the consumed digit
        j       p_loop
        nop

p_end:
        move    $v0, $t3                 # low 32 result bits

        lw      $fp, 8($sp)              # restore preserved registers
        lw      $ra, 12($sp)
        addiu   $sp, $sp, 16             # back to 8-byte-aligned entry $sp
        jr      $ra
        nop