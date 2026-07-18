@echo off
md C:\iSCSI_WinRE_2019\TempMount\WinREMount

Dism /Mount-Image /ImageFile:"%~dp0Updated2019winre\winre.wim" /Index:1 /MountDir:"C:\iSCSI_WinRE_2019\TempMount\WinREMount"
pause

xcopy "%~dp02019_iscsifiles\*" "C:\iSCSI_WinRE_2019\TempMount\WinREMount\Windows\System32" /E /R /H /Y /C
pause

copy "%~dp0netcmds\netdhcp.cmd" "C:\iSCSI_WinRE_2019\TempMount\WinREMount\Windows\System32" /Y
pause

Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\WinPE-WMI.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\en-us\WinPE-WMI_en-us.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\WinPE-NetFx.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\en-us\WinPE-NetFx_en-us.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\WinPE-Scripting.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\en-us\WinPE-Scripting_en-us.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\WinPE-PowerShell.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\en-us\WinPE-PowerShell_en-us.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\WinPE-StorageWMI.cab"
Dism /Add-Package /Image:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /PackagePath:"%~dp02019_packages\en-us\WinPE-StorageWMI_en-us.cab"
pause

Dism /Unmount-Image /MountDir:"C:\iSCSI_WinRE_2019\TempMount\WinREMount" /Commit
pause
