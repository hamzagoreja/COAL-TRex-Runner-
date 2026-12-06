
INCLUDE Irvine32.inc

.data
titleMessage BYTE "================================", 0
gameTitle BYTE "        T-REX RUNNER GAME", 0
instructions BYTE "SPACE = Jump | Q = Quit", 0
startPrompt BYTE "Press SPACE to Start", 0
quitMessage BYTE "Thanks for playing!", 0
gameOverMessage BYTE "GAME OVER! You hit a cactus.", 0
restartMessage BYTE "Press R to restart or Q to quit.", 0
finalScoreMessage BYTE "Final score: ", 0
scoreMessage BYTE "Score: ", 0
score DWORD 0
groundLine BYTE "________________________________________________________________________________", 0
cloud1 BYTE " .--. ", 0
cloud2 BYTE "  .--.  ", 0

; Moving ground details
groundMark BYTE "..", 0
groundX1 BYTE 30
oldGroundX1 BYTE 30
groundX2 BYTE 55
oldGroundX2 BYTE 55

; Dinosaur running animation
line3Alt BYTE "/|/ \", 0
runFrame BYTE 0
animCounter BYTE 0

; Moving cloud positions
cloudX1 BYTE 25
oldCloudX1 BYTE 25
cloudX2 BYTE 48
oldCloudX2 BYTE 48

line1 BYTE " __ ", 0
line2 BYTE "|o \", 0
line3 BYTE "/|__\", 0

cactus1 BYTE "  |  ", 0
cactus2 BYTE " _|_ ", 0
cactus3 BYTE "  |  ", 0

jumpY BYTE 18
oldJumpY BYTE 18
isJumping BYTE 0
jumpDirection BYTE 0

cactusX BYTE 70
oldCactusX BYTE 70

.code
main PROC

    startGame:
    ; Reset game variables
    mov jumpY, 18
    mov oldJumpY, 18
    mov isJumping, 0
    mov jumpDirection, 0

    mov cactusX, 70
    mov oldCactusX, 70

    mov score, 0
    mov runFrame, 0
    mov animCounter, 0

    mov cloudX1, 25
    mov oldCloudX1, 25
    mov cloudX2, 48
    mov oldCloudX2, 48

    mov groundX1, 30
    mov oldGroundX1, 30
    mov groundX2, 55
    mov oldGroundX2, 55

    ; Clear the previous screen
    call Clrscr

    mov edx, OFFSET titleMessage
    call WriteString
    call Crlf

    mov edx, OFFSET gameTitle
    call WriteString
    call Crlf

    mov edx, OFFSET titleMessage
    call WriteString
    call Crlf

    
    mov edx, OFFSET instructions
    call WriteString
    call Crlf
    call Crlf

    ; Display start prompt
    mov edx, OFFSET startPrompt
    call WriteString
    call Crlf

waitForStart:
    call ReadChar

    cmp al, ' '
    je begingame

    cmp al, 'q'
    je quitGame

    cmp al, 'Q'
    je quitGame

    jmp waitForStart

beginGame:
    call Clrscr
    jmp drawInitial

drawInitial:
    ; Draw the ground

    mov dh, 21
    mov dl, 0
    call Gotoxy

    mov edx, OFFSET groundLine
    call WriteString

    ; Draw first ground mark
    mov dh, 21
    mov dl, groundX1
    call Gotoxy
    mov edx, OFFSET groundMark
    call WriteString

    ; Draw second ground mark
    mov dh, 21
    mov dl, groundX2
    call Gotoxy
    mov edx, OFFSET groundMark
    call WriteString

    mov dh, 8
    mov dl, cloudX1
    call Gotoxy
    mov edx, OFFSET cloud1
    call WriteString

    mov dh, 10
    mov dl, cloudX2
    call Gotoxy
    mov edx, OFFSET cloud2
    call WriteString

    mov dh, jumpY
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line1
    call WriteString

    mov dh, jumpY
    inc dh
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line2
    call WriteString

    mov dh, jumpY
    add dh, 2
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line3
    call WriteString

    mov dh, 18
    mov dl, cactusX
    call Gotoxy
    mov edx, OFFSET cactus1
    call WriteString

    mov dh, 19
    mov dl, cactusX
    call Gotoxy
    mov edx, OFFSET cactus2
    call WriteString

    mov dh, 20
    mov dl, cactusX
    call Gotoxy
    mov edx, OFFSET cactus3
    call WriteString

gameLoop:

    ; Save positions from the previous frame
    mov al, jumpY
    mov oldJumpY, al

    mov al, cactusX
    mov oldCactusX, al

    ; Save the previous cloud positions
    mov al, cloudX1
    mov oldCloudX1, al
    mov al, cloudX2
    mov oldCloudX2, al

    ; Save previous ground positions
    mov al, groundX1
    mov oldGroundX1, al

    mov al, groundX2
    mov oldGroundX2, al

    ; Read keyboard without waiting
    call ReadKey
    jz updateJump

    cmp al, 'q'
    je quitGame

    cmp al, 'Q'
    je quitGame

    cmp al, ' '
    jne updateJump

    ; Start jump only if not already jumping
    cmp isJumping, 1
    je updateJump

    mov isJumping, 1
    mov jumpDirection, 0

updateJump:

    ; Update dinosaur jump position
    cmp isJumping, 1
    jne eraseOldPositions

    cmp jumpDirection, 0
    jne moveDown

    dec jumpY
    cmp jumpY, 12
    jg eraseOldPositions

    mov jumpDirection, 1
    jmp eraseOldPositions

moveDown:
    inc jumpY
    cmp jumpY, 18
    jl eraseOldPositions

    mov jumpY, 18
    mov isJumping, 0
    mov jumpDirection, 0

eraseOldPositions:

    ; Erase the first cloud

    mov dh, 8
    mov dl, oldCloudX1
    call Gotoxy
    mov al, ' ' 
    mov ecx, 7
    eraseCloud1:
        call WriteChar
        loop eraseCloud1

    ; Erase the second cloud

    mov dh, 10
    mov dl, oldCloudX2
    call Gotoxy
    mov al, ' '
    mov ecx, 9
    
    eraseCloud2:
        call WriteChar
        loop eraseCloud2

    ; Restore the first ground mark's old position
    mov dh, 21
    mov dl, oldGroundX1
    call Gotoxy
    mov al, '_'
    call WriteChar
    call WriteChar

    ; Restore the second ground mark's old position
    mov dh, 21
    mov dl, oldGroundX2
    call Gotoxy     
    mov al, '_'
    call WriteChar
    call WriteChar

    ; Erase the dinosaur at its OLD position
    mov dh, oldJumpY
    mov dl, 8
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    mov dh, oldJumpY
    inc dh
    mov dl, 8
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    mov dh, oldJumpY
    add dh, 2
    mov dl, 8
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    ; Erase cactus at its OLD position
    mov dh, 18
    mov dl, oldCactusX
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    mov dh, 19
    mov dl, oldCactusX
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    mov dh, 20
    mov dl, oldCactusX
    call Gotoxy
    mov al, ' '
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar
    call WriteChar

    ; Move the clouds to the left
    dec cloudX1
    cmp cloudX1, 1
    ja moveSecondCloud
    mov cloudX1, 70

    moveSecondCloud:
        dec cloudX2
        cmp cloudX2, 1
        ja moveCactus
        mov cloudX2, 70

    ; Move first ground mark
    dec groundX1
    cmp groundX1, 1
    ja moveSecondGround
    mov groundX1, 76

    moveSecondGround:
        ; Move second ground mark
        dec groundX2
        cmp groundX2, 1
        ja moveCactus
        mov groundX2, 76

    moveCactus:
        ; Move cactus to the left
        dec cactusX

        ; Check whether the cactus is close enough to hit the dinosaur
        cmp cactusX, 10
        ja checkCactusReset

        ; Check whether the dinosaur is low enough to hit the cactus
        cmp jumpY, 16
        jae gameOver

