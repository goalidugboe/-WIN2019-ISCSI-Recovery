@echo off
REM Run as Administrator. Change D: below if your Server 2019 ISO mounted to a different drive letter.

dism /mount-image /imagefile:"D:\sources\install.wim" /index:1 /mountdir:"C:\iSCSI_WinRE_2019\TempMount\InstallMount"

copy "C:\iSCSI_WinRE_2019\TempMount\InstallMount\Windows\System32\Recovery\winre.wim" "C:\iSCSI_WinRE_2019\Orig2019winre\winre.wim"
copy "C:\iSCSI_WinRE_2019\TempMount\InstallMount\Windows\System32\Recovery\winre.wim" "C:\iSCSI_WinRE_2019\Updated2019winre\winre.wim"

dism /unmount-image /mountdir:"C:\iSCSI_WinRE_2019\TempMount\InstallMount" /discard

echo Done. winre.wim copied to Orig2019winre (backup) and Updated2019winre (working copy).
pause
