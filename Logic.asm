.386
.model flat,stdcall
.stack 4096
INCLUDE Irvine32.inc
INCLUDE SpaceGame.inc
INCLUDELIB Winmm.lib
PUBLIC resetLogic
ExitProcess proto,dwExitCode:dword

; Documentation for sound effects: https://learn.microsoft.com/en-us/previous-versions/dd743680(v=vs.85)
PlaySound PROTO,
	pszSound:PTR BYTE,
	hmod:DWORD,
	fdwSound:DWORD

SND_NOSTOP EQU 0010h
SND_ASYNC EQU 0001h
SND_ALIAS EQU 00010000h
SND_RESOURCE EQU 00040005h
SND_FILENAME EQU 00020000h

.data
bulletCount dword 0
invaderCount dword 0
invaderFireCounter dword 0
bestShooterOffset dword 0
bestShooterY dword 0
currentFireColumn dword 0 
rowsToCheck dword 0

invaderMoveSound byte "assets/audio/invader_move.wav",0
invaderDeathSound byte "assets/audio/invader_death.wav",0
playerShootSound byte "assets/audio/player_shoot.wav",0
winSound byte "assets/audio/game_win.wav",0
loseSound byte "assets/audio/game_over.wav",0

.code
playerBulletCollision PROC USES eax ebx ecx edx esi edi ebp
	; Check for collision between player bullets and invaders
	mov esi, 0 ; index for player bullets
	mov bulletCount, 5 ; number of player bullets to check
	PlayerBulletloops:
		cmp bulletCount, 0
		jle Done
		mov ecx, playerBulletActive[esi] ; check if player bullet is active
		cmp ecx, 0
		je SkipPlayerBullet ; if not active, skip collision check
		mov eax, playerBulletX[esi] ; get player bullet X position
		mov ebx, playerBulletY[esi] ; get player bullet Y position
		; Check collision with invaders
		mov edi, 0 ; index for invaders
		mov invaderCount, 15 ; number of invaders to check
		InvaderLoop:
			mov ecx, invaderAlive[edi] ; check if invader is alive
			cmp ecx, 0
			je SkipInvaderCollision ; if not alive, skip collision check
			mov ecx, invaderX[edi] ; get invader X position
			mov ebp, invaderY[edi] ; get invader Y position
			; Check if bullet and invader occupy the same position
			cmp eax, ecx ; compare bullet X with invader X
			jb SkipInvaderCollision

			add ecx, 4 ; invader width is 4
			cmp eax, ecx ; compare bullet Y with invader Y
			ja SkipInvaderCollision

			inc ebp ; invader height is 1
			cmp ebx, invaderY[edi] ; compare bullet Y with invader Y
			jb SkipInvaderCollision
			cmp ebx, ebp ; compare bullet Y with invader bottom Y
			ja SkipInvaderCollision
			; Collision detected: deactivate bullet and invader
			mov eax, invaderX[edi]
			mov explosionX, eax
			mov eax, invaderY[edi]
			mov explosionY, eax
			mov explosionActive, 1
			mov explosionTimer, 10 ; set explosion timer to 10 ticks
			mov playerBulletActive[esi], 0 ; deactivate bullet
			mov invaderAlive[edi], 0 ; deactivate invader
			; play invader death sound
			invoke PlaySound, OFFSET invaderDeathSound, NULL, SND_FILENAME OR SND_ASYNC
			; Update score or other game states
			add score, 10 ; increase score by 10
			dec remainingInvaders
			cmp remainingInvaders, 0
			jne nextPlayerBullet
			mov gameStatus, 2
			jmp nextPlayerBullet
			SkipInvaderCollision:
				add edi, 4
				sub invaderCount, 1  
				cmp invaderCount, 0
				jg InvaderLoop
		SkipPlayerBullet:
			jmp nextPlayerBullet
		nextPlayerBullet:
			add esi, 4
			sub bulletCount, 1
			cmp bulletCount, 0
			jg PlayerBulletloops
		Done:
			ret
		
