# ---------------------------------------------------------------------------
# probe  --  signed nondecreasing test for a read-only word array
#
#   in :  $a0 = base address of arr[0..$a1-1]   (never written)
#         $a1 = length, 0 .. 16
#   out:  $v0 = 1  if arr[0] <= arr[1] <= ... <= arr[n-1]  (signed compare)
#         $v0 = 0  otherwise
#
#   Clobbers only caller-saved temporaries ($t0-$t4) and $v0.
#   $s0-$s7, $fp, $gp, $sp and $ra are left exactly as received, so the
#   8-byte-aligned stack and the caller return path are automatically intact.
#   No stack frame is created, hence none needs to be torn down.
# ---------------------------------------------------------------------------
probe:
        li      $v0, 1                   # start optimistic (n==0 is nondecreasing)
        blez    $a1, p_ret               # length 0 (or degenerate) -> vacuously true
        nop

        li      $t0, 1                   # i = 1, index of element under test
        lw      $t2, 0($a0)              # prev = arr[0]

p_loop:
        beq     $t0, $a1, p_ret          # i reached n -> all pairs checked
        nop

        sll     $t1, $t0, 2              # byte offset = 4*i
        add     $t1, $a0, $t1            # &arr[i]
        lw      $t3, 0($t1)              # cur = arr[i]

        slt     $t4, $t3, $t2            # signed: cur < prev ?
        bne     $t4, $zero, p_false      # strict decrease found -> answer 0
        nop

        move    $t2, $t3                 # prev = cur
        addi    $t0, $t0, 1              # i++
        b       p_loop
        nop

p_false:
        li      $v0, 0                   # not nondecreasing

p_ret:
        jr      $ra                      # return to caller (ra untouched)
        nop