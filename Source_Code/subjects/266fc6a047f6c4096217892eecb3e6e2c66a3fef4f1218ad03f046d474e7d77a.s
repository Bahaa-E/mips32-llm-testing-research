# probe: Maximum subarray sum (empty allowed, so min result is 0)
# $a0 = base address of word array (read-only)
# $a1 = length (0 to 16)
# Returns: $v0 = maximum sum over all contiguous subarrays (empty allowed)
# Preserves: $s0-$s7, $fp, $gp; stack 8-byte aligned on return

probe:
    # Prologue: save $ra and $fp, allocate 48-byte frame (8-byte aligned)
    addiu   $sp, $sp, -48
    sw      $ra, 44($sp)
    sw      $fp, 40($sp)
    addiu   $fp, $sp, 8

    # If length <= 0, return 0 (empty subarray)
    blez    $a1, p_.ret_zero
    nop

    # Initialize:
    #   $t0 = current_sum (running Kadane sum, reset to 0 when negative)
    #   $t1 = best_sum (maximum seen so far)
    #   $t2 = loop index i
    #   $t3 = loaded array element
    #   $t4 = temp for comparison
    li      $t0, 0           # current_sum
    li      $t1, 0           # best_sum (empty subarray = 0)
    li      $t2, 0           # i = 0

p_.loop:
    # Load array[i] into $t3
    sll     $t4, $t2, 2
    addu    $t4, $t4, $a0
    lw      $t3, 0($t4)

    # current_sum = current_sum + array[i]
    addu    $t0, $t0, $t3

    # If current_sum < 0, reset to 0
    bgez    $t0, p_.no_reset
    nop
    li      $t0, 0

p_.no_reset:
    # If current_sum > best_sum, best_sum = current_sum
    blez    $t0, p_.no_update
    nop
    # Check: is current_sum > best_sum?
    slt     $t4, $t1, $t0
    beq     $t4, $zero, p_.no_update
    nop
    move    $t1, $t0

p_.no_update:
    # i++
    addiu   $t2, $t2, 1

    # Loop while i < length
    blt     $t2, $a1, p_.loop
    nop

    # Result is in $t1
    j       p_.done
    nop

p_.ret_zero:
    li      $t1, 0

p_.done:
    move    $v0, $t1

    # Epilogue: restore $fp, $ra, deallocate frame
    lw      $fp, 40($sp)
    lw      $ra, 44($sp)
    addiu   $sp, $sp, 48
    jr      $ra
    nop