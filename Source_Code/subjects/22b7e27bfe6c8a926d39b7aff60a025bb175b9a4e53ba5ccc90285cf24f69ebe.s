# ---------------------------------------------------------------
# probe - trailing zero-bit count (population of low zero run)
#   in :  $a0 = 32-bit word
#   out:  $v0 = number of trailing zero bits, 32 if $a0 == 0
#   clobbers: $t0, $t1 only (caller-saved)
#   preserves: $s0-$s7, $fp, $gp, $sp, $ra
#   stack: never touched, so the caller's 8-byte-aligned frame
#          and the return path are left exactly as found
# ---------------------------------------------------------------
probe:
        li      $v0, 32                     # default result: no set bit seen
        li      $t0, 1                      # mask walking upward from bit 0

p_probe_scan:
        beq     $t0, $zero, p_probe_ret     # mask shifted past bit 31 -> word was zero
        nop                                 # branch delay slot

        and     $t1, $a0, $t0               # isolate the current bit
        bne     $t1, $zero, p_probe_ret     # first set bit -> stop, $v0 = count so far
        nop                                 # branch delay slot

        sll     $t0, $t0, 1                 # advance mask to the next higher bit
        j       p_probe_scan                # keep scanning
        nop                                 # jump delay slot

p_probe_ret:
        jr      $ra                         # return to caller
        nop                                 # jump delay slot