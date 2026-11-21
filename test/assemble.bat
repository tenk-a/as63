@echo off
setlocal

pushd %~dp0
set "result=0"

:: 6809
call :ase -8 -lm6809.lst -om6809.o m6809.s
call :ase -8 -9 -z -mtst_undoc6809 -o tst_undoc6809.s
call :ase -8 -9 -mtst_undoc6809 -o tst_undoc6809.s
call :asm -8 -ltst68x.lst -otst68x.o tst68x.s
echo:

:: 6309
call :ase -lm6309.lst -om6309.o m6309.s
call :ase -9    -mtst_undoc6309 -o tst_undoc6309.s
call :ase -9 -z -mtst_undoc6309 -o tst_undoc6309.s
call :asm -j -i. -otst_inc.o tst_inc.s
call :ase -otst63x.o tst63x.s
call :ase -6 -ltst_m6800.lst -otst_m6800.o tst_m6800.s
echo:

:: FLEX binary.
call :ase -q -x -ofx9hello.cmd fx9hello.s
call :ase -q -x -otst_flex.cmd tst_flex.s

:: OS-9 modules.
call :ase -9 -i. -mlist -olist.o list.s
call :ase -9 -i. -mplace -oplace.o place.s
echo:

:: 疑似命令テスト...
call :asm -otst_exp2.o tst_exp2.s
call :asm -otst_expr.o tst_expr.s
call :asm -9 -otst_expr-os9.o tst_expr.s
call :ase -otst_if.o tst_if.s
call :ase -j -q -ftst_org.s19 tst_org.s
echo:

:: multi file test. 
call :ase -t=as63 -otst_lwasm_compat.o tst_lwasm_compat.s
call :ase -t=lwasm -otst_lwasm_compat-lw.o tst_lwasm_compat.s
call :ase -p -y -otst_pcr.o tst_pcr.s
call :ase -t=vasm -otst_vasm_macro-vasm.o tst_vasm_macro.s
call :ase -t=as63 -otst_as63_extensions.o tst_as63_extensions.s
call :ase --orgpad -t=lwasm -otst_orgpad.o tst_orgpad.s
call :ase -t=lwasm --orgpad -otst_orgpad-lw.o tst_orgpad.s
call :ase --no-orgpad -t=as63 -otst_no_orgpad.o tst_orgpad.s
call :ase -t=as63 --no-orgpad -otst_no_orgpad-as63.o tst_orgpad.s
call :asm -ltst_mf_1.lst tst_mf.s
call :ase -a -ltst_mf_2.lst tst_mf2.s
call :ase -ltst_mf.lst tst_mf.s tst_mf2.oa

:: lwasm object output. Link the objects with lwlink.
call :ase -t=lwasm -x=lwobj -otst_obj1.o tst_obj1.s
call :ase -t=lwasm -x=lwobj -otst_obj1_lib.o tst_obj1_lib.s
call :ase -t=lwasm -x=lwobj -otst_obj2.o tst_obj2.s
call :ase -t=lwasm -x=lwobj -otst_obj2_lib.o tst_obj2_lib.s

:: vasm object output. Link the objects with vlink.
call :ase -t=vasm -x=vobj -otst_vobj1.vo tst_vobj1.s
call :ase -t=vasm -x=vobj -otst_vobj1_lib.vo tst_vobj1_lib.s
call :ase -t=vasm -x=vobj -otst_vobj2.vo tst_vobj2.s

:: -y levels: -y2 also skips one byte with BRN and ignores forwardrefmax.
call :ase -y1 -otst_brn1.o tst_brn.s
call :ase -y2 -otst_brn.o tst_brn.s
call :ase -y2 -otst_brn2.o tst_brn2.s
call :ase -y2 -otst_brn0.o tst_brn0.s
call :ase -y2 -otst_fwdopt.o tst_fwdopt.s
call :ase -t=lwasm -y2 -otst_fwdopt-lw.o tst_fwdopt.s
call :ase -t=vasm -y2 -otst_fwdopt-vasm.o tst_fwdopt.s

:: Encoding / pragma checks (needs python).
@echo [python] test_encoding.py
python test_encoding.py ..\bin\as63.exe
if errorlevel 1 set "result=1"
echo:

goto END

:asm
@echo [as63] %*
..\bin\as63 %*
echo:
exit /b 0

:ase
@echo [as63] %*
..\bin\as63 %*
if errorlevel 1 set "result=1"
echo:
exit /b 0

:END
popd
@if "%result%"=="1" echo test fail
exit /b %result%
