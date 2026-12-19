probe:                                  # $a0 = word-array base, $a1 = length (0..16)
        addiu   $sp, $sp, -24           # 8-byte-aligned frame
        sw      $ra,  20($sp)           # keep caller return path
        sw      $a0,  0($sp)            # slot: array base
        sw      $a1,  4($sp)            # slot: element count
        sw      $zero, 8($sp)           # slot: running sum (mod 2^32)
        sw      $zero, 12($sp)          # slot: loop index i

p_probe_loop:
        lw      $t0, 12($sp)            # i
        lw      $t1, 4($sp)             # n
        slt     $t2, $t0, $t1           # i < n ?
        beq     $t2, $zero, p_probe_done
        nop                             # delay slot

        lw      $t3, 0($sp)             # base
        sll     $t4, $t0, 2             # i * 4
        addu    $t3, $t3, $t4           # address of a[i]
        lw      $a0, 0($t3)             # argument: item (signed word)
        jal     positive                # $v0 = max(0, item); one call per item
        nop                             # delay slot

        lw      $t5, 8($sp)             # current sum
        addu    $t5, $t5, $v0           # sum += max(0,item), wraps mod 2^32
        sw      $t5, 8($sp)

        lw      $t6, 12($sp)            # i
        addiu   $t6, $t6, 1
        sw      $t6, 12($sp)

        j       p_probe_loop
        nop                             # delay slot

p_probe_done:
        lw      $v0, 8($sp)             # low 32 bits of the sum
        lw      $ra, 20($sp)            # restore return address
        addiu   $sp, $sp, 24            # restore 8-byte-aligned stack
        jr      $ra
        nop                             # delay slot