probe:
    # Preserve $s0-$s7 (though not strictly needed for this iterative approach, 
    # we follow the requirement to preserve them if used).
    # We will use $t registers for calculations to avoid needing to save $s registers.
    
    # Kadane's Algorithm:
    # max_so_far = 0
    # current_max = 0
    # for x in array:
    #     current_max = max(0, current_max + x)
    #     max_so_far = max(max_so_far, current_max)
    
    li      $v0, 0              # max_so_far = 0
    li      $t0, 0              # current_max = 0
    li      $t1, 0              # index i = 0
    
p_loop:
    beq     $t1, $a1, p_done    # if i == length, exit
    nop
    
    sll     $t2, $t1, 2         # offset = i * 4
    addu    $t2, $t2, $a0       # address = base + offset
    lw      $t3, 0($t2)         # x = array[i]
    
    addu    $t0, $t0, $t3       # current_max += x
    
    # if current_max < 0, current_max = 0
    bgez    $t0, p_check_max
    nop
    li      $t0, 0
    
p_check_max:
    # if current_max > max_so_far, max_so_far = current_max
    ble     $t0, $v0, p_next
    nop
    move    $v0, $t0
    
p_next:
    addi    $t1, $t1, 1         # i++
    j       p_loop
    nop
    
p_done:
    jr      $ra                 # return
    nop