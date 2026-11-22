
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

	#/*used by socket.s*/
    .global ipAddress
    .global sockaddr
    .global StrServerConnect
    .global StrSentThis
    .global StrClosedSocket
    .global StrGoodBye
    .global LastInputSize
    .global LastReadSize
    .global BytesStdin


	ipAddress:    .byte 10, 227, 28, 30       # the server's Ip address
		
	sockaddr:                             # sockaddr struct (for connect syscall)
		.word 2                  			  # AF_INET
	    .byte 0x1A, 0x0B         			  # port 6667, network byte order 
	    .byte  185, 30, 166, 168 			  # 185.30.166.168
	    .quad  0 	



    StrServerConnect: .ascii "connected to server!"# 20 bytes
	StrSentThis:      .ascii "Sent This to server:"#   "
    StrClosedSocket:  .ascii "Closed Socket!      "#   "
    StrGoodBye:       .ascii "GoodBye!            "#   "
	#/*used by socket.s*/


	LastInputSize:  .quad 0                   # size of last input done by user	
	LastReadSize:    .quad 0         # size of last string read by ReadData
	BytesStdin:      .quad 0         # number of available bytes in stdin



	#/*used by irc.s*/
	timespec:							  #timespec strcut (for nanosleep syscall)
		.int 5							  #time_t     tv_sec;   /* Seconds */
		.quad 0							  #/* ... */  tv_nsec;  /* Nanoseconds [0, 999'999'999] */
		.int 0
	#/*used by irc.s*/



	#/*used by C_parser*/
    .global CurrentChannel
    .global StrPRIVMSG

	CurrentChannel: .ascii "#the-dudes               " # 25 bytes max
	StrPRIVMSG: .ascii "PRIVMSG "# 8 bytes
	#/*used by C_parser*/

.section .bss

	#/ UNITILIASED DATA /
    .global UserBuffer
    .global temp

	UserBuffer:      .skip 1024      # buffer to store user input 

	temp:            .skip 8  # used for general use in functions, should be initilised inside function and not reused
	
    .global DataBuffer
	DataBuffer:      .skip 1024      # buffer to store data received from server
	
    .global SocketFd
	SocketFd:        .skip 8         # the socket file descriptor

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
		
			




