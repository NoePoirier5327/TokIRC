
.intel_syntax noprefix

# this code was written by Felsner Felipe on 2026
# this is a simple IRC application written in pure x86
# it uses linux syscalls

.include "./macros_GAS.s"

# stdinout
.extern GetSizeTerminal
.extern ClearTerminal
.extern ReadUserInput
.extern PrintData

#error.s
.extern CloseIfError
.extern WriteErrorNoAddress
.extern WriteErrorCheck
.extern SocketErrorCheck
.extern ConnectErrorCheck

# socket.s
.extern CreateSocket
.extern ConnectToAddress
.extern ReceiveData
.extern ReadData
.extern CloseSocket
.extern WriteToServer

# C_parser
.extern ParseInput
.extern ParseInput
.extern FormatPRIVMSG

# S_parser
.extern ParseServerResponse
.extern AutoPong
.extern SendResponseToServer

# args.s
.extern ReadArgs
.extern PrintHelpInfo
.extern IpToAdress
.extern StrToNumber


# VARIABLES/DATA

.section .data

	#/ INITILIASED DATA /


	variable:     .quad 0                     # debug variable

    .global LastInputSize
    .global LastReadSize
    .global BytesStdin
	LastInputSize:  .quad 0                   # size of last input done by user	
	LastReadSize:    .quad 0         # size of last string read by ReadData
	BytesStdin:      .quad 0         # number of available bytes in stdin


	#/*used by irc.s*/
	timespec:							  #timespec strcut (for nanosleep syscall)
		.int 5							  #time_t     tv_sec;   /* Seconds */
		.quad 0							  #/* ... */  tv_nsec;  /* Nanoseconds [0, 999'999'999] */
		.int 0
	#/*used by irc.s*/

.section .bss

	#/ UNITILIASED DATA /
    .global UserBuffer
    .global temp

	UserBuffer:      .skip 1024      # buffer to store user input 

	temp:            .skip 8  # used for general use in functions, should be initilised inside function and not reused
	
    .global DataBuffer
	DataBuffer:      .skip 1024      # buffer to store data received from server
	
	#used by GetSizeTerminal
    .global PosReportBuffer

    .global FirstNumber
	FirstNumber:     .skip 30		   # number string given by report
    .global SecondNumber
	SecondNumber:    .skip 3         #               "

# LABELS/FUNCTIONS

.section .text
.global _start 
		
#   / MAIN /

	_start:

	    #call GetSizeTerminal

		#clean terminal
		call ClearTerminal

		call ReadArgs
		
		#connect to server
		call CreateSocket
		call ConnectToAddress

		#wait for the connection to be really open
		nanosleep timespec, 0

		.loop:	

			#treat user input
			call ParseInput

			#see if server sent anything
			call ReceiveData
			call AutoPong
	
			mov rax, [LastReadSize]
			cmp rax,0
			je .loop
			
			call PrintData
				
			jmp .loop
		
			




