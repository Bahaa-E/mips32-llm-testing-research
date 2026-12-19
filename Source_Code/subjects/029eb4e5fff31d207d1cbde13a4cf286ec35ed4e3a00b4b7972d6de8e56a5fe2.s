# ---------------------------------------------------------------------
# probe: 1 if the signed word array a[0..$a1-1] is nondecreasing, else 0
#   in :  $a0 = base address of the (read-only) word array
#         $a1 = element count, 0 .. 16
#   out:  $v0 = low 32 bits of the answer (1 = nondecreasing, 0 = not)
#
# Clobbers only caller-saved temporaries ($v0, $t0-$t3).
# $s0-$s7, $fp and $gp are never written, so they are preserved.
# $sp is never written, so the 8-byte-aligned stack is left untouched,
# and the return path is the plain $ra jump below.
# ---------------------------------------------------------------------
probe:
        li      $v0, 1                  # assume "nondecreasing" until proven false
        li      $t0, 0                  # $t0 = i (element index)
        li      $t1, 0                  # $t1 = previous element (unused if len <= 1)

        ble     $a1, 1, p_probe_done    # length 0 or 1 is trivially nondecreasing
        nop                             # delay-slot filler after branch

        lw      $t1, 0($a0)             # prev = a[0]

p_probe_loop:
        addi    $t0, $t0, 1             # i = i + 1
        sll     $t2, $t0, 2             # byte offset = 4 * i
        add     $t2, $a0, $t2           # address of a[i]
        lw      $t3, 0($t2)             # cur = a[i]

        ble     $t1, $t3, p_probe_next  # prev <= cur : order still OK
        nop                             # delay-slot filler after branch

        li      $v0, 0                  # prev > cur : not nondecreasing
        j       p_probe_done            # early exit
        nop                             # delay-slot filler after jump

p_probe_next:
        move    $t1, $t3                # prev = cur
        blt     $t0, $a1, p_probe_loop  # i < length ? keep scanning
        nop                             # delay-slot filler after branch

p_probe_done:
        jr      $ra                     # no frame was created, nothing to restore
        nop                             # delay-slot filler after jump