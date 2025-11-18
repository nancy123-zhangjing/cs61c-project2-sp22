.globl relu

.text
# ==============================================================================
# FUNCTION: Performs an inplace element-wise ReLU on an array of ints
# Arguments:
#   a0 (int*) is the pointer to the array
#   a1 (int)  is the # of elements in the array
# Returns:
#   None
# Exceptions:
#   - If the length of the array is less than 1,
#     this function terminates the program with error code 36
# ==============================================================================
#void relu(int* array, int length) {
#    if (length < 1) {
#        exit_with_code(36);
#    }
#    int max = array[0];
#    int max_index = 0;
#    for (int i = 0; i < length; i++) {
#        int current_value = array[i];
#        if (current_value > max) {      
#            max = current_value;
#            max_index = i;             
#        }
#    }
#    return;
#}
relu:
    addi sp, sp, -16
	sw s0, 0(sp)
	sw s1, 4(sp)

	ble a1, x0, exit_with_error
	mv s0, a0 #list start address
	mv s1, a1 #length

loop_start:
    beq s1, x0, loop_end
	lw t0, 0(s0)
	bge t0, x0, loop_continue
	sw x0, 0(s0)

loop_continue:
    addi s0, s0, 4
	addi s1, s1, -1
	j loop_start

loop_end:
    lw s1, 4(sp)
	lw s0, 0(sp)
	addi sp, sp, 16
	# Epilogue
	ret

exit_with_error:
   li a0 36
   j exit
    
