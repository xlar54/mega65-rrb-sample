@echo off
setlocal
if not exist target mkdir target

del target\*.prg 2>nul
del target\*.d81 2>nul
del target\*.lst 2>nul
del target\*.lbl 2>nul

REM Assemble the RRB joystick soft-sprite sample.
.\64tass.exe --cbm-prg -a src\main.asm -l target\rrbjoy.lbl -L target\rrbjoy.lst -o target\rrbjoy.prg
if errorlevel 1 exit /b 1

REM Build a bootable D81 containing the program.
cd target
..\c1541.exe -format "rrbjoy,01" d81 rrbjoy.d81
if errorlevel 1 (cd .. & exit /b 1)
..\c1541.exe -attach rrbjoy.d81 -write rrbjoy.prg rrbjoy
if errorlevel 1 (cd .. & exit /b 1)
cd ..

echo Built target\rrbjoy.d81
