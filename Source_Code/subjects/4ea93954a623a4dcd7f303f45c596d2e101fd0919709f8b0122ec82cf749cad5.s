probe:                                  # $a0 = word-array base, $a1 = length (0..16)
                                        # returns max subarray sum, empty allowed (>= 0)
        addiu   $sp, $sp, -8            # 8-byte-aligned frame (sp stays 8-byte aligned)
        sw      $s0, 0($sp)             # preserve $s0 (only saved reg needed)
                                        # $s1-$s7, $fp, $gp are never touched

        li      $s0, 0                  # best = 0  (empty subarray is allowed)
        li      $t1, 0                  # cur  = 0  (running sum of current window)
        li      $t3, 0                  # i    = 0  (element index)
        move    $t2, $a0                # p    = base pointer
        blez    $a1, p_done             # length 0 (or invalid) -> answer 0
        nop

p_loop:                                 # --- Kadane scan, one element per iteration ---
        lw      $t4, 0($t2)             # x = p[i]
        add     $t1, $t1, $t4           # cur = cur + x
        bgez    $t1, p_pos              # cur >= 0 ? keep the window
        nop
        move    $t1, $zero              # cur < 0 : drop prefix, restart at 0
        j       p_adv
        nop

p_pos:
        bgtz    $t1, p_better           # cur > 0 ? candidate for best
        nop

p_adv:                                  # loop advance (shared exit path)
        addi    $t2, $t2, 4             # next word
        addi    $t3, $t3, 1             # i++
        blt     $t3, $a1, p_loop        # i < n ?
        nop
        j       p_done
        nop

p_better:
        move    $s0, $t1                # best = cur
        j       p_adv
        nop

p_done:
        move    $v0, $s0                # low 32 bits of the maximum sum
        lw      $s0, 0($sp)             # restore $s0
        addiu   $sp, $sp, 8             # restore caller's 8-byte-aligned stack
        jr      $ra                     # back to caller
        nop