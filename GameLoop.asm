.386
.model flat,stdcall
.stack 4096

INCLUDE Irvine32.inc
INCLUDE SpaceGame.inc
resetLogic PROTO STDCALL
ExitProcess proto,dwExitCode:dword
TicksPerSec = 60
MSPerTick = 1000 / TicksPerSec ; 1000 ms / 60 ticks per second
ExitKey = 'q'

.data
	currTime DWORD ?
	newTime DWORD ?
	totalTick DWORD 0
	placeHolderText BYTE "Press q to Exit", 0
	consoleHandle DWORD ?
	cursorInfo DWORD 25, 0
    gameOverText BYTE "Game Over!", 0
    finalScoreText BYTE "Your final score: ", 0
    replayPromptText BYTE "Press Y to play again or N to quit...", 0
    gameWonText BYTE "YOU WIN! All Invaders have been defeated!",0
    highScoreFile BYTE "highscore.dat",0
    fileHandle DWORD ?
    bytesRead DWORD ?
    bytesWritten DWORD ?
    startTitleText BYTE "=====SPACE INVADERS=====",0
    startInstructionsText BYTE "Defend Earth from alien invasion! Use A/D or Left/Right Arrow keys to move, Spacebar to fire.",0
    startPromptText BYTE "Press any key to start...",0
.code
main PROC
    invoke GetStdHandle, -11
    ;load the high score from file
    mov highScore, 0
    mov edx, offset highScoreFile
    call OpenInputFile
    ;if the file does not exist, create it and write 0 to it
    cmp eax, -1
    je HighScoreLoaded
    ;store file handle in fileHandle variable
    mov fileHandle, eax
    mov eax, fileHandle
    mov edx, offset highscore
    mov ecx, 4
    call ReadFromFile
    ;check wheather file read failed
    jc HighScoreReadFailed
    ; make sure all 4 bytes were read
    cmp eax, 4
    jne HighScoreReadFailed
    jmp CloseHighScoreFile
    HighScoreReadFailed:
        ;if read failed, set high score to 0
        mov highscore, 0
    CloseHighScoreFile:
        mov eax, fileHandle
        call CloseFile
    HighScoreLoaded:
    invoke GetStdHandle, -11
    mov consoleHandle, eax
    invoke SetConsoleCursorInfo, consoleHandle, ADDR cursorInfo
    call clrscr
    mov eax, 11
    call SetTextColor
    mov edx, offset startTitleText
    call WriteString
    call Crlf
    call Crlf
    mov eax, 15
    call SetTextColor
    mov edx, offset startInstructionsText
    call WriteString
    call Crlf
    call Crlf
    mov eax, 14
    call SetTextColor
    mov edx, offset startPromptText
    call WriteString
    WaitForStart:
        call ReadKey
        jz WaitForStart
        mov eax, 7
        call SetTextColor
        call Clrscr
	call initializeInvaders
	mov playerX,50
	mov playerY,25
    GameLoopStart:
        mov totalTick,0
	    call GetTickCount
	    mov currTime,eax
	; while game not over
	L1:
	call GetTickCount
	mov newTime,eax ; save new time
	sub eax,currTime ; calc frame time
	add eax,totalTick ; add total tick time to frame time
	mov totalTick,eax ; save new tick time
	mov eax,newTime ; save new time as current time
	mov currTime,eax
	; Skip tick advance loop if total current ticks are less than ms per tick
	cmp totalTick,MSPerTick
	jb SkipTickAdv

	; Loop while ticks are queued
	AdvTick:
    ; Save current game state for rendering so that after it's updated
    ; the screen can be cleared using the that state before
    ; rendering the new state to avoid flickering during game logic update
    call saveGameRenderState
    
    ;clear previous explosion if active
    call ClearExplosion

    ; Read user input
	call ProcessUserInput

    ; Update game state
    call playerBulletCollision
    call invaderBulletCollision
    call updateExplosion
    cmp gameStatus, 0
    je GameOver
    cmp gameStatus, 2
    je GameWon
    call fireInvaderBullet
    call updateInvaderBullets
	call moveInvaders

    ; Clear Screen elements
    call ClearInvaders
    call ClearBullets

    ; Render game
	call DrawHud
	call DrawPlayer
	call DrawInvaders
    call DrawBullets
    call DrawExplosion

	sub totalTick,MSPerTick ; Adjust total ticks when tick complete
	cmp totalTick,MSPerTick
	jae AdvTick

	SkipTickAdv:
	; Irvine32 Sleep proc from docs: https://csc.csudh.edu/mmccullough/asm/help/
	; Sleep proc used to reduce excessive CPU usage while looping
	invoke Sleep,MSPerTick
	jmp L1

    GameOver:
        call clrscr
        mov eax, 4
        call SetTextColor
        mov edx, offset gameOverText
        call WriteString
        call playLoseSound
        jmp ShowFinalScore
    GameWon:
        call clrscr
        mov eax, 2
        call SetTextColor
        mov edx, offset gameWonText
        call WriteString
        call playWinSound
        jmp ShowFinalScore
    ShowFinalScore:
        ; Check whether the current score beats the high score
        mov eax, score
        cmp eax, highScore
        jbe DisplayFinalScore

        ; Save the new high score in memory
        mov highScore, eax
        mov edx, offset highScoreFile
        call CreateOutputFile
        ; If creating the file failed, continue to final score display
        cmp eax, -1
        je DisplayFinalScore
        ; Store file handle in fileHandle variable
        mov fileHandle, eax
        ; Write the new high score to the file
        mov eax, fileHandle
        mov edx, offset highscore
        mov ecx, 4
        call WriteToFile
        mov bytesWritten, eax ; Store the number of bytes written
        ;close the file after writing
        mov eax, fileHandle
        call CloseFile
    DisplayFinalScore:
        ; Display final score
        mov eax, 15
        call SetTextColor
        call Crlf
        mov edx, OFFSET finalScoreText
        call WriteString
        mov eax, score
        call WriteDec
        call Crlf

        ; Display replay prompt
        mov edx, OFFSET replayPromptText
        call WriteString
    ReplayPromptLoop:
        call ReadKey
        jz ReplayPromptLoop
        ;check for Y or y key
        cmp al, 'y'
        je ReplayGame
        cmp al, 'Y'
        je ReplayGame
        ;check for N or n key
        cmp al, 'n'
        je exitCurrentGame
        cmp al, 'N'
        je exitCurrentGame
        ;ignore any other key and loop back to prompt
        jmp ReplayPromptLoop
    ReplayGame:
        ;reset game state and logic
        call resetGameState
        call resetLogic
        ;clear the previous end-game screen
        mov eax, 7
        call SetTextColor
        call Clrscr
        jmp GameLoopStart
     waitForKeyPress:
        call ReadKey
        jz waitForKeyPress
        jmp exitCurrentGame
     exitCurrentGame:
        invoke ExitProcess, 0
main ENDP

ProcessUserInput PROC USES eax esi ebx ecx edx
    call ReadKey
    jz processed

    ; Exit only when q is pressed
    cmp al, ExitKey
    je exitGame

    ; Check arrow keys
    cmp ah, 4Dh
    je moveRight

    cmp ah, 4Bh
    je moveLeft

    ; Check A and D keys
    cmp al, 'd'
    je moveRight

    cmp al, 'a'
    je moveLeft

    ; Check spacebar to fire
    cmp al, ' '
    je fireBulletCheck

    jmp processed

exitGame:
    invoke ExitProcess, 0

moveRight:
    mov eax, screenRightBound
    cmp playerX, eax
    jae processed
    add playerX, 1
    jmp processed

moveLeft:
    mov eax, screenLeftBound
    cmp playerX, eax
    jbe processed
    sub playerX, 1
    jmp processed

fireBulletCheck:
    mov esi, 0
    mov ecx, 5

checkSlot:
    mov ebx, playerBulletActive[esi]
    cmp ebx, 0
    je fireBullet
    add esi, 4
    loop checkSlot
    jmp processed

fireBullet:
    mov eax, playerX
    mov ebx, playerY
    dec ebx
    mov playerBulletActive[esi], 1
    mov playerBulletX[esi], eax
    mov playerBulletY[esi], ebx
    call playShootSound
    jmp processed

processed:
    ret
ProcessUserInput ENDP
END main