.386
.model flat,stdcall
.stack 4096

INCLUDE Irvine32.inc
RENDERING_MODULE EQU 1
INCLUDE SpaceGame.inc
ExitProcess proto,dwExitCode:dword

.data
ScoreLabel BYTE "Score: ", 0
LivesLabel BYTE " Lives: ", 0
LevelLabel BYTE " Level: ", 0
HighScoreLabel BYTE " High Score: ", 0
prevScore DWORD 0 ; scrappy solution to HUD flickering. Saves and checks against previous value to avoid unnecessary update
prevLives DWORD 0
prevLevel DWORD 0
prevPlayerX DWORD 0
prevHighScore DWORD 0
PUBLIC explosionX
PUBLIC explosionY
PUBLIC explosionTimer
PUBLIC explosionActive
explosionX DWORD 0
explosionY DWORD 0
explosionTimer DWORD 0
explosionActive DWORD 0
PlayerSprite BYTE " ^ ", 0
             BYTE "/#\", 0
             BYTE "###", 0

InvaderSprite BYTE "/###\", 0
              BYTE "|# #|", 0

ExplosionSprite BYTE " \|/", 0
                BYTE "--*--", 0
                BYTE " /|\", 0


.code
DrawPlayer PROC USES eax edx ecx edx esi
	; Draw the player at (playerX, playerY)
	mov eax,playerX
	cmp prevPlayerX,eax
	jne DrawNewPlayer
	ret ; return if player has not moved
	DrawNewPlayer:
		; Clear previous player sprite
		mov esi, 0
	ClearPreviousSprite:
		; Calculate the row to erase
		mov eax, playerY
		add eax, esi
		mov dh, al
		; Start at the previous horizontal position
		mov eax, prevPlayerX
		mov dl, al
		; Move to the previous sprite's row
		call Gotoxy
		; Erase three characters horizontally
		mov al, ' '
		call WriteChar
		call WriteChar
		call WriteChar
		; Move to the next row
		inc esi
		cmp esi, 3
		jb ClearPreviousSprite
		; Save the new player position
		mov eax, playerX
		mov prevPlayerX, eax
		; Set player color
		mov eax, 2
		call SetTextColor
		; Draw all three rows
		mov esi, 0
	DrawPlayerRows:
		mov eax, playerX
		mov dl, al
		mov eax, playerY
		add eax, esi
		mov dh, al
		call Gotoxy
		; Find the correct row in PlayerSprite
		mov eax, esi
		imul eax, 4
		mov edx, OFFSET PlayerSprite
		add edx, eax
		; Draw the three characters
		mov ecx, 3
	DrawPlayerCharacters:
		mov al, [edx]
		call WriteChar
		inc edx
		loop DrawPlayerCharacters
		inc esi
		cmp esi, 3
		jb DrawPlayerRows
		; Restore default color
		mov eax, 7
		call SetTextColor
		ret
DrawPlayer ENDP

DrawInvaders PROC USES eax ebx ecx edx esi edi
	mov eax, 4
	call SetTextColor

	mov esi, 0
	mov ecx, 15

	InvaderLoop:
		cmp invaderAlive[esi], 0
		je NextInvader

		mov eax, invaderX[esi]
		mov edi, eax

		mov eax, invaderY[esi]
		mov edx, eax

		mov ebx, 0

	SpriteRowLoop:
		; Position cursor
		; Recalculate cursor position for each sprite row
		mov eax, invaderY[esi]
		add eax, ebx
		mov dh, al

		mov eax, invaderX[esi]
		mov dl, al
		call Gotoxy

		; Get the appropriate sprite row
		push ebx
		push ecx
		mov eax, ebx
		imul eax, 6
		mov edx, OFFSET InvaderSprite
		add edx, eax
		call WriteString
		pop ecx
		pop ebx

		inc ebx
		cmp ebx, 2
		jb SpriteRowLoop

	NextInvader:
		add esi, 4
		loop InvaderLoop

		mov eax, 7
		call SetTextColor
		ret
