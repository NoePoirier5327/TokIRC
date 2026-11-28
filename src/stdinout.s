
.intel_syntax noprefix

# this code was written by Felsner Felipe on 2026
# this is a simple IRC application written in pure x86
# it uses linux syscalls

# this file defines functions that mess with stdin or stdout

.global GetSizeTerminal
.global ClearTerminal
.global ReadUserInput
.global PrintData

.section .data

    UserChar: .byte 0 #char used by ReadUserInput

	StrEscapeStart:   .byte 0x1b,'['
	StrEscapeMiddle:  .ascii "}#{"
	StrEscapeEnd:     .byte 'B'
	StrZero:          .byte '0'
    
    StrGoDown999Cursor:  .byte 0x1b,'[','9','9','9','B' # 6 bytes
    StrGoUp1Cursor:   .byte 0x1b,'[','1','A' 			# 4 bytes
    StrNewLine:       .byte 10
    StrGoRight999Cursor: .byte 0x1b,'[','9','9','9','C' # 6 bytes
    StrPosReport:     .byte 0x1b,'[','6','n'         # 4 bytes
    StrClearLine:     .byte	0x1b,'[','2','K'	     # 4 bytes
    StrClearScreen:   .byte 0x1B, 0x5B, 0x32, 0x4A   # 4 bytes
    StrHomePos:       .byte 0x1b,'[','H'             # 3 bytes
    StrClearBehind:   .byte 0x1b,'[','1','J'         # 4 bytes
    StrStorePos:      .byte 0x1b,' ','7'             # 3 bytes
    StrLoadPos:       .byte 0x1b,' ','8'             # 3 bytes

    #colors
    StrColorFBlack:   .byte 0x1B,'[','3','0','m'
    StrColorFRed:     .byte 0x1B,'[','3','1','m'
    StrColorFBGreen:  .byte 0x1B,'[','3','2','m'
    StrColorFYellow:  .byte 0x1B,'[','3','3','m'
    StrColorFBlue:    .byte 0x1B,'[','3','4','m'
    StrColorFMagenta: .byte 0x1B,'[','3','5','m'
    StrColorFCyan:    .byte 0x1B,'[','3','6','m'
    StrColorFWhite:   .byte 0x1B,'[','3','7','m'

	StrColorBBlack:   .byte 0x1B,'[','4','0','m'
    StrColorBRed:     .byte 0x1B,'[','4','1','m'
    StrColorBBGreen:  .byte 0x1B,'[','4','2','m'
    StrColorBYellow:  .byte 0x1B,'[','4','3','m'
    StrColorBBlue:    .byte 0x1B,'[','4','4','m'
    StrColorBMagenta: .byte 0x1B,'[','4','5','m'
    StrColorBCyan:    .byte 0x1B,'[','4','6','m'
    StrColorBWhite:   .byte 0x1B,'[','4','7','m'
    
    StrColorReset:    .byte 0x1B,'[','0','m'
   
.section .bss

	OriginalTerminalSettings: .skip 60# settings for the terminal given by ioctl 
	TerminalSettings: .skip 60       # settings for the terminal used by ioctl 
	PosReportBuffer: .skip 10        # used for getting terminal dimensions

	FirstNumber:     .skip 30		   # number string given by report
	SecondNumber:    .skip 3         #               "

#function defintions
.section .text

GetSizeTerminal:
# function that manually stores the size of the terminal
# this function should be ran periodicly to account to dimention changes of modern terminal
# emulators

	# THIS FUNCTION IS THE BAIN OF MY EXISTENCE
	# IT DOES NOT WANT TO FOLLOW GOD'S RULE
	# MAY YOU BE WARNED IF YOU SHALL MODIFY 
	# THIS CODE! NOTHING AFTER THIS LINE IS
	# SACRED...
	#----------------------------------------------------------------------------------

	#these 3 lines were written by an LLM i do not fully understand how they work
	ioctl 0, 0x5401, OriginalTerminalSettings
	ioctl 0, 0x5401, TerminalSettings
	and DWORD PTR [rip + TerminalSettings + 12], ~(2 | 8)
	ioctl 0, 0x5402, TerminalSettings

	write 1, StrGoDown999Cursor,  6 # move to bottom right corner
	write 1, StrGoRight999Cursor, 6

	write 0, StrPosReport, 4 # ask for position

	read 0, PosReportBuffer,10 # read report

	xor rdx,rdx
	lea rdx, [ rip + PosReportBuffer ] # skip "ESC["
	add rdx, 2 

	mov rdi, 0 # i variable
	.LoopSemiColon: #logical while loop starts at 0 stops when buffer[rdi+i] = ';'
		cmp BYTE PTR [ rdx + rdi ], ';'  # if buffer[rdi+i] = ';'      ;X[DDD;DDDR
		jne .Continue1

			# FOUND ';'
		
			add rdx,rdi	# set index to ';'+1s place
			inc rdx
			xor rdi,rdi	# reset i
			jmp .EndLoopSemiColon
			
		.Continue1:

		#put number char in FirstNumber
		lea rcx, [rip + FirstNumber]
		add rcx, rdi

		mov al, [ rdx + rdi ]
		
		mov [rcx], al

		#next i value
		inc rdi
		jmp .LoopSemiColon

	.EndLoopSemiColon:
	
	.LoopR: #logical while loop starts at 0 stops when buffer[rdi+i] = 'R'
			cmp BYTE PTR [ rdx + rdi ], 'R'  # if buffer[rdi+i] = 'R'
			je .FoundR
			jne .Continue2
			.FoundR:
	
				add rdx,rdi	# set index to 'R's place
				xor rdi,rdi	# reset i
				jmp .EndLoopR
				
			.Continue2:

	
			#put number char in SecondNumber
			lea rcx, [rip + SecondNumber]
			add rcx, rdi
	
			mov al, [ rdx + rdi ]
			
			mov [rcx], al
	
			#next i value
			inc rdi
			jmp .LoopR
	
	.EndLoopR:

	#these 2 lines were written by an LLM i do not fully understand how they work
	
	ioctl 0, 0x5402, OriginalTerminalSettings
	
	ret
	

ClearTerminal:
#function that prints ainsi escape to clean terminal

	write 1, StrClearScreen, 4

ReadUserInput:
# function that reads input from the user

	#test if there is info available in stdin
	ioctl 0 , 0x541B , BytesStdin   #this return number of character aavailable in stdin btw
	mov rax, [BytesStdin]
	cmp rax, 0
	jle .Return
	jmp .Read

	# info unavailable
	.Return: 						
		ret

	# info available
	.Read: 			

        lea r10, [rip + UserBuffer]
        
        xor rax,rax
        mov [LastInputSize], rax
    
        .ReadLoop:
            
            push r10
		    read 0, UserChar, 1  
            pop r10

            dec QWORD PTR [BytesStdin]
            inc QWORD PTR [LastInputSize]

            mov al, [UserChar]
            cmp al, '\n'
            je .endLoop            

                mov [r10], al    
                inc r10
                jmp .ReadLoop

        .endLoop:
        mov [r10], al    

		ret 
	

PrintData:
# function to print server data to user

	write 1,StrGoUp1Cursor,4
	write 1,StrGoRight999Cursor,6
	write 1,StrNewLine,1
	#write 1,StrClearLine,4

	write 1, StrColorFYellow, 5 # color
	write 1, DataBuffer, [LastReadSize]  #print data to console
	write 1, StrColorReset,5
	call CloseIfError

	#write 1, StrGoDown999Cursor, 6
	#write 1,StrClearLine,4	

	ret


