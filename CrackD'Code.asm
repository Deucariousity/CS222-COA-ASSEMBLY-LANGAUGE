# Artjohn Clark Dinorog & John Esteve Butad | CS2D
# CS222: CAO Final PIT

# Story Segment:
# "You’ve deciphered the clues, and the treasure chest stands before you. But there’s one final hurdle
# the chest is locked with a combination lock. The lock has three digits, each between 1 and 9.
# There are 504 possible combinations, but only one will open the chest.
# Choose the correct keys to unlock your reward!"

.data
	title:          .asciiz "\n=== UNLOCK THE TREASURE: CAESAR CIPHER CHALLENGE  ==="
	story:		.asciiz "\nStoryline: \n- You are a treasure hunter. \n- And you successfully found the hidden treasure location."
	quest:		.asciiz "\n> Final Quest: Decode 3 encrypted messages to open the treasure chest.\n"
    	
    	hint1:          .asciiz "\nHint #1:\nEncrypted message: ghglfdwlrq\n"	
    	hint2:          .asciiz "\nHint #2:\nEncrypted message: mfwibtwp\n"	
    	hint3:          .asciiz "\nHint #3:\nEncrypted message: wlyzlclyhujl\n"	
    	hint1_clear:    .asciiz "dedication\n"
    	hint2_clear:    .asciiz "hardwork\n"
    	hint3_clear:    .asciiz "perseverance\n"

    	tries_left:     .asciiz "Tries left: "
    	guess_prompt:   .asciiz "\nGuess the Caesar shift (1 to 9): "
    	clue_low:       .asciiz "Clue: too low!\n"
    	clue_high:      .asciiz "Clue: too high!\n"
    	correct:        .asciiz "Correct shift!\n"
    	enter_message:  .asciiz "What is the message? "
    	msg_correct:    .asciiz "> Correct! You deciphered the message.\n"
    	msg_wrong:      .asciiz "> Incorrect. Try again.\n"
    	failed:         .asciiz "> Out of tries! Moving to next hint.\n"

    	ask_comb:       .asciiz "\nWhat is the three key 'shift'? (Enter them one by one)\n"
    	unlock_fail:    .asciiz "\n> Incorrect combination. You failed to unlock the treasure.\n"
    	unlock_success: .asciiz "\n> Correct combination! You opened the treasure lock!\n"
    	congrats:	.asciiz "\nCongrats! You found the hidden treasure."
    	see_inside:     .asciiz "\n> Do you want to see what's inside the treasure? (yes or no): "
    	chest:		.asciiz "\n|============= GOLDEN CHEST =============|"
    	treasure_msg:	.asciiz "\n|You have unlocked the treasure chest... | 
    	treasure_msg2:	.asciiz "\n|Inside, you find a note:		 |"
    	treasure_note:	.asciiz "\n|'True success is not found in the final | 
    	treasure_note2:	.asciiz "\n|destination, but in the journey itself.'|"
    	treasure_box:	.asciiz "\n|========================================|\n"
    	last_msg:	.asciiz "\n> The real treasure has always been your growth and perseverance."

    	input_buffer:   .space 100
    	user_response:  .space 10

.text
.globl main

main:
	li	$v0, 4
    	la	$a0, title
    	syscall
    
    	li	$v0, 4
    	la	$a0, story
    	syscall
    
    	li	$v0, 4
    	la	$a0, quest
    	syscall

    	# Hint 1
    	li      $t0, 3
    	jal     play_hint
    	move    $s0, $v1

    	# Hint 2
    	li      $t0, 5
    	jal     play_hint
    	move    $s1, $v1

    	# Hint 3
    	li      $t0, 7
    	jal     play_hint
    	move    $s2, $v1

    	# Ask for combination
    	li      $v0, 4
    	la      $a0, ask_comb
    	syscall

    	# Get first shift input
    	li      $v0, 5
    	syscall
    	move    $t1, $v0

    	# Get second shift input
    	li      $v0, 5
    	syscall
    	move    $t2, $v0

    	# Get third shift input
    	li      $v0, 5
    	syscall
    	move    $t3, $v0

    	# Compare with correct
    	bne     $t1, $s0, unlock_fail_label
    	bne     $t2, $s1, unlock_fail_label
    	bne     $t3, $s2, unlock_fail_label

    	# Unlock success
    	li      $v0, 4
    	la      $a0, unlock_success
    	syscall
    
    	li      $v0, 4
    	la      $a0, congrats
    	syscall

    	li      $v0, 4
    	la      $a0, see_inside
    	syscall

    	li      $v0, 8
    	la      $a0, user_response
    	li      $a1, 10
    	syscall

    	lb      $t4, user_response
    	li      $t5, 'y'
    	bne     $t4, $t5, exit_game

    	li      $v0, 4
    	la      $a0, chest
    	syscall
    
    	li      $v0, 4
    	la      $a0, treasure_msg
    	syscall
    
    	li      $v0, 4
    	la      $a0, treasure_msg2
    	syscall
    
    	li      $v0, 4
    	la      $a0, treasure_note
    	syscall
    
    	li      $v0, 4
    	la      $a0, treasure_note2
    	syscall
    
    	li      $v0, 4
    	la      $a0, treasure_box
    	syscall
    
    	li      $v0, 4
    	la      $a0, last_msg
    	syscall
    
    	j       exit_game

