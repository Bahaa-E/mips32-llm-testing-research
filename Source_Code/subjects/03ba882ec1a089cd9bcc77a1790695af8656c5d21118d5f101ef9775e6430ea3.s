# -----------------------------------------------------------------------------
# probe: unsigned 32-bit addition with carry-out detection
#
#   in :  $a0 = x   (32-bit unsigned word)
#          $a1 = y   (32-bit unsigned word)
#   out:  $v0 = low 32 bits of (x + y)
#          $v1 = carry out of the addition, 0 or 1
#
#   clobbers: $v0, $v1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $sp (8-byte alignment untouched), $ra
#   no I/O, no syscalls, no static data, no coprocessor use
# -----------------------------------------------------------------------------
probe:
    addu    $v0, $a0, $a1       # $v0 = (x + y) mod 2^32  (no overflow trap)
    sltu    $v1, $v0, $a0       # carry-out <=> wrapped sum < x  =>  $v1 = 0|1
    jr      $ra                 # return through the caller's saved path
    nop                         # explicit delay-slot filler after control transfer