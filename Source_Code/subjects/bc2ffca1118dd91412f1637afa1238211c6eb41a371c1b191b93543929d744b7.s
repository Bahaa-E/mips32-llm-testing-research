probe:
    move  $v0, $a0          # start with x
    slt   $t0, $a0, $a1     # x < lo ?
    beq   $t0, $zero, p_.check_hi
    nop
    move  $v0, $a1          # x < lo -> clamp to lo
p_.check_hi:
    slt   $t1, $a2, $v0     # hi < result ?
    beq   $t1, $zero, p_.done
    nop
    move  $v0, $a2          # result > hi -> clamp to hi
p_.done:
    jr    $ra               # only $t0/$t1 (caller-saved) used;
    nop                     # stack and $s0-$s7/$fp/$gp untouched
                            # (sp remains 8-byte aligned)