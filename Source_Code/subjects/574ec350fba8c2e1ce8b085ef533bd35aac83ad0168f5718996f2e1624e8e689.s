# =================================================================
# probe : number of decimal digits of abs(x)
#   in  : $a0 = x            (32-bit word, two's complement)
#   out : $v0 = digit count  (low 32 bits; |0| counts as 1 digit)
#   clobbers caller-saved: $a0-$a3, $t0-$t9, $v0-$v1
#   preserves: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
# =================================================================
probe:
    addiu   $sp, $sp, -16          # frame is a multiple of 8 -> alignment kept
    sw      $ra, 12($sp)           # save caller return path
    sw      $fp, 8($sp)            # save incoming frame pointer
    move    $fp, $sp               # canonical frame pointer

    # ---- magnitude |x| taken as an UNSIGNED word --------------
    #  $t1 = 0x00000000 if x >= 0 , 0xFFFFFFFF if x < 0
    sra     $t1, $a0, 31
    xor     $t0, $a0, $t1          # conditional bitwise complement
    subu    $t0, $t0, $t1          # conditional increment
    #  x = 0x80000000 -> 0x80000000  (unsigned 2147483648 -> 10 digits)
    #  x = 0          -> 0x00000000  (handled by the helper as 1 digit)

    move    $a0, $t0               # helper argument
    jal     p_count                # helper may use caller-saved registers
    nop                            # explicit delay-slot filler

    # ---- epilogue ---------------------------------------------
    lw      $fp, 8($sp)            # restore frame pointer
    lw      $ra, 12($sp)           # restore return address
    addiu   $sp, $sp, 16           # pop frame, alignment restored
    jr      $ra                    # back to the caller
    nop                            # explicit delay-slot filler


# -----------------------------------------------------------------
# p_count : $a0 = unsigned value  ->  $v0 = decimal digit count
#           repeated unsigned division by 10; 0 yields 1 digit.
#           uses only caller-saved registers.
# -----------------------------------------------------------------
p_count:
    li      $v0, 0                 # digit counter
    li      $t1, 10                # decimal base
    move    $t2, $a0               # working value
p_loop:
    addiu   $v0, $v0, 1            # this value contributes one digit
    divu    $t2, $t1               # unsigned quotient = value / 10
    mflo    $t2                    # keep the quotient
    bne     $t2, $zero, p_loop     # while something is left, divide again
    nop                            # explicit delay-slot filler
    jr      $ra
    nop                            # explicit delay-slot filler