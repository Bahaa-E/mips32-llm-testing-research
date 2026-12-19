# ---------------------------------------------------------------------------
# probe: unsigned 32-bit word comparison
#
#   in :  $a0 = x      (32-bit word, treated as unsigned)
#          $a1 = y      (32-bit word, treated as unsigned)
#   out:  $v0 = -1  if x < y   (0xFFFFFFFF)
#           0  if x = y
#           1  if x > y
#
# Register discipline:
#   Only caller-saved temporaries ($t0, $t1, $v0) are written, so $s0-$s7,
#   $fp and $gp are preserved by construction.  No stack slots are used, so
#   $sp keeps its incoming 8-byte-aligned value, and $ra is only branched
#   through, never modified, so the caller return path is intact.
#   No static data, no syscalls, no coprocessor state, no I/O.
# ---------------------------------------------------------------------------

probe:
    sltu    $t0, $a0, $a1            # t0 = 1 when x <  y (unsigned)
    sltu    $t1, $a1, $a0            # t1 = 1 when y <  x (unsigned)

    beq     $t0, $zero, p_.not_less  # x < y false  ->  x >= y
    nop                              # explicit delay-slot filler

    # ---- x < y : result = -1 -------------------------------------------
    addiu   $v0, $zero, -1           # 0xFFFFFFFF
    j       p_.ret
    nop                              # explicit delay-slot filler

p_.not_less:
    beq     $t1, $zero, p_.equal     # y < x false  ->  x == y
    nop                              # explicit delay-slot filler

    # ---- x > y : result = 1 --------------------------------------------
    addiu   $v0, $zero, 1
    j       p_.ret
    nop                              # explicit delay-slot filler

p_.equal:
    # ---- x == y : result = 0 -------------------------------------------
    addu    $v0, $zero, $zero

p_.ret:
    jr      $ra                      # tail back to caller
    nop                              # explicit delay-slot filler