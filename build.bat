@echo off
setlocal
if not exist target mkdir target

del target\*.prg 2>nul
del target\*.d81 2>nul
del target\*.lst 2>nul
del target\*.lbl 2>nul

REM Assemble the RRB bouncing-balls sample.
.\64tass.exe --cbm-prg -a src\main.asm -l target\rrballs.lbl -L target\rrballs.lst -o target\rrballs.prg
if errorlevel 1 exit /b 1

REM Build a bootable D81 containing the program.
cd target
..\c1541.exe -format "rrballs,01" d81 rrballs.d81
if errorlevel 1 (cd .. & exit /b 1)
..\c1541.exe -attach rrballs.d81 -write rrballs.prg rrballs
if errorlevel 1 (cd .. & exit /b 1)
cd ..

echo Built target\rrballs.d81
