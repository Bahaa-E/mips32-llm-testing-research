probe:
# ------------------------------------------------------------------
# probe($a0 = base of read-only word array, $a1 = length 0..16)
#   -> $v0 = (sum of max(0, item) over all items) mod 2^32
#
# `positive` is a helper: it may destroy every caller-saved register,
# so $ra, $a0 and $a1 are spilled into a 16-byte (8-byte-aligned)
# frame.  $s0-$s7, $fp and $gp are never touched.
# ------------------------------------------------------------------

# ---- prologue ----------------------------------------------------
        addiu   $sp, $sp, -16          # 16-byte frame: $sp stays 8-byte aligned
        sw      $ra, 12($sp)           # save caller return path
        sw      $a0,  8($sp)           # save array base
        sw      $a1,  4($sp)           # save element count
        move    $t0, $zero             # $t0 = running sum (wraps mod 2^32)
        lw      $t1,  4($sp)           # $t1 = length
        beq     $t1, $zero, p_done     # length 0 -> sum stays 0
        nop                            # explicit nop in branch delay slot
        move    $t2, $zero             # $t2 = index i = 0

# ---- body: one call to positive per element ----------------------
p_loop:
        sll     $t3, $t2, 2            # $t3 = 4*i (byte offset)
        lw      $t4,  8($sp)           # reload base (caller-saved across jal)
        addu    $t4, $t4, $t3          # $t4 = &array[i]
        lw      $a0,  0($t4)           # $a0 = item (signed word, passed as-is)
        jal     positive               # $v0 = max(0, item)
        nop                            # explicit nop in jal delay slot
        addu    $t0, $t0, $v0          # sum += max(0,item), low 32 bits kept
        addiu   $t2, $t2, 1            # ++i
        lw      $t1,  4($sp)           # reload length (caller-saved across jal)
        bne     $t2, $t1, p_loop       # loop while i != length
        nop                            # explicit nop in branch delay slot

# ---- epilogue ----------------------------------------------------
p_done:
        move    $v0, $t0               # return low 32 bits of the sum
        lw      $ra, 12($sp)           # restore caller return path
        addiu   $sp, $sp, 16           # restore 8-byte-aligned stack
        jr      $ra                    # return to caller
        nop                            # explicit nop in jr delay slot