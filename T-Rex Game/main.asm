
INCLUDE Irvine32.inc

.data
titleMessage BYTE "================================", 0
gameTitle BYTE "        T-REX RUNNER GAME", 0
instructions BYTE "SPACE = Jump | Q = Quit", 0
quitMessage BYTE "Thanks for playing!", 0
gameOverMessage BYTE "GAME OVER! You hit a cactus.", 0
restartMessage BYTE "Press R to restart or Q to quit.", 0
finalScoreMessage BYTE "Final score: ", 0
scoreMessage BYTE "Score: ", 0
score DWORD 0
groundLine BYTE "________________________________________________________________________________", 0

line1 BYTE " 0 ", 0
line2 BYTE "/|\", 0
line3 BYTE "/ \", 0

cactus1 BYTE " | ", 0
cactus2 BYTE " | ", 0
cactus3 BYTE "/|\", 0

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

    ; Draw the initial dinosaur and cactus
    jmp drawInitial

drawInitial:
    ; Draw the ground

    mov dh, 21
    mov dl, 0
    call Gotoxy

    mov edx, OFFSET groundLine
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

    ; Erase the dinosaur at its OLD position
    mov dh, oldJumpY
    mov dl, 8
    call Gotoxy
    mov al, ' '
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

    mov dh, oldJumpY
    add dh, 2
    mov dl, 8
    call Gotoxy
    mov al, ' '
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

    mov dh, 19
    mov dl, oldCactusX
    call Gotoxy
    mov al, ' '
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

    mov dh, jumpY
    add dh, 2
    mov dl, 8
    call Gotoxy
    mov edx, OFFSET line3
    call WriteString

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

    ; Set animation speed
    mov eax, 50
    call Delay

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
