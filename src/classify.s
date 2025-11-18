.globl classify

.text
# =====================================
# COMMAND LINE ARGUMENTS
# =====================================
# Args:
#   a0 (int)        argc
#   a1 (char**)     argv
#   a1[1] (char*)   pointer to the filepath string of m0
#   a1[2] (char*)   pointer to the filepath string of m1
#   a1[3] (char*)   pointer to the filepath string of input matrix
#   a1[4] (char*)   pointer to the filepath string of output file
#   a2 (int)        silent mode, if this is 1, you should not print
#                   anything. Otherwise, you should print the
#                   classification and a newline.
# Returns:
#   a0 (int)        Classification
# Exceptions:
#   - If there are an incorrect number of command line args,
#     this function terminates the program with exit code 31
#   - If malloc fails, this function terminates the program with exit code 26
#
# Usage:
#   main.s <M0_PATH> <M1_PATH> <INPUT_PATH> <OUTPUT_PATH>
classify:
    #Prologue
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
	sw s9, 36(sp)
	sw s10, 40(sp)
	sw ra, 44(sp)

    li t0, 5
	bne t0, a0, INCORRECT_ARGS
    mv s10, a2 # record print mode
    mv s0, a1 
	#malloc for rows and columns
	li a0, 24
	jal malloc
	beq a0, x0 , MALLOC_FAIL
	mv s1, a0 # the address that put the number of rows and columns
	# Read pretrained m0
    lw a0, 4(s0)
	mv a1, s1 #m0 row
	addi a2, s1, 4#m0 column
	jal read_matrix
	mv s2, a0 # the address of m0 in memory

	# Read pretrained m1
    lw a0, 8(s0)
	addi a1, s1, 8 #m1 row
	addi a2, s1, 12 #m1 column
	jal read_matrix
	mv s3, a0 # the address of m1 in memory

	# Read input matrix
    lw a0, 12(s0)
	addi a1, s1, 16 # input row
	addi a2, s1, 20 # input column
	jal read_matrix
	mv s4, a0 # the address of input matrix in memory

	# Compute h = matmul(m0, input)
    #malloc for h
	lw t0, 0(s1) # m0 row
	lw t1, 20(s1) # input column
	mul t2, t0, t1
	mv s6, t2 # record total number of elements in h
	slli t2, t2, 2 # byte to malloc
	mv a0, t2
	jal malloc
	beq a0, x0, MALLOC_FAIL
	mv s5, a0 # address that we malloc for h in memory
	
	mv a0, s2
	lw a1, 0(s1)
	lw a2, 4(s1)
	mv a3, s4
	lw a4, 16(s1)
	lw a5, 20(s1)
	mv a6, s5
	jal matmul

	# Compute h = relu(h)
	mv a0, s5
    mv a1, s6
	jal relu

	# Compute o = matmul(m1, h)
    #malloc for o
	lw t0, 8(s1) #m1 row
	lw t1, 20(s1) # h column
    mul t2, t0, t1
    mv s7, t2 # record total number of elements in o
	slli t2, t2, 2
	mv a0, t2
	jal malloc
	beq a0, x0, MALLOC_FAIL
	mv s8, a0 # address that we malloc for o in memory
    
	mv a0, s3
	lw a1, 8(s1)
	lw a2, 12(s1)
	mv a3, s5
	lw a4, 0(s1)
	lw a5, 20(s1)
	mv a6, s8
    jal matmul

	# Write output matrix o
    lw a0, 16(s0)
	mv a1, s8
	lw a2, 8(s1)
	lw a3, 20(s1)
	jal write_matrix

	# Compute and return argmax(o)
    mv a0, s8
	mv a1, s7
	jal argmax
	mv s9, a0

	# If enabled, print argmax(o) and newline
    bne s10, x0, SKIP_PRINT

	mv a0, s9
	jal print_int

	li a0, '\n'
	jal print_char

SKIP_PRINT:
    mv a0, s2 #free m0
	jal free

	mv a0, s3 #free m1
	jal free

	mv a0, s4 # free input
	jal free

	mv a0, s5 # free h
	jal free

	mv a0, s8 # free o
	jal free

	mv a0, s1 # free memory we malloc for rows and columns
	jal free

	mv a0, s9

	# Epilogue
	lw ra, 44(sp)
	lw s10, 40(sp)
	lw s9, 36(sp)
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
INCORRECT_ARGS:
    li a0, 31
    j exit	

MALLOC_FAIL:
    li a0, 26
    j exit