playerBulletCollision ENDP
invaderBulletCollision PROC USES eax ebx ecx edx esi edi ebp
	; Check for collision between invader bullets and player
	mov esi, 0 ; index for invader bullets
	mov bulletCount, 5 ; number of invader bullets to check
	InvaderBulletloops:
		cmp bulletCount, 0
		jle DoneInvader
		mov ecx, invaderBulletActive[esi] ; check if invader bullet is active
		cmp ecx, 0
		je nextInvaderBullet ; if not active, skip collision check
		mov eax, invaderBulletX[esi] ; get invader bullet X position
		mov ebx, invaderBulletY[esi] ; get invader bullet Y position
		; Check collision with player
		mov ecx, playerX ; get player X position
		mov edx, playerY ; get player Y position
		cmp eax, ecx ; compare bullet X with player X
		jb nextInvaderBullet
		add ecx, 2 ; player width is 2
		cmp eax, ecx ; compare bullet Y with player Y
		ja nextInvaderBullet
		cmp ebx, edx ; compare bullet Y with player Y
		jb nextInvaderBullet
		add edx, 2 ; player height is 2
		cmp ebx, edx ; compare bullet Y with player bottom Y
		ja nextInvaderBullet
		; Collision detected: deactivate bullet and reduce player health or lives
		mov invaderBulletActive[esi], 0 ; deactivate bullet
		sub lives, 1 ; decrease player lives by 1
		cmp lives, 0
		jg nextInvaderBullet
		mov gameStatus , 0 ; set game status to game over
		jmp nextInvaderBullet
	nextInvaderBullet:
			add esi, 4
			sub bulletCount, 1
			cmp bulletCount, 0
			jg InvaderBulletloops
	DoneInvader:
			ret
invaderBulletCollision ENDP
fireInvaderBullet PROC USES eax ecx esi edi
	; Wait 60 ticks between firing attempts
	inc invaderFireCounter
	cmp invaderFireCounter, 60
	jl FireDone
	mov invaderFireCounter, 0
	; Find an inactive invader bullet slot
	mov esi, 0
	FindBulletSlot:
		cmp esi, 20
		jge FireDone
		cmp invaderBulletActive[esi], 0
		je FindLivingInvader
		add esi, 4
		jmp FindBulletSlot
	FindLivingInvader:
		; Save the available bullet slot
		mov edi, esi
		; Search for a living invader
		mov esi, currentFireColumn
		shl esi,2
		mov bestShooterOffset, 0
		mov bestShooterY, -1
		mov rowsToCheck, 3
	FindInvaderColumn:
		cmp rowsToCheck, 0
		jle CheckShooter 
		cmp invaderAlive[esi], 0
		je NextInvader
		mov eax, invaderY[esi]
		cmp bestShooterY, -1
		je SelectShooter
		cmp eax, bestShooterY
		jle NextInvader
	SelectShooter:
		mov bestShooterY, eax
		mov bestShooterOffset, esi
		jmp NextInvader
	NextInvader:
		add esi, 20 
		dec rowsToCheck
		jmp FindInvaderColumn
	CheckShooter:
	    cmp bestShooterY, -1
		je AdvanceColumn
		jmp LaunchBullet
	LaunchBullet:
		mov esi, bestShooterOffset
		; Place the bullet just below the invader
		mov eax, invaderX[esi]
		add eax, 2 ; center the bullet under the invader
		mov invaderBulletX[edi], eax
		mov eax, invaderY[esi]
		add eax, 2 ; move bullet down one row
		mov invaderBulletY[edi], eax
		; Activate the bullet
		mov invaderBulletActive[edi], 1
	AdvanceColumn: 
		inc currentFireColumn
		cmp currentFireColumn, 5
		jl FireDone
		mov currentFireColumn, 0
	FireDone:
		ret
