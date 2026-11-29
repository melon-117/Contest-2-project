.386
.model flat,stdcall
.stack 4096

INCLUDE Irvine32.inc
ExitProcess proto,dwExitCode:dword
PUBLIC initializeInvaders
PUBLIC saveGameRenderState
PUBLIC resetGameState
;file accesss to varibles 
PUBLIC playerX, playerY, score, highscore,lives, level, gameStatus
PUBLIC invaders, invaderX, invaderY
PUBLIC invaderXOld, invaderYOld
PUBLIC invaderAlive, invaderDirection, invaderMoveDown, invaderFullIterCount, remainingInvaders, selectedInvader
PUBLIC playerBulletSlot, playerBulletX, playerBulletY, playerBulletActive
PUBLIC playerBulletActiveOld, playerBulletXOld, playerBulletYOld
PUBLIC invaderBulletSlot, invaderBulletX, invaderBulletY, invaderBulletActive
PUBLIC invaderBulletActiveOld, invaderBulletXOld, invaderBulletYOld
PUBLIC screenWidth, screenHeight, screenLeftBound, screenRightBound, screenTopBound, screenBottomBound
.data
	; Define game state variables
	playerX DWORD 0
	playerY DWORD 0
	score DWORD 0
	highscore DWORD 0
	lives DWORD 3
	level DWORD 1
	;invaders
	invaders DWORD 15
	invaderX DWORD 15 DUP(?)
	invaderY DWORD 15 DUP(?)
	invaderXOld DWORD 15 DUP(?)
	invaderYOld DWORD 15 DUP(?)
	invaderAlive DWORD 15 DUP(1)
	invaderDirection DWORD 1 ; 1 for right, -1 for left
	invaderMoveDown DWORD 0 ; > 0 for remaining invaders to move down, 0 for stationary
	selectedInvader DWORD 0
	invaderFullIterCount DWORD 0 ; Advances 1 every full iteration of invader movement
	;player bullet
	playerBulletSlot DWORD 5 DUP(?) ;might be redundant depending on how we implement the bullet system
	playerBulletX DWORD 5 DUP(?)
	playerBulletY DWORD 5 DUP(?)
	playerBulletXOld DWORD 5 DUP(?)
	playerBulletYOld DWORD 5 DUP(?)
	playerBulletActive DWORD 5 DUP(0)
	playerBulletActiveOld DWORD 5 DUP(0)
	;invader bullet
	invaderBulletSlot DWORD 5 DUP(?) ;might be redundant depending on how we implement the bullet system
	invaderBulletX DWORD 5 DUP(?)
	invaderBulletY DWORD 5 DUP(?)
	invaderBulletXOld DWORD 5 DUP(?)
	invaderBulletYOld DWORD 5 DUP(?)
	invaderBulletActive DWORD 5 DUP(0)
	invaderBulletActiveOld DWORD 5 DUP(0)
	;screen dimensioons and boundries
	screenWidth DWORD 100
	screenHeight DWORD 30
	screenLeftBound DWORD 0
	screenRightBound DWORD 99
	screenTopBound DWORD 0
	screenBottomBound DWORD 29
	;remaining invaders and game status
	remainingInvaders DWORD 15
	gameStatus DWORD 1 ; 1 for playing, 0 for game over
	;rows and columns for invaders
	row DWORD 0
	col DWORD 0
.code 
initializeInvaders PROC USES ebx esi edi
	mov esi , 0 ; index for invaders
	mov ecx, 15 ; number of invaders to initialize
	L1:

		mov edi, esi
		shr edi, 2 ; divide index by 4 to get row and column

		; Calculate row and column based on index
		mov edx, 0 ; clear edx before division
		mov eax, edi
		mov ebx, 5 ; number of columns
		div ebx ; divide index by number of columns (5) to get row
		mov row, eax ; store row value
		mov col, edx ; store column value
		
		mov eax, col ; load column value
		imul eax, eax, 10 ; multiply column by number of rows
		add eax, 30 ; add starting position for invaders
		mov invaderX[esi], eax ; store x position

		mov eax, row ; load row value
		imul eax, eax, 3 ; multiply row by spacing
		add eax, 3 ; add starting position for invaders
		mov invaderY[esi], eax ; store y position
		
		mov invaderAlive[esi], 1 ; mark invader as alive

		add esi, 4
	loop L1
	ret
initializeInvaders ENDP

saveGameRenderState PROC USES esi edi ecx
	cld
	; Copy invaderX and invaderY
	mov esi, OFFSET invaderX
	mov edi, OFFSET invaderXOld
	mov ecx, LENGTHOF invaderX
	rep movsd

	mov esi, OFFSET invaderY
	mov edi, OFFSET invaderYOld
	mov ecx, LENGTHOF invaderY
	rep movsd

	; Copy player bullet arrays
	mov esi, OFFSET playerBulletActive
	mov edi, OFFSET playerBulletActiveOld
	mov ecx, LENGTHOF playerBulletActive
	rep movsd

	mov esi, OFFSET playerBulletX
	mov edi, OFFSET playerBulletXOld
	mov ecx, LENGTHOF playerBulletX
	rep movsd

	mov esi, OFFSET playerBulletY
	mov edi, OFFSET playerBulletYOld
	mov ecx, LENGTHOF playerBulletY
	rep movsd

	; Copy invader bullet arrays
	mov esi, OFFSET invaderBulletActive
	mov edi, OFFSET invaderBulletActiveOld
	mov ecx, LENGTHOF invaderBulletActive
	rep movsd

	mov esi, OFFSET invaderBulletX
	mov edi, OFFSET invaderBulletXOld
	mov ecx, LENGTHOF invaderBulletX
	rep movsd

	mov esi, OFFSET invaderBulletY
	mov edi, OFFSET invaderBulletYOld
	mov ecx, LENGTHOF invaderBulletY
	rep movsd
	ret
saveGameRenderState ENDP

resetGameState PROC
	; Reset player position
	mov playerX, 50
	mov playerY, 25
	; Reset score and lives
	mov score, 0
	mov lives, 3
	; Reset level and game status
	mov level, 1
	mov gameStatus, 1
	; Reset invaders
	mov remainingInvaders, 15
	mov invaderDirection, 1
	mov invaderMoveDown, 0
	mov selectedInvader, 0
	; Deactivate all player bullets
	mov playerBulletActive[0], 0
	mov playerBulletActive[4], 0
	mov playerBulletActive[8], 0
	mov playerBulletActive[12], 0
	mov playerBulletActive[16], 0
	; Deactivate all invader bullets
	mov invaderBulletActive[0], 0
	mov invaderBulletActive[4], 0
	mov invaderBulletActive[8], 0
	mov invaderBulletActive[12], 0
	mov invaderBulletActive[16], 0
	; Reinitialize invader positions
	call initializeInvaders
	ret
resetGameState ENDP
END