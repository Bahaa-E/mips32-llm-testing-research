.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $a0, 8($sp)            # Save $a0 (x)
    sw      $a1, 4($sp)            # Save $a1 (y)

    # Load absolute values of x and y into $t0 and $t1
    lw      $t0, 8($sp)            # $t0 = x
    lw      $t1, 4($sp)            # $t1 = y
    bltz    $t0, p_abs_x           # If x < 0, branch to p_abs_x
    nop
    bltz    $t1, p_abs_y           # If y < 0, branch to p_abs_y
    nop
    move    $t0, $a0               # $t0 = abs(x) (already positive)
    move    $t1, $a1               # $t1 = abs(y) (already positive)
    j       p_gcd_start            # Jump to GCD calculation
    nop

p_abs_x:
    subu    $t0, $zero, $a0        # $t0 = abs(x) = -x
    j       p_check_y
    nop

p_abs_y:
    subu    $t1, $zero, $a1        # $t1 = abs(y) = -y

p_check_y:
    bgez    $t1, p_gcd_start       # If y >= 0, proceed to GCD
    nop
    subu    $t1, $zero, $t1        # $t1 = abs(y) = -y

p_gcd_start:
    beq     $t0, $zero, p_gcd_done # If x == 0, GCD is y
    nop
    beq     $t1, $zero, p_gcd_done # If y == 0, GCD is x
    nop

p_gcd_loop:
    blt     $t1, $t0, p_swap       # If y < x, swap x and y
    nop
    subu    $t0, $t0, $t1          # x = x - y
    beqz    $t0, p_gcd_done        # If x == 0, GCD is y
    nop
    j       p_gcd_loop             # Repeat loop
    nop

p_swap:
    move    $t2, $t0               # $t2 = x
    move    $t0, $t1               # $t0 = y
    move    $t1, $t2               # $t1 = x
    j       p_gcd_loop             # Continue loop
    nop

p_gcd_done:
    beq     $t0, $zero, p_return_zero # If GCD is 0, return 0
    nop
    move    $v0, $t0               # $v0 = GCD
    j       p_restore              # Jump to restore registers
    nop

p_return_zero:
    li      $v0, 0                 # $v0 = 0

p_restore:
    lw      $ra, 12($sp)           # Restore return address
    lw      $a0, 8($sp)            # Restore $a0
    lw      $a1, 4($sp)            # Restore $a1
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop