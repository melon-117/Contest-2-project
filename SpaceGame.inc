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
EXTERN invaderXOld:DWORD
EXTERN invaderYOld:DWORD
EXTERN invaderAlive:DWORD
EXTERN invaderDirection:DWORD
EXTERN invaderMoveDown:DWORD
EXTERN invaderFullIterCount:DWORD
EXTERN playerBulletX:DWORD
EXTERN playerBulletY:DWORD
EXTERN playerBulletXOld:DWORD
EXTERN playerBulletYOld:DWORD
EXTERN playerBulletActive:DWORD
EXTERN playerBulletActiveOld:DWORD
EXTERN playerBulletSlot:DWORD
EXTERN invaderBulletX:DWORD
EXTERN invaderBulletY:DWORD
EXTERN invaderBulletXOld:DWORD
EXTERN invaderBulletYOld:DWORD
EXTERN invaderBulletActive:DWORD
EXTERN invaderBulletActiveOld:DWORD
EXTERN invaderBulletSlot:DWORD
EXTERN remainingInvaders:DWORD
EXTERN selectedInvader:DWORD
EXTERN gameStatus:DWORD
EXTERN score:DWORD
EXTERN highscore:DWORD
EXTERN lives:DWORD
EXTERN level:DWORD
IFNDEF RENDERING_MODULE
EXTERN explosionX:DWORD
EXTERN explosionY:DWORD
EXTERN explosionTimer:DWORD
EXTERN explosionActive:DWORD
ENDIF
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
; GameState.asm
initializeInvaders PROTO STDCALL
saveGameRenderState PROTO STDCALL
resetGameState PROTO STDCALL
; Logic.asm
playerBulletCollision PROTO STDCALL
invaderBulletCollision PROTO STDCALL
fireInvaderBullet PROTO STDCALL
updateInvaderBullets PROTO STDCALL
moveInvaders PROTO STDCALL
playShootSound PROTO STDCALL
playWinSound PROTO STDCALL
playLoseSound PROTO STDCALL
;explosions
DrawExplosion PROTO STDCALL
updateExplosion PROTO STDCALL
ClearExplosion PROTO STDCALL