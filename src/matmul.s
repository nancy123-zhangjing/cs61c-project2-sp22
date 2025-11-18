.globl matmul

.text
# =======================================================
# FUNCTION: Matrix Multiplication of 2 integer matrices
#   d = matmul(m0, m1)
# Arguments:
#   a0 (int*)  is the pointer to the start of m0
#   a1 (int)   is the # of rows (height) of m0
#   a2 (int)   is the # of columns (width) of m0
#   a3 (int*)  is the pointer to the start of m1
#   a4 (int)   is the # of rows (height) of m1
#   a5 (int)   is the # of columns (width) of m1
#   a6 (int*)  is the pointer to the the start of d
# Returns:
#   None (void), sets d = matmul(m0, m1)
# Exceptions:
#   Make sure to check in top to bottom order!
#   - If the dimensions of m0 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m1 do not make sense,
#     this function terminates the program with exit code 38
#   - If the dimensions of m0 and m1 don't match,
#     this function terminates the program with exit code 38
# =======================================================
# for (int i = 0; i < a1; i++) {
#	for (int j = 0; j < a5; j++) {
#		new[i*a5+j] = dot(a0,a3,a2,1,a4);//m0pos,m1pos,num,srtide1,stride2
#	}
#}
matmul:

	# Error checks
	ble a1, x0, exit_with_error3
	ble a2, x0, exit_with_error3
	ble a4, x0, exit_with_error3
	ble a5, x0, exit_with_error3
	bne a2, a4, exit_with_error3
	# Prologue
	addi sp, sp, -48
	sw s0, 0(sp)
	sw s1, 4(sp)
	sw s2, 8(sp)
	sw s3, 12(sp)
	sw s4, 16(sp)
	sw s5, 20(sp)
	sw s6, 24(sp)
	sw s7, 28(sp)
	sw s8, 32(sp)
	sw ra, 36(sp) 
	#remember to save ra for non-leaf function

	mv s0, a0 #pos1
	mv s1, a1 #height1
	mv s2, a2 #width1
	mv s3, a3 #pos2
	mv s4, a5 #width2 because width1 = height2
	mv s5, a6 # new pos
	mv s6, a2 #record width1
	mv s7, a5 # record width2
	mv s8, s3 # record pos2
	


outer_loop_start:
    beq s1, x0, outer_loop_end
	j inner_loop_start

inner_loop_start:
    beq s4, x0, inner_loop_end
	#prepare for function call
	mv a0, s0
	mv a1, s3
	mv a2, s2
	addi a3, x0, 1
	mv a4, s7
	jal dot # call dot
	sw a0, 0(s5)
    j inner_loop_continue

inner_loop_continue:
    addi s5, s5, 4 # new pos+1
	addi s4, s4, -1 # width2-1
	addi s3, s3, 4 # second arr pos + 4
	j inner_loop_start 
    
outer_loop_continue:
    addi s1, s1, -1
	slli t0, s6, 2 
	add s0, s0, t0 # next first arr pos
	j outer_loop_start
inner_loop_end:
    # end of one inner loop
    mv s4, s7 #reset s4
	mv s3, s8 #reset s3
	j outer_loop_continue 
#please figure out the loop control flow

outer_loop_end:
    lw ra, 36(sp)
    lw s8, 32(sp)
    lw s7, 28(sp)
	lw s6, 24(sp)
	lw s5, 20(sp)
	lw s4, 16(sp)
	lw s3, 12(sp)
	lw s2, 8(sp)
	lw s1, 4(sp)
	lw s0, 0(sp)
	addi sp, sp, 48
	ret

exit_with_error3:
   li a0 38
   j exit