DrawInvaders ENDP

DrawExplosion PROC USES eax ebx ecx edx esi
    ; Only draw if an explosion is active
    cmp explosionActive, 0
    je ExplosionDone

    ; Set explosion color
    mov eax, 14
    call SetTextColor

    mov esi, 0

	ExplosionRowLoop:
		; Position cursor at the explosion row
		mov eax, explosionY
		add eax, esi
		mov dh, al

		mov eax, explosionX
		mov dl, al

		call Gotoxy

		; Get the correct explosion sprite row
		mov eax, esi
		imul eax, 6
		mov edx, OFFSET ExplosionSprite
		add edx, eax

		; Draw five characters
		mov ecx, 5

	ExplosionCharacterLoop:
		mov al, [edx]
		call WriteChar
		inc edx
		loop ExplosionCharacterLoop

		inc esi
		cmp esi, 3
		jb ExplosionRowLoop

		; Restore default color
		mov eax, 7
		call SetTextColor

	ExplosionDone:
		ret
DrawExplosion ENDP
ClearExplosion PROC USES eax ebx ecx edx esi

    ; Only clear if an explosion is active
    cmp explosionActive, 0
    je ClearExplosionDone

    mov esi, 0

	ClearExplosionRow:
		; Position cursor at the explosion row
		mov eax, explosionY
		add eax, esi
		mov dh, al

		mov eax, explosionX
		mov dl, al

		call Gotoxy

		; Clear five characters
		mov ecx, 5
		mov al, ' '

	ClearExplosionCharacters:
		call WriteChar
		loop ClearExplosionCharacters

		inc esi
		cmp esi, 3
		jb ClearExplosionRow

	ClearExplosionDone:
		ret

ClearExplosion ENDP

DrawBullets PROC USES eax ebx ecx edx esi edi
	; Draw all bullets based on their positions and active status
	mov esi, 0 ; index for bullets
	mov ecx, 5 ; number of bullets to draw
	PlayerBulletLoop:
		mov ebx, playerBulletActive[esi]
		cmp ebx, 0
		je SkipPlayerBullet
		mov eax, playerBulletX[esi]
		mov ebx, playerBulletY[esi]
		; If bullet has reached the top, deactivate it
		cmp ebx, screenTopBound
		jbe DeactivatePlayerBullet
		; Move bullet upward
		dec ebx
		mov playerBulletY[esi], ebx
		; Draw bullet
		mov dl, al
		mov dh, bl
		call Gotoxy
		;set player bullet color
		mov eax, 14
		call SetTextColor
		mov al, '|'
		call WriteChar
		;restore default color
		mov eax, 7
		call SetTextColor


		jmp SkipPlayerBullet
	DeactivatePlayerBullet:
		mov playerBulletActive[esi], 0
	SkipPlayerBullet:
		add esi, 4
		loop PlayerBulletLoop
	mov esi, 0 ; reset index for invader bullets
	mov ecx, 5 ; number of invader bullets to draw
	InvaderBulletLoop:
		; DrawSprite eax, ebx, InvaderBulletSprite
		mov eax, invaderBulletActive[esi] ; check if invader bullet is active
		cmp eax, 0
		je SkipInvaderBullet ; if not active, skip drawing
		mov eax, invaderBulletX[esi] ; get invader bullet X position
		mov ebx, invaderBulletY[esi] ; get invader bullet Y position	
		; Call a function to draw the invader bullet sprite at (eax, ebx)
		mov dl, al  ; Move invaderBulletX into dl for Gotoxy
		mov dh, bl   ; Move invaderBulletY into dh for Gotoxy
		call Gotoxy
		;Set invader color 
		mov eax, 12
		call SetTextColor
		; DrawSprite eax, ebx, InvaderBulletSprite
		mov al, '!'
		call WriteChar
		;Restore invader color 
		mov eax, 7
		call SetTextColor
	SkipInvaderBullet:
			add esi, 4
			loop InvaderBulletLoop
	ret
DrawBullets ENDP

