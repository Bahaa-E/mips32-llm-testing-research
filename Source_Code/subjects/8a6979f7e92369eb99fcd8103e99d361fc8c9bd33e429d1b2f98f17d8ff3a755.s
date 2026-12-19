probe:
    li   $v0, 0              # $v0 = running population count
    li   $t0, 32             # loop counter = 32 bits
p_probe_loop:
    andi $t1, $a0, 1         # isolate least significant bit
    add  $v0, $v0, $t1       # add bit value into count
    srl  $a0, $a0, 1         # logical shift right, next bit into position 0
    addi $t0, $t0, -1        # decrement bit counter
    bne  $t0, $zero, p_probe_loop
    nop                      # delay-slot nop after branch
    jr   $ra                 # return to caller
    nop                      # delay-slot nop after jump

# Notes:
# - $a0 is consumed as the input word; result (0..32) is returned in $v0.
# - Only caller-saved registers ($t0, $t1, $v0, $a0) are modified, so
#   $s0-$s7, $fp, and $gp are preserved without save/restore.
# - $sp is never modified, so the 8-byte-aligned stack is untouched.
# - $ra is used only for the return, restoring the caller return path.
# - All private labels begin with p_; no syscalls, I/O, or static data.