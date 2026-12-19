probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   -> $v0 = (sum of positive items) mod 2^32   (low 32 result bits)
#
# Calls helper  positive($a0 = item)  exactly once per item,
# expecting $v0 = max(0, item).
#
# Frame (24 bytes, keeps $sp 8-byte aligned):
#    0($sp) = array base      4($sp) = length n
#    8($sp) = running sum    12($sp) = loop index i
#   20($sp) = saved $ra
# No $s0-$s7, no $fp, no $gp are written; only caller-saved
# temporaries ($t0-$t4, $a0, $v0) are used.
# ------------------------------------------------------------------
    addiu   $sp, $sp, -24
    sw      $ra, 20($sp)         # keep caller return path
    sw      $a0, 0($sp)          # base
    sw      $a1, 4($sp)          # n
    sw      $zero, 8($sp)        # sum = 0
    sw      $zero, 12($sp)       # i = 0

p_probe_loop:
    lw      $t0, 12($sp)         # i
    lw      $t1, 4($sp)          # n
    slt     $t2, $t0, $t1        # i < n ?   (both are non-negative)
    beq     $t2, $zero, p_probe_done
    nop                          # delay-slot filler after branch

    sll     $t3, $t0, 2          # 4*i
    lw      $t4, 0($sp)          # base
    addu    $t3, $t4, $t3        # address of a[i]
    lw      $a0, 0($t3)          # item (signed word)

    jal     positive             # $v0 = max(0, item)
    nop                          # delay-slot filler after jump

    lw      $t4, 8($sp)
    addu    $t4, $t4, $v0        # sum = (sum + $v0) mod 2^32
    sw      $t4, 8($sp)

    lw      $t4, 12($sp)
    addiu   $t4, $t4, 1          # i = i + 1
    sw      $t4, 12($sp)

    j       p_probe_loop
    nop                          # delay-slot filler after jump

p_probe_done:
    lw      $v0, 8($sp)          # low 32 bits of the accumulated sum
    lw      $ra, 20($sp)         # restore return address
    addiu   $sp, $sp, 24         # restore 8-byte-aligned stack
    jr      $ra
    nop                          # delay-slot filler after return