unlock_fail_label:
    	li      $v0, 4
    	la      $a0, unlock_fail
    	syscall

exit_game:
    	li      $v0, 10
    	syscall

##################################################
# FUNCTION: play_hint
# INPUT: $t0 = correct shift
# OUTPUT: $v1 = guessed shift
##################################################

play_hint:
    	addiu   $sp, $sp, -8
    	sw      $ra, 4($sp)
    	sw      $t0, 0($sp)

    	li      $t1, 5              # tries = 5

try_loop:
    	beqz    $t1, out_of_tries

    	# Show appropriate hint
    	li      $t2, 3
    	beq     $t0, $t2, show_hint1
    	li      $t2, 5
    	beq     $t0, $t2, show_hint2
    	li      $t2, 7
    	beq     $t0, $t2, show_hint3
    	j       skip_hint

show_hint1:
    	li      $v0, 4
    	la      $a0, hint1
    	syscall
    	j       skip_hint

show_hint2:
    	li      $v0, 4
    	la      $a0, hint2
    	syscall
    	j       skip_hint

show_hint3:
    	li      $v0, 4
    	la      $a0, hint3
    	syscall

skip_hint:
    	li      $v0, 4
    	la      $a0, tries_left
    	syscall

    	li      $v0, 1
    	move    $a0, $t1
    	syscall

    	li      $v0, 4
    	la      $a0, guess_prompt
    	syscall

    	li      $v0, 5
    	syscall
    	move    $t2, $v0   # user guess

    	li      $t3, 1
    	li      $t4, 9
    	blt     $t2, $t3, try_again
    	bgt     $t2, $t4, try_again

    	blt     $t2, $t0, too_low
    	bgt     $t2, $t0, too_high

    	# Correct shift
    	li      $v0, 4
    	la      $a0, correct
    	syscall

check_message:
    	li      $v0, 4
    	la      $a0, enter_message
    	syscall

    	li      $v0, 8
    	la      $a0, input_buffer
    	li      $a1, 100
    	syscall

    	# Select correct cleartext to compare
    	li      $t5, 3
    	beq     $t0, $t5, check_hint1_msg
    	li      $t5, 5
    	beq     $t0, $t5, check_hint2_msg
    	li      $t5, 7
    	beq     $t0, $t5, check_hint3_msg
    	j       incorrect_msg

check_hint1_msg:
    	la      $t6, input_buffer
    	la      $t7, hint1_clear
    	j       compare_input

check_hint2_msg:
    	la      $t6, input_buffer
    	la      $t7, hint2_clear
    	j       compare_input

check_hint3_msg:
    	la      $t6, input_buffer
    	la      $t7, hint3_clear
    	j       compare_input

compare_input:
    	lb      $t8, 0($t6)
    	lb      $t9, 0($t7)
    	beq     $t8, 0, done_compare
    	bne     $t8, $t9, incorrect_msg
    	addiu   $t6, $t6, 1
    	addiu   $t7, $t7, 1
    	j       compare_input

done_compare:
    	li      $v0, 4
    	la      $a0, msg_correct
    	syscall

    	move    $v1, $t2  # return correct shift
    	lw      $ra, 4($sp)
    	lw      $t0, 0($sp)
    	addiu   $sp, $sp, 8
    	jr      $ra

incorrect_msg:
    	li      $v0, 4
    	la      $a0, msg_wrong
    	syscall
    	j       check_message

too_low:
    	li      $v0, 4
    	la      $a0, clue_low
    	syscall
    	j       try_again

too_high:
    	li      $v0, 4
    	la      $a0, clue_high
    	syscall

try_again:
    	subi    $t1, $t1, 1
    	li      $v0, 4
    	la      $a0, msg_wrong
    	syscall
    	j       try_loop

out_of_tries:
    	li      $v0, 4
    	la      $a0, failed
    	syscall

    	li      $v1, -1
    	lw      $ra, 4($sp)
    	lw      $t0, 0($sp)
    	addiu   $sp, $sp, 8
    	jr      $ra
