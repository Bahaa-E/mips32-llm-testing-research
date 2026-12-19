.text
probe:
    # Save caller-saved registers and ensure stack alignment
    addiu   $sp, $sp, -16          # Allocate 16 bytes on stack (8-byte alignment)
    sw      $ra, 12($sp)           # Save return address
    sw      $s0, 8($sp)            # Save $s0 (not strictly required but for completeness)
    sw      $s1, 4($sp)            # Save $s1 (not strictly required but for completeness)
    sw      $s2, 0($sp)            # Save $s2 (not strictly required but for completeness)

    # Load arguments into working registers
    move    $t0, $a0               # $t0 = x
    move    $t1, $a1               # $t1 = y

    # Ensure both arguments are positive (abs)
    slt     $t2, $t0, $zero        # Check if x < 0
    slt     $t3, $t1, $zero        # Check if y < 0
    movn    $t0, $t0, $t2          # If x < 0, $t0 = -$t0
    movn    $t1, $t1, $t3          # If y < 0, $t1 = -$t1

    # Handle gcd(0, 0) = 0 case
p_gcd_start:
    beq     $t0, $zero, p_gcd_zero  # If x == 0, check y
    beq     $t1, $zero, p_gcd_zero  # If y == 0, check x

    # Euclidean algorithm
p_gcd_loop:
    sltu    $t2, $t0, $t1          # Is x < y?
    movn    $t0, $t1, $t2          # If x < y, swap x and y
    subu    $t1, $t0, $t1          # y = x - y
    bnez    $t1, p_gcd_loop        # Repeat if y != 0
    nop

p_gcd_done:
    move    $v0, $t0               # Return gcd in $v0
    j       p_exit                 # Jump to exit
    nop

p_gcd_zero:
    li      $v0, 0                 # Return 0 for gcd(0, 0)
    nop

p_exit:
    # Restore saved registers and return
    lw      $s2, 0($sp)            # Restore $s2
    lw      $s1, 4($sp)            # Restore $s1
    lw      $s0, 8($sp)            # Restore $s0
    lw      $ra, 12($sp)           # Restore return address
    addiu   $sp, $sp, 16           # Deallocate stack space
    jr      $ra                    # Return to caller
    nop