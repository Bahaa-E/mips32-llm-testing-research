# =================================================================
# probe -- trailing zero-bit count (ctz) of one 32-bit word
#
#   in  : $a0 = 32-bit argument
#   out : $v0 = number of least-significant zero bits
#               (32 when $a0 == 0)
#
#   clobbers : $t0, $t1 only (caller-saved temporaries)
#   preserves: $s0-$s7, $fp, $gp, $ra and $sp
#
#   No stack frame is opened: only caller-saved registers are used,
#   so $sp keeps the 8-byte-aligned value it had on entry and the
#   caller's return path through $ra is untouched.
#
#   Algorithm: binary search over bit groups.  For a non-zero word,
#   if the low 16 bits are clear the answer lies in the upper half,
#   so add 16 and shift; repeat for 8, 4, 2, 1 bit groups.  The zero
#   word is trapped up front so it yields 32 instead of 31.
# =================================================================
probe:
    move    $t0, $a0                 # working copy of the argument
    li      $v0, 0                   # running zero-bit count
    beq     $t0, $zero, p_probe_zero # no set bits at all -> 32
    nop

    # ---- group of 16 ----
    andi    $t1, $t0, 0x0000FFFF
    bne     $t1, $zero, p_probe_s8   # low half occupied: stay here
    nop
    addiu   $v0, $v0, 16
    srli    $t0, $t0, 16

p_probe_s8:
    # ---- group of 8 ----
    andi    $t1, $t0, 0x000000FF
    bne     $t1, $zero, p_probe_s4
    nop
    addiu   $v0, $v0, 8
    srli    $t0, $t0, 8

p_probe_s4:
    # ---- group of 4 ----
    andi    $t1, $t0, 0x0000000F
    bne     $t1, $zero, p_probe_s2
    nop
    addiu   $v0, $v0, 4
    srli    $t0, $t0, 4

p_probe_s2:
    # ---- group of 2 ----
    andi    $t1, $t0, 0x00000003
    bne     $t1, $zero, p_probe_s1
    nop
    addiu   $v0, $v0, 2
    srli    $t0, $t0, 2

p_probe_s1:
    # ---- single bit ----
    andi    $t1, $t0, 0x00000001
    bne     $t1, $zero, p_probe_ret  # bit 0 set: count is final
    nop
    addiu   $v0, $v0, 1              # bit 0 clear: one more zero

p_probe_ret:
    jr      $ra                      # nothing callee-saved to restore
    nop

p_probe_zero:
    li      $v0, 32                  # argument was zero
    jr      $ra
    nop