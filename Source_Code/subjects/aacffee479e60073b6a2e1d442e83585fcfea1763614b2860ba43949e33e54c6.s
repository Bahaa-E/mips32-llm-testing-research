probe:
# ---------------- prologue ----------------
        addiu   $sp, $sp, -8         # 8-byte frame: keeps $sp 8-byte aligned
        sw      $ra, 4($sp)          # save caller return path
# ---------------- body -------------------
        li      $v0, 1               # assume nondecreasing
        slti    $t0, $a1, 2          # length 0 or 1 -> nothing to compare
        bne     $t0, $zero, p_probe_ret
        nop

        move    $t1, $a0             # p -> arr[0]
        lw      $t2, 0($t1)          # prev = arr[0]
        addiu   $t1, $t1, 4          # p -> arr[1]
        addiu   $t3, $a1, -1         # remaining comparisons = len - 1

p_probe_loop:
        lw      $t4, 0($t1)          # cur = arr[i]
        addiu   $t1, $t1, 4          # p -> arr[i+1]
        slt     $t5, $t4, $t2        # cur < prev ?  (signed)
        beq     $t5, $zero, p_probe_next
        nop
        li      $v0, 0               # decreasing step found -> 0
        j       p_probe_ret
        nop

p_probe_next:
        move    $t2, $t4             # prev = cur
        addiu   $t3, $t3, -1         # one comparison done
        bne     $t3, $zero, p_probe_loop
        nop

p_probe_ret:
# ---------------- epilogue ----------------
        lw      $ra, 4($sp)          # restore caller return path
        addiu   $sp, $sp, 8          # restore 8-byte-aligned stack
        jr      $ra
        nop