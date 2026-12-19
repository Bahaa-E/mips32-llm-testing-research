# ---------------------------------------------------------------------------
# probe:  sum (i+1) * a[i]  (mod 2^32), i = 0 .. n-1
#   in :  $a0 = base address of read-only word array a[]
#         $a1 = n (length, 0 <= n <= 16)
#   out:  $v0 = low 32 bits of the sum
#   calls: lowmul  ($a0 = item, $a1 = one-based index) -> $v0 = low word
#   preserves: $s0-$s7, $fp, $gp, $ra, 8-byte-aligned $sp
# ---------------------------------------------------------------------------
probe:
        addiu   $sp, $sp, -24          # 24 bytes: keeps $sp 8-byte aligned
        sw      $ra, 20($sp)           # caller return path
        sw      $s4, 16($sp)           # one-based index (i+1)
        sw      $s3, 12($sp)           # running sum (mod 2^32)
        sw      $s2,  8($sp)           # zero-based index i
        sw      $s1,  4($sp)           # length n
        sw      $s0,  0($sp)           # array base

        move    $s0, $a0               # base pointer
        move    $s1, $a1               # element count
        li      $s2, 0                 # i = 0
        li      $s4, 1                 # i+1 = 1
        li      $s3, 0                 # accumulator = 0

p_loop:
        slt     $t0, $s2, $s1          # i < n ?
        beq     $t0, $zero, p_done     # no -> finish
        nop                            # delay slot

        sll     $t1, $s2, 2            # byte offset = 4*i
        addu    $t2, $s0, $t1          # address of a[i]
        lw      $a0, 0($t2)            # item = a[i]  (read-only load)
        move    $a1, $s4               # one-based index = i+1

        jal     lowmul                 # $v0 = low 32 bits of item*(i+1)
        nop                            # delay slot

        addu    $s3, $s3, $v0          # sum += product (wraps mod 2^32)
        addiu   $s2, $s2, 1            # ++i
        addiu   $s4, $s4, 1            # ++(i+1)
        j       p_loop                 # next element
        nop                            # delay slot

p_done:
        move    $v0, $s3               # return low 32 result bits

        lw      $ra, 20($sp)           # restore caller return path
        lw      $s4, 16($sp)
        lw      $s3, 12($sp)
        lw      $s2,  8($sp)
        lw      $s1,  4($sp)
        lw      $s0,  0($sp)
        addiu   $sp, $sp, 24           # restore 8-byte-aligned stack

        jr      $ra                    # back to caller
        nop                            # delay slot