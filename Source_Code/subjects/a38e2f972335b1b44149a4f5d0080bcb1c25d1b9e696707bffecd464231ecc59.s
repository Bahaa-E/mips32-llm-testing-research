# -----------------------------------------------------------------------------
# probe -- unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (unsigned 32-bit word)
#         $a1 = y   (unsigned 32-bit word)
#   out:  $v0 = low 32 bits of (x + y)
#         $v1 = carry out of bit 31, as 0 or 1
#
#   clobbers : $t0 only (caller-saved scratch)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte aligned), $ra (saved/restored)
#   leaf routine: no calls, no I/O, no static data, no coprocessor, no syscalls
# -----------------------------------------------------------------------------
probe:
    # ---- prologue: keep $sp 8-byte aligned, save the caller return path ----
    addiu   $sp, $sp, -16          # 16 is a multiple of 8 -> alignment kept
    sw      $ra, 12($sp)           # save return address (no $s*/$fp/$gp used)

    # ---- body: unsigned sum and carry-out ----
    addu    $v0, $a0, $a1          # $v0 = (x + y) mod 2^32  (addu: no overflow trap)
    sltu    $v1, $v0, $a0          # wrapped sum < x  <=>  unsigned carry out == 1
    sltu    $t0, $v0, $a1          # same test against y (independent, agrees always)
    and     $v1, $v1, $t0          # $v1 = 0 or 1 (both tests are identical)

    # ---- epilogue: restore stack and return path ----
    lw      $ra, 12($sp)           # reload caller return address
    addiu   $sp, $sp, 16           # restore original 8-byte-aligned $sp
    jr      $ra                    # return to caller
    nop                            # explicit delay-slot filler