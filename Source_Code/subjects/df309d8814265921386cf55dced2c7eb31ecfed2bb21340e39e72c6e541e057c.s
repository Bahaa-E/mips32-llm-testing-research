probe:
        # ---- prologue: keep 8-byte stack alignment, save return path ----
        addiu   $sp, $sp, -8              # 8-byte frame (alignment preserved)
        sw      $ra, 4($sp)               # save caller return address
        sw      $fp, 0($sp)               # save frame pointer
        move    $fp, $sp

        # ---- only caller-saved temporaries are used below ----
        li      $v0, 1                    # default answer: nondecreasing
        blez    $a1, p_probe_ret          # length 0 -> trivially nondecreasing
        nop                               # branch delay slot

        move    $t0, $a0                  # base address of word array
        li      $t1, 0                    # i = 0
        lw      $t2, 0($t0)               # prev = a[0]

p_probe_loop:
        addiu   $t1, $t1, 1               # ++i
        bge     $t1, $a1, p_probe_ret     # i reached length: all pairs checked
        nop                               # branch delay slot

        sll     $t3, $t1, 2               # byte offset = i * 4
        add     $t4, $t0, $t3             # address of a[i]
        lw      $t5, 0($t4)               # cur = a[i]

        bge     $t2, $t5, p_probe_zero    # signed: prev > cur -> not sorted
        nop                               # branch delay slot

        move    $t2, $t5                  # prev = cur
        j       p_probe_loop              # next pair
        nop                               # jump delay slot

p_probe_zero:
        li      $v0, 0                    # result = 0

p_probe_ret:
        # ---- epilogue: restore caller state and return path ----
        lw      $fp, 0($sp)               # restore frame pointer
        lw      $ra, 4($sp)               # restore return address
        addiu   $sp, $sp, 8               # pop frame (8-byte aligned again)
        jr      $ra                       # return to caller
        nop                               # jump delay slot