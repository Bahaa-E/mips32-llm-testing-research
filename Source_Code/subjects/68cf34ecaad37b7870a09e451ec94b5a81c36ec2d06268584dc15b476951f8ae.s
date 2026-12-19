probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = n, 0 <= n <= 16)
#   returns $v0 = sum_{i=0}^{n-1} (i+1) * a[i]   (low 32 bits, mod 2^32)
#
# Per item: lowmul($a0 = a[i], $a1 = i+1) -> $v0 = low 32 bits of product.
# Only caller-saved registers and the stack are used, so $s0-$s7,
# $fp and $gp are never written.  Stack frame is a multiple of 8 bytes.
# ------------------------------------------------------------------
    addiu   $sp, $sp, -24          # 24 bytes -> $sp stays 8-byte aligned
    sw      $ra,  20($sp)          # save caller return path
    sw      $a0,   0($sp)          # slot 0: cursor p (walks the array)
    sw      $a1,   4($sp)          # slot 1: n
    sw      $zero, 8($sp)          # slot 2: running sum
    sw      $zero, 12($sp)         # slot 3: i (zero-based)

    beq     $a1, $zero, p_done     # n == 0 -> sum is 0
    nop

p_loop:
    lw      $t0,  0($sp)
    lw      $a0,  0($t0)           # $a0 = a[i]  (read-only load)
    lw      $t1, 12($sp)
    addiu   $a1, $t1, 1            # $a1 = i + 1  (one-based index)

    jal     lowmul                 # $v0 = low 32 bits of a[i] * (i+1)
    nop                            # lowmul may clobber all caller-saved regs

    lw      $t2,  8($sp)
    addu    $t2, $t2, $v0          # sum += product (wraps mod 2^32)
    sw      $t2,  8($sp)

    lw      $t3, 12($sp)
    addiu   $t3, $t3, 1            # i++
    sw      $t3, 12($sp)

    lw      $t4,  0($sp)
    addiu   $t4, $t4, 4            # advance cursor to next word
    sw      $t4,  0($sp)

    lw      $t5,  4($sp)
    sltu    $t6, $t3, $t5          # more items?  (i < n)
    bne     $t6, $zero, p_loop
    nop

p_done:
    lw      $v0,  8($sp)           # low 32 result bits
    lw      $ra, 20($sp)           # restore return address
    addiu   $sp, $sp, 24           # restore 8-byte-aligned stack
    jr      $ra
    nop