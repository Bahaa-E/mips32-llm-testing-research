probe:
        addiu   $sp, $sp, -8          # 8-byte aligned frame (two saved words)
        sw      $s0, 0($sp)           # keep saved register
        sw      $ra, 4($sp)           # keep caller return path

        # ---- magnitude of x as an unsigned 32-bit word ----
        sra     $t1, $a0, 31          # sign mask: 0 when x >= 0, -1 when x < 0
        xor     $t0, $a0, $t1         # conditional complement
        subu    $t0, $t0, $t1         # $t0 = |x| (0x80000000 stays 0x80000000)

        # ---- count decimal digits of the unsigned magnitude ----
        li      $s0, 1                # 0 and 1..9 give one digit
        li      $t2, 10               # $t2 = 10^k (current threshold)
        li      $t5, 9                # at most nine more digits (max is 10)

p_probe_loop:
        sltu    $t3, $t0, $t2         # unsigned test: |x| < 10^k ?
        bne     $t3, $zero, p_probe_done
        nop
        addiu   $s0, $s0, 1           # magnitude reached 10^k: one more digit
        addiu   $t5, $t5, -1
        beq     $t5, $zero, p_probe_done
        nop
        sll     $t3, $t2, 3           # 8 * 10^k
        sll     $t4, $t2, 1           # 2 * 10^k
        addu    $t2, $t3, $t4         # $t2 = 10^(k+1)
        j       p_probe_loop
        nop

p_probe_done:
        move    $v0, $s0              # low 32 result bits
        lw      $ra, 4($sp)           # restore return path
        lw      $s0, 0($sp)           # restore saved register
        addiu   $sp, $sp, 8           # restore 8-byte aligned stack
        jr      $ra
        nop