probe:
    # Save caller-saved registers we will use
    subu $sp, $sp, 24
    sw   $ra,  20($sp)
    sw   $t0,  16($sp)
    sw   $t1,  12($sp)
    sw   $t2,   8($sp)
    sw   $t3,   4($sp)
    sw   $t4,   0($sp)

    # Handle length == 0: return 0
    beq  $a1, $zero, p_ret_zero
     nop

    # Initialize: distinct = 1, current = arr[0], i = 1
    li   $t0, 1               # $t0 = distinct count
    sll  $t1, $a1, 2          # $t1 = byte offset = length * 4
    addu $t1, $a0, $t1        # $t1 = end pointer
    lw   $t2, 0($a0)          # $t2 = current value
    li   $t3, 1               # $t3 = loop index i = 1

p_loop:
    # Check if i >= length; if so, we are done
    sll  $t4, $t3, 2          # $t4 = i * 4
    addu $t4, $a0, $t4        # $t4 = &arr[i]
    beq  $t4, $t1, p_done
     nop

    # Load arr[i]
    lw   $t4, 0($t4)          # $t4 = arr[i]

    # Compare arr[i] with current value
    beq  $t4, $t2, p_next
     nop

    # New distinct value found
    addiu $t0, $t0, 1         # distinct++
    move  $t2, $t4            # current = arr[i]

p_next:
    addiu $t3, $t3, 1         # i++
    j     p_loop
     nop

p_done:
    # $v0 = distinct (low 32 bits already correct)
    move  $v0, $t0
    j     p_restore
     nop

p_ret_zero:
    li   $v0, 0

p_restore:
    # Restore caller-saved registers
    lw   $ra,  20($sp)
    lw   $t0,  16($sp)
    lw   $t1,  12($sp)
    lw   $t2,   8($sp)
    lw   $t3,   4($sp)
    lw   $t4,   0($sp)
    addu $sp, $sp, 24         # restore 8-byte-aligned stack
    jr   $ra
     nop