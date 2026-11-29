.386
.model flat,stdcall
.stack 4096

; GameState.asm
EXTERN screenLeftBound:DWORD
EXTERN screenRightBound:DWORD
EXTERN screenTopBound:DWORD
EXTERN screenBottomBound:DWORD
EXTERN playerX:DWORD
EXTERN playerY:DWORD
EXTERN score:DWORD
EXTERN lives:DWORD
EXTERN level:DWORD
EXTERN gameStatus:DWORD
EXTERN invaders:DWORD
EXTERN invaderX:DWORD
EXTERN invaderY:DWORD
EXTERN invaderAlive:DWORD
EXTERN invaderDirection:DWORD
EXTERN invaderMoveDown:DWORD
EXTERN invaderFullIterCount:DWORD
EXTERN playerBulletX:DWORD
EXTERN playerBulletY:DWORD
EXTERN playerBulletActive:DWORD
EXTERN playerBulletSlot:DWORD
EXTERN invaderBulletX:DWORD
EXTERN invaderBulletY:DWORD
EXTERN invaderBulletActive:DWORD
EXTERN invaderBulletSlot:DWORD
EXTERN remainingInvaders:DWORD
EXTERN selectedInvader:DWORD
EXTERN gameStatus:DWORD
EXTERN score:DWORD
EXTERN highscore:DWORD
EXTERN lives:DWORD
EXTERN level:DWORD
; Rendering.asm
PUBLIC DrawPlayer
PUBLIC DrawInvaders
PUBLIC DrawBullets
PUBLIC DrawHUD
DrawPlayer PROTO STDCALL
DrawInvaders PROTO STDCALL
DrawBullets PROTO STDCALL
DrawHUD PROTO STDCALL
ClearPlayer PROTO STDCALL
ClearInvaders PROTO STDCALL
ClearBullets PROTO STDCALL
initializeInvaders PROTO STDCALL
playerBulletCollision PROTO STDCALL
invaderBulletCollision PROTO STDCALL
fireInvaderBullet PROTO STDCALL
updateInvaderBullets PROTO STDCALL
moveInvaders PROTO STDCALL
resetGameState PROTO STDCALL