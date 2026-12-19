probe:
# ---------------------------------------------------------------
# probe : sum of a read-only word array, modulo 2^32
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the sum
#   clobbers only caller-saved $v0, $t0 .. $t3
#   preserves $s0-$s7, $fp, $gp, $sp (untouched, stays 8-byte
#   aligned) and $ra (used only for the return)
# ---------------------------------------------------------------

    move    $v0, $zero            # accumulator = 0  (start of the sum)
    beq     $a1, $zero, p_ret     # n == 0 -> result is 0
    nop                           # required delay-slot filler

    move    $t0, $zero            # $t0 = loop index i = 0

p_loop:
    sll     $t1, $t0, 2           # $t1 = i * 4   (word -> byte offset)
    add     $t2, $a0, $t1         # $t2 = base + offset = &arr[i]
    lw      $t3, 0($t2)           # $t3 = arr[i]  (signed word, read-only)
    addu    $v0, $v0, $t3         # $v0 = $v0 + $t3  (wraps mod 2^32)
    addiu   $t0, $t0, 1           # i = i + 1
    bne     $t0, $a1, p_loop      # i != n -> next element
    nop                           # required delay-slot filler

p_ret:
    jr      $ra                   # hand control back to the caller
    nop                           # required delay-slot filler