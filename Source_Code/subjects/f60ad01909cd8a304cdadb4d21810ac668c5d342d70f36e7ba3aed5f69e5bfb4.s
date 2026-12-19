# ------------------------------------------------------------------
# probe -- carry-out of an unsigned 32-bit addition
#
#   entry :  $a0 = x   (32-bit word, unsigned)
#            $a1 = y   (32-bit word, unsigned)
#   exit  :  $v0 = low 32 bits of (x + y)
#            $v1 = carry out of bit 31, as 0 or 1
#
#   clobbers : $v0, $v1  (caller-saved only)
#   preserves: $s0-$s7, $fp, $gp, $ra, and $sp (never moved, so the
#             8-byte stack alignment seen on entry is restored exactly)
#   notes    : branch-free body, no I/O, no syscalls, no static data,
#             no coprocessor use; only one control transfer, followed
#             by an explicit nop.
# ------------------------------------------------------------------
probe:
    addu  $v0, $a0, $a1       # low 32 result bits; addu never traps on overflow
    sltu  $v1, $v0, $a0       # unsigned wrap test: sum < x  <=>  carry out = 1
                              # (equivalently: sltu $v1, $v0, $a1)
    jr    $ra                 # tail back to the caller
    nop                       # required delay-slot filler