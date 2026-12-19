# ------------------------------------------------------------------
# probe : unsigned 32-bit word comparison
#
#   in   : $a0 = x ,  $a1 = y          (32-bit words)
#   out  : $v0 = -1  if x <u y
#           $v0 =  0  if x == y
#           $v0 =  1  if x >u y        (low 32 result bits)
#
#   Clobbers only caller-saved $t0, $t1.
#   $s0-$s7, $fp, $gp, $sp and $ra are never written, so the
#   8-byte-aligned stack and the caller's return path are intact.
#   No syscalls, no static data, no coprocessor, no I/O.
# ------------------------------------------------------------------
probe:
    sltu $t0, $a0, $a1        # $t0 = 1 if x <u y
    sltu $t1, $a1, $a0        # $t1 = 1 if y <u x

    beq  $t0, $t1, p_probe_eq # both 0 (equal) or both 1 (impossible)
    nop

    bne  $t0, $zero, p_probe_lt   # x <u y
    nop

    li   $v0, 1               # x >u y
    jr   $ra                  # return to caller
    nop

p_probe_lt:
    li   $v0, -1              # x <u y  (0xFFFFFFFF)
    jr   $ra
    nop

p_probe_eq:
    move $v0, $zero           # x == y
    jr   $ra
    nop