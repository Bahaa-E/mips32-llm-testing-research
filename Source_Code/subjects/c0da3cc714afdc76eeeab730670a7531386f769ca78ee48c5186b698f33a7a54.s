probe:
# ------------------------------------------------------------------
# probe(x, y) : unsigned 32-bit addition with carry detection
#   in :  $a0 = x ,  $a1 = y          (32-bit words)
#   out:  $v0 = (x + y) mod 2^32      (low 32 result bits)
#         $v1 = carry out of bit 31   (0 or 1)
#   clobbers only caller-saved regs ($v0,$v1,$t0) ; $s0-$s7,$fp,$gp
#   untouched, $sp restored to its 8-byte-aligned entry value.
# ------------------------------------------------------------------

    addiu   $sp, $sp, -16       # allocate 16-byte frame (keeps $sp 8-byte aligned)
    sw      $ra, 12($sp)        # save caller return path
    sw      $fp, 8($sp)         # save incoming frame pointer
    addiu   $fp, $sp, 16        # establish this procedure's frame pointer

    add     $v0, $a0, $a1       # low 32 bits of x + y (hardware carry is dropped)
    sltu    $v1, $v0, $a0       # carry out <=> wrapped sum < x  =>  $v1 = 0 or 1

    lw      $fp, 8($sp)         # restore caller's frame pointer
    lw      $ra, 12($sp)        # restore caller's return address
    addiu   $sp, $sp, 16        # pop frame: $sp back to entry (8-byte aligned)
    jr      $ra                 # return to caller
    nop                         # explicit delay-slot filler after control transfer