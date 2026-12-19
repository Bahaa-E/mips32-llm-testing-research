probe:
# ---------------------------------------------------------------
# probe: trailing zero-bit count (ctz) of the 32-bit word in $a0
#   returns: $v0 = number of low-order zero bits (32 if $a0 == 0)
#   uses   : $t0-$t3 only (caller-saved scratch)
#   keeps  : $s0-$s7, $fp, $gp, $ra, $sp (8-byte alignment intact)
# ---------------------------------------------------------------

    li    $t0, 0                # $t0 = running count of zero bits
    li    $t1, 1                # $t1 = moving bit mask (bit 0 first)

p_probe_loop:
    and   $t2, $a0, $t1         # $t2 = $a0 AND mask  (isolate one bit)
    bne   $t2, $zero, p_probe_done
    nop                         # delay slot: fall through

    addiu $t0, $t0, 1           # that bit was 0 -> count it
    sll   $t1, $t1, 1           # slide mask one position higher
    slti  $t3, $t0, 32          # $t3 = 1 while fewer than 32 bits tested
    bne   $t3, $zero, p_probe_loop
    nop                         # delay slot: fall through

p_probe_done:
    move  $v0, $t0              # result: 0..31, or 32 when input was zero
    jr    $ra                   # back to caller
    nop                         # delay slot: nothing to do