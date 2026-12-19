probe:
# ------------------------------------------------------------------
# probe : sum of a0[0 .. a1-1] modulo 2^32
#   in  : $a0 = base address of read-only word array
#         $a1 = element count, 0 <= $a1 <= 16
#   out : $v0 = low 32 bits of the sum
#   side effects: none.  $s0-$s7, $fp, $gp are never written,
#                 $sp is restored to its 8-byte-aligned entry value,
#                 and control returns through $ra.
# Only caller-saved temporaries ($t0-$t3) are used, so no
# callee-saved storage is required; the tiny frame below exists only
# to keep the return path explicit and the stack discipline visible.
# ------------------------------------------------------------------

        addiu   $sp, $sp, -8          # open 8-byte frame (keeps $sp 8-aligned)
        sw      $ra, 4($sp)           # save caller return path
        sw      $fp, 0($sp)           # save frame pointer

        move    $v0, $zero            # accumulator = 0 (wraps mod 2^32)
        move    $t0, $zero            # index i = 0

        beq     $a1, $t0, p_probe_done    # length 0 -> sum is 0
        nop                           # delay slot

p_probe_loop:
        sll     $t1, $t0, 2           # byte offset = i * 4
        add     $t2, $a0, $t1         # address of element i
        lw      $t3, 0($t2)           # load signed element (sign-extended)
        addu    $v0, $v0, $t3         # unsigned add: result is sum mod 2^32
        addiu   $t0, $t0, 1           # i = i + 1
        bne     $t0, $a1, p_probe_loop
        nop                           # delay slot

p_probe_done:
        lw      $fp, 0($sp)           # restore frame pointer
        lw      $ra, 4($sp)           # restore return address
        addiu   $sp, $sp, 8           # close frame, $sp back to entry value
        jr      $ra                   # return to caller
        nop                           # delay slot