@echo off
REM Run from the "Deployment and Imaging Tools Environment" (Administrator).

REM Step 7 - Fresh WinPE working folder
rmdir /s /q "C:\iSCSI_WinRE_2019\WinPEMedia"
copype amd64 C:\iSCSI_WinRE_2019\WinPEMedia\

REM Step 8 - Drop in your modified recovery image as boot.wim
copy "C:\iSCSI_WinRE_2019\Updated2019winre\winre.wim" "C:\iSCSI_WinRE_2019\WinPEMedia\media\sources\boot.wim" /Y

REM Step 9 - Build the bootable, dual BIOS/UEFI ISO
oscdimg -m -o -u2 -udfver102 ^
 -bootdata:2#p0,e,b"C:\iSCSI_WinRE_2019\WinPEMedia\fwfiles\etfsboot.com"#pEF,e,b"C:\iSCSI_WinRE_2019\WinPEMedia\fwfiles\efisys.bin" ^
 "C:\iSCSI_WinRE_2019\WinPEMedia\media" ^
 "C:\iSCSI_WinRE_2019\CustomWinRE_2019.iso"

echo Done. Output: C:\iSCSI_WinRE_2019\CustomWinRE_2019.iso
pause
