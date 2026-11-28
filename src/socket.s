.intel_syntax noprefix
# this code was written by Felsner Felipe on 2026
# this is a simple IRC application written in pure x86
# it uses linux syscalls

# this file defines socket and networking functions 

# global functions
.global CreateSocket
.global ConnectToAddress
.global ReceiveData
.global ReadData
.global WriteToServer
.global CloseSocket

#global variables
.global ipAddress
.global sockaddr

# external functions
.extern SocketErrorCheck
<<<<<<< HEAD
=======
.extern ConnectErrorCheck
.extern CloseIfError
.extern WriteErrorCheck

#external variables
.extern StrColorReset
.extern StrColorFBlue
.extern UserBuffer
.extern LastInputSize
.extern DataBuffer
.extern LastReadSize

.section .data

    StrServerConnect: .ascii "connected to server!"# 20 bytes
	StrSentThis:      .ascii "Sent This to server:"#   "
    StrClosedSocket:  .ascii "Closed Socket!      "#   "
    StrGoodBye:       .ascii "GoodBye!            "#   "

	ipAddress:    .byte 10, 227, 28, 30       # the server's Ip address

	sockaddr:                             # sockaddr struct (for connect syscall)
		.word 2                  			  # AF_INET
	    .byte 0x1A, 0x0B         			  # port 6667, network byte order 
	    .byte  185, 30, 166, 168 			  # 185.30.166.168
	    .quad  0 	

.section .bss

    # the socket file descriptor
	SocketFd:        .skip 8    

.section .text

CreateSocket:
# this function opens a socket

	socket 2, 1, 0               # create AF_INET sock_stream socket
	call SocketErrorCheck

	mov [SocketFd],rax           #store the socket's fd

	ret

ConnectToAddress:
# this function tries to connect to a server address pointed to by the sockaddr struct

	
	connect [SocketFd], sockaddr, 16  #connect to server and call CloseIfError on error
	call ConnectErrorCheck

	write 1, StrServerConnect, 20     #for DEBUG

	ret

ReceiveData:
# this function receives data from open server socket using recv syscall and stores it in DataBuffer

	
	recv [SocketFd], DataBuffer, 1024, 0x40  #receive data using recv syscall with MSG_DONTWAIT flag

	# to avoid error when recv returns -1 
	cmp rax, 0 
	jl .zero
	jb .update
	
	.update:
	
		mov [LastReadSize], rax
		ret

	.zero:

		xor rax, rax
		mov [LastReadSize], rax
		ret

ReadData:

	read [SocketFd], DataBuffer, 1024   #receive data with read syscall
	mov [LastReadSize], rax
	call CloseIfError
	ret


WriteToServer:

	lea rax, [rip+UserBuffer]               					#compare the last input char to '\n'
	add rax, [LastInputSize]
	dec rax
	
	mov dl, BYTE PTR [rax]									# put last char in rsi
	
	cmp dl, 10
	je .write
	jne .notWrite
	
	.write:
		
		write [SocketFd], UserBuffer, [LastInputSize] 	# write whole buffer to server
		call WriteErrorCheck

		#for DEBUG
		write 1, StrColorFBlue, 5
		write 1, StrSentThis, 20 						
		write 1, UserBuffer, [LastInputSize]
		write 1, StrColorReset, 4

		xor rax, rax                                    #zero LastInputSize
		mov [LastInputSize], rax
		
		ret
		
	.notWrite:
		
		ret  											# do nothing
	

CloseSocket:

	#close socketFd
	close [SocketFd]

	write 1, StrClosedSocket, 20

	ret 