DrawHUD PROC USES eax ebx ecx edx
	; Draw the HUD elements (score, lives, etc.)
	; Display the current score, lives, and level
	mov eax,prevScore
	cmp score,eax ; check for updates
	jne Continue
	mov eax,prevLives
	cmp lives,eax
	jne Continue
	mov eax,prevLevel
	cmp level,eax
	jne Continue
	mov eax,prevHighScore
	cmp highscore,eax
	jne Continue
	ret ; return if no updates

	Continue:
	mov eax, 0 ; X position for HUD
	mov ebx, 0 ; Y position for HUD
	mov dl, al  ; Move X into dl for Gotoxy
	mov dh, bl   ; Move Y into dh for Gotoxy
	call Gotoxy
	;Set HUD color
	mov eax, 11
	call SetTextColor
	; Draw the score, lives, and level
	mov edx, OFFSET ScoreLabel
	call WriteString
	mov eax, score
	mov prevScore,eax
	call WriteDec
	mov edx, OFFSET LivesLabel		
	call WriteString
	mov eax, lives
	mov prevLives,eax
	call WriteDec
	mov edx, OFFSET LevelLabel
	call WriteString
	mov eax, level
	mov prevLevel,eax
	call WriteDec
	mov edx, OFFSET HighScoreLabel
	call WriteString
	mov eax, highscore
	mov prevHighScore,eax
	call WriteDec
	;Set invader color 
	mov eax, 7
	call SetTextColor
	ret
DrawHUD ENDP

ClearInvaders PROC USES eax ecx edx esi edi ebx
		mov esi, 0
		mov ecx, 15

	ClearInvaderLoop:
		mov ebx, 0

	ClearSpriteRow:
		; Recalculate the old invader position for each row
		mov eax, invaderYOld[esi]
		add eax, ebx
		mov dh, al

		mov eax, invaderXOld[esi]
		mov dl, al
		call Gotoxy

		; Erase five characters
		push ecx
		mov ecx, 5
		mov al, ' '

	ClearCharacters:
		call WriteChar
		loop ClearCharacters
		pop ecx

		inc ebx
		cmp ebx, 2
		jb ClearSpriteRow

		add esi, 4
		loop ClearInvaderLoop

		ret
ClearInvaders ENDP

ClearBullets PROC USES eax ebx ecx edx esi edi
	mov esi, 0 ; index for bullets
	mov ecx, 5 ; number of bullets to draw
	PlayerBulletLoop:
		mov ebx, playerBulletActiveOld[esi]
		cmp ebx, 0
		je SkipPlayerBullet
		mov eax, playerBulletXOld[esi]
		mov ebx, playerBulletYOld[esi]
		; Draw bullet
		mov dl, al
		mov dh, bl
		call Gotoxy
		mov al, ' '
		call WriteChar

		jmp SkipPlayerBullet
	DeactivatePlayerBullet:
		mov playerBulletActiveOld[esi], 0
	SkipPlayerBullet:
		add esi, 4
		loop PlayerBulletLoop
	mov esi, 0 ; reset index for invader bullets
	mov ecx, 5 ; number of invader bullets to draw
	InvaderBulletLoop:
		; DrawSprite eax, ebx, InvaderBulletSprite
		mov eax, invaderBulletActiveOld[esi] ; check if invader bullet is active
		cmp eax, 0
		je SkipInvaderBullet ; if not active, skip drawing
		mov eax, invaderBulletXOld[esi] ; get invader bullet X position
		mov ebx, invaderBulletYOld[esi] ; get invader bullet Y position
		; Call a function to draw the invader bullet sprite at (eax, ebx)
		mov dl, al  ; Move invaderBulletX into dl for Gotoxy
		mov dh, bl   ; Move invaderBulletY into dh for Gotoxy
		call Gotoxy
		; DrawSprite eax, ebx, InvaderBulletSprite
		mov al, ' '
		call WriteChar
	SkipInvaderBullet:
			add esi, 4
			loop InvaderBulletLoop
	ret
ClearBullets ENDP

END
