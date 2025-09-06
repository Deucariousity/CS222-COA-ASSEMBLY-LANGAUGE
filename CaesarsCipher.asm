# things to add
# add some error in user input at the option
# it loops again if it is error
# add a "try again or exit" 

.data
	title:		.asciiz "Welcome to Caesar's Cipher"
	tagline:	.asciiz "\nTogether we will unravel the secrets of these world!"
	menu:           .asciiz "\nChoose an option:\n[1] Create an Encrypted Message\n[2] Decrypt an Encrypted Message\n> "
	prompt_shift:   .asciiz "Enter shift value (e.g., 3): "
	prompt_msg:     .asciiz "Enter your message: "
	output_encrypt: .asciiz "\nEncrypted message: "
	output_decrypt: .asciiz "\nDecrypted message: "
	newline:        .asciiz "\n"
	msg_buffer:     .space 100

.text

main:
	# Display menu
    	li $v0, 4
    	la $a0, menu
    	syscall

    	# Read user's choice
    	li $v0, 5
    	syscall
	move $t0, $v0         # $t0 = user option (1 or 2)

    	# Prompt for shift value
    	li $v0, 4
    	la $a0, prompt_shift
    	syscall

    	li $v0, 5
    	syscall
    	move $t1, $v0         # $t1 = shift value

    	# Prompt for message
    	li $v0, 4
    	la $a0, prompt_msg
    	syscall

    	li $v0, 8
    	la $a0, msg_buffer
    	li $a1, 100
    	syscall

    	# Choose Encrypt or Decrypt
    	beq $t0, 1, encrypt
    	beq $t0, 2, decrypt
    	j exit

# ---------- ENCRYPT ----------
encrypt:
    	li $v0, 4
    	la $a0, output_encrypt
    	syscall

    	la $t2, msg_buffer     # Load address of input message

enc_loop:
    	lb $t3, 0($t2)         # Load byte from message
    	beqz $t3, enc_done     # If null terminator, done

    	# Check uppercase A-Z
    	li $t4, 65             # ASCII 'A'
    	li $t5, 90             # ASCII 'Z'
    	blt $t3, $t4, check_lower
    	bgt $t3, $t5, check_lower
    	sub $t6, $t3, 65       # t6 = char - 'A'
    	add $t6, $t6, $t1      # t6 = t6 + shift
    	li $t7, 26
    	rem $t6, $t6, $t7      # t6 %= 26
    	add $t6, $t6, 65       # t6 = t6 + 'A'
    	j print_enc

check_lower:
    	li $t4, 97             # ASCII 'a'
    	li $t5, 122            # ASCII 'z'
    	blt $t3, $t4, print_raw
    	bgt $t3, $t5, print_raw
    	sub $t6, $t3, 97       # t6 = char - 'a'
    	add $t6, $t6, $t1      # t6 += shift
    	li $t7, 26
    	rem $t6, $t6, $t7
    	add $t6, $t6, 97       # t6 = t6 + 'a'
    	j print_enc

print_raw:
    	move $t6, $t3          # Leave character unchanged

print_enc:
    	li $v0, 11
    	move $a0, $t6
    	syscall

    	addi $t2, $t2, 1
    	j enc_loop

enc_done:
    	li $v0, 4
    	la $a0, newline
    	syscall
    	j exit

# ---------- DECRYPT ----------
decrypt:
    	li $v0, 4
    	la $a0, output_decrypt
    	syscall

    	la $t2, msg_buffer     # Load address of input

dec_loop:
    	lb $t3, 0($t2)
    	beqz $t3, dec_done

    	# Check uppercase A-Z
    	li $t4, 65
    	li $t5, 90
    	blt $t3, $t4, check_lower_d
    	bgt $t3, $t5, check_lower_d
    	sub $t6, $t3, 65
    	sub $t6, $t6, $t1
    	addi $t7, $zero, 26
    	blt $t6, $zero, fix_neg_u
    	j cont_dec_u

fix_neg_u:
    	add $t6, $t6, $t7

cont_dec_u:
    	rem $t6, $t6, $t7
    	add $t6, $t6, 65
    	j print_dec

check_lower_d:
    	li $t4, 97
    	li $t5, 122
    	blt $t3, $t4, print_raw_d
    	bgt $t3, $t5, print_raw_d
    	sub $t6, $t3, 97
    	sub $t6, $t6, $t1
    	li $t7, 26
    	blt $t6, $zero, fix_neg_l
    	j cont_dec_l

fix_neg_l:
    	add $t6, $t6, $t7

cont_dec_l:
    	rem $t6, $t6, $t7
    	add $t6, $t6, 97
    	j print_dec

print_raw_d:
    	move $t6, $t3

print_dec:
    	li $v0, 11
    	move $a0, $t6
    	syscall

    	addi $t2, $t2, 1
    	j dec_loop

dec_done:
    	li $v0, 4
    	la $a0, newline
    	syscall

exit:
    	li $v0, 10
    	syscall