checkCactusReset:

    ; Reset cactus after it passes the dinosaur
    cmp cactusX, 8
    ja drawNewPositions

    mov cactusX, 70
    inc score

drawNewPositions:

    ; Draw first cloud at its new position
    mov dh, 8
    mov dl, cloudX1
    call Gotoxy
    mov edx, OFFSET cloud1
    call WriteString

    ; Draw second cloud at its new position
    mov dh, 10
    mov dl, cloudX2
    call Gotoxy
    mov edx, OFFSET cloud2
    call WriteString

    ; Draw first ground mark at its new position
    mov dh, 21
    mov dl, groundX1
    call Gotoxy
    mov edx, OFFSET groundMark
    call WriteString

    ; Draw second ground mark at its new position
    mov dh, 21
    mov dl, groundX2
    call Gotoxy
    mov edx, OFFSET groundMark
    call WriteString

    ; Draw dinosaur at its NEW position
    mov dh, jumpY
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line1
    call WriteString

    mov dh, jumpY
    inc dh
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line2
    call WriteString

   ; Draw the dinosaur's legs
    mov dh, jumpY
    add dh, 2
    mov dl, 8
    call Gotoxy

    ; Keep the normal pose while jumping
    cmp isJumping, 1
    je drawNormalLegs

    ; Select the running pose
    cmp runFrame, 0
    je drawNormalLegs

    mov edx, OFFSET line3Alt
    call WriteString
    jmp dinosaurDrawn

    drawNormalLegs:
        mov edx, OFFSET line3
        call WriteString

    dinosaurDrawn:

        ; Draw cactus at its NEW position
        mov dh, 18
        mov dl, cactusX
        call Gotoxy
        mov edx, OFFSET cactus1
        call WriteString

        mov dh, 19
        mov dl, cactusX
        call Gotoxy
        mov edx, OFFSET cactus2
        call WriteString

        mov dh, 20
        mov dl, cactusX
        call Gotoxy
        mov edx, OFFSET cactus3
        call WriteString

        ; Display the score
        mov dh, 5
        mov dl, 0
        call Gotoxy

        mov edx, OFFSET scoreMessage
        call WriteString

        mov eax, score
        call WriteDec

    
        ; Adjust game speed according to score
        mov eax, score

        cmp eax, 3
        jb speedLevel1

        cmp eax, 6
        jb speedLevel2

        cmp eax, 9
        jb speedLevel3

        ; Fastest speed
        mov eax, 20
        jmp applyDelay

    speedLevel1:
        mov eax, 50
        jmp applyDelay

    speedLevel2:
        mov eax, 40
        jmp applyDelay

    speedLevel3:
        mov eax, 30

    applyDelay:
        call Delay

        ; Do not animate running legs while jumping
        cmp isJumping, 1
        je gameLoop

        ; Change the running pose every few frames
        inc animCounter
        cmp animCounter, 3
        jb gameLoop

        mov animCounter, 0
        xor runFrame, 1

        jmp gameLoop

    gameOver:
        call Clrscr

        mov edx, OFFSET gameOverMessage
        call WriteString
        call Crlf

        mov edx, OFFSET finalScoreMessage
        call WriteString

        mov eax, score
        call WriteDec
        call Crlf

        ; Display restart instructions
        mov edx, OFFSET restartMessage
        call WriteString
        call Crlf

        ; Read the player's choice
        call ReadChar

        cmp al, 'r'
        je startGame

        cmp al, 'R'
        je startGame

        cmp al, 'q'
        je quitGame

        cmp al, 'Q'
        je quitGame

        ; Any other key exits the game
        exit

    quitGame:
        call Clrscr
        mov edx, OFFSET quitMessage
        call WriteString
        call Crlf
        exit

    main ENDP
    END main
