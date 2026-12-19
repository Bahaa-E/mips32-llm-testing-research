probe:
# ------------------------------------------------------------------
# probe : sum of a read-only word array, modulo 2^32
#
#   in :  $a0 = base address of the word array (read-only)
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the running sum
#
#   Clobbers only caller-saved temporaries ($t0-$t3, $v0), so
#   $s0-$s7, $fp, $gp, $ra and the 8-byte-aligned $sp are never
#   modified and therefore need no save/restore.  No stack frame is
#   created, so the caller's stack and return path are untouched.
#   Every control transfer is followed by an explicit nop so the
#   routine behaves identically with or without delay-slot
#   simulation (QtSPIM / MARS).
# ------------------------------------------------------------------

    move  $v0, $zero            # accumulator = 0 (low 32 bits)
    move  $t0, $zero            # i = 0 (word index)

    beq   $a1, $t0, p_probe_ret # length 0 -> result is 0
    nop                         # delay-slot filler

p_probe_loop:
    sll   $t1, $t0, 2           # byte offset = i * 4
    addu  $t2, $a0, $t1         # address of a[i]
    lw    $t3, 0($t2)           # load element (signed word, read-only)
    addu  $v0, $v0, $t3         # wrap-around add: keeps low 32 bits
    addiu $t0, $t0, 1           # i = i + 1
    bltu  $t0, $a1, p_probe_loop # unsigned: continue while i < length
    nop                         # delay-slot filler

p_probe_ret:
    jr    $ra                   # return to caller, result in $v0
    nop                         # delay-slot filler