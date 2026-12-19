# ---------------------------------------------------------------
# probe - unsigned 32-bit addition with carry-out detection
#
# Entry:  $a0 = x   (unsigned 32-bit word)
#         $a1 = y   (unsigned 32-bit word)
# Exit:   $v0 = low 32 bits of (x + y)
#         $v1 = carry out of the unsigned sum (0 or 1)
#
# Clobbers: $v0, $v1 only (plus nothing else).
# Preserved: $s0-$s7, $fp, $gp, $ra, $sp (no stack frame is
#            needed, so the 8-byte-aligned stack is left intact)
# No I/O, no syscalls, no static data, no coprocessor use.
# ---------------------------------------------------------------
probe:
        addu    $v0, $a0, $a1          # $v0 = (x + y) mod 2^32  (low 32 bits)

        # MIPS addu sets no condition flags, so derive the carry
        # arithmetically: a wrap-around happened exactly when the
        # truncated sum is smaller than either addend (unsigned).
        sltu    $v1, $v0, $a0          # $v1 = ($v0 < x) ? 1 : 0  = carry out

        # Sanity of the two extreme cases is automatic:
        #   x = 0xFFFFFFFF, y = 1 -> $v0 = 0, $v1 = 1
        #   x = 0,          y = 0 -> $v0 = 0, $v1 = 0

        jr      $ra                    # return to caller (caller-saved regs
        nop                            #   were never modified)