fireInvaderBullet ENDP
updateInvaderBullets PROC USES eax esi edi
	; Start at the first invader bullet slot
	mov esi, 0
	mov edi, 5
	UpdateBulletLoop:
		; Stop after checking all five slots
		cmp edi, 0
		jle UpdateBulletsDone
		; Skip inactive bullets
		cmp invaderBulletActive[esi], 0
		je NextBullet
		; Check whether the bullet has reached the bottom
		mov eax, invaderBulletY[esi]
		cmp eax, screenBottomBound
		jge DeactivateBullet
		; Move the bullet down one row
		inc eax
		mov invaderBulletY[esi], eax
		jmp NextBullet
	DeactivateBullet:
		; Mark the bullet as inactive
		mov invaderBulletActive[esi], 0
	NextBullet:
		; Advance to the next DWORD array element
		add esi, 4
		dec edi
		jmp UpdateBulletLoop
	UpdateBulletsDone:
		ret
updateInvaderBullets ENDP
moveInvaders PROC USES eax ebx edx esi 
	cmp remainingInvaders,0 ; return if no invaders left
	je Return
	L1:
	; get current valid invader
	mov edx, 0 ; setup for div
	mov eax, selectedInvader
	mov ebx, 15
	div ebx ; get modulus of selected invader
	mov esi, edx
	imul esi,esi,4
	mov selectedInvader, edx

	inc selectedInvader ; advance selected for next call

	mov eax, selectedInvader
	cmp eax, remainingInvaders
	jne SkipSound
	inc invaderFullIterCount
	mov eax, invaders
	add eax, 5
	sub eax, remainingInvaders ; (20 - remaining invaders) = full movement iterations for sound to play
	cmp eax, invaderFullIterCount
	jae SkipSound
	mov invaderFullIterCount, 0 ; reset to 0
	invoke PlaySound, OFFSET invaderMoveSound, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP

	SkipSound:
	cmp invaderAlive[esi],0 ; if invader is dead, go to next invader
	je L1

	
	cmp invaderMoveDown,0
	jne MoveDown ; move down if queued

	mov eax,invaderDirection
	add invaderX[esi],eax ; move in x direction

	; check bounds
	mov eax,screenRightBound
	cmp invaderX[esi],eax
	je StartMoveDown ; set move down queue if at right bound
	mov eax,screenLeftBound
	cmp invaderX[esi],eax
	je StartMoveDown ; set move down queue if at left bound
	jmp Return

	MoveDown:
	inc invaderY[esi] ; change invader Y coordinate
	mov eax,playerY
	cmp invaderY[esi],eax
	jge GameOver
	dec invaderMoveDown ; advance invader move down queue
	jmp Return

	GameOver:
	mov gameStatus,0
	ret

	StartMoveDown:
	neg invaderDirection ; change direction
	mov eax,remainingInvaders
	mov invaderMoveDown,eax ; set move down queue
	mov eax,invaderDirection ; go back in bounds
	add invaderX[esi],eax
	jmp Return

	Return:
	ret
moveInvaders ENDP
updateExplosion PROC
   cmp explosionActive, 0
   je ExplosionUpdateDone
   dec explosionTimer
   cmp explosionTimer, 0
   jg ExplosionUpdateDone
   mov explosionActive, 0
   ExplosionUpdateDone:
	ret
updateExplosion ENDP

playShootSound PROC
	invoke PlaySound, OFFSET playerShootSound, NULL, SND_FILENAME OR SND_ASYNC OR SND_NOSTOP
	ret
playShootSound ENDP
playWinSound PROC
	invoke PlaySound, OFFSET winSound, NULL, SND_FILENAME OR SND_ASYNC
	ret
playWinSound ENDP
playLoseSound PROC
	invoke PlaySound, OFFSET loseSound, NULL, SND_FILENAME OR SND_ASYNC
	ret
playLoseSound ENDP
resetLogic PROC 
	mov bulletCount, 0
	mov invaderCount, 0
    mov invaderFireCounter, 0
	mov bestShooterOffset, 0
	mov bestShooterY, 0
    mov currentFireColumn, 0
	mov rowsToCheck, 0
	mov explosionX, 0
	mov explosionY, 0
	mov explosionTimer, 0
	mov explosionActive, 0
    ret
resetLogic ENDP
END 