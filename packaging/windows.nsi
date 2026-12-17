Unicode true
Name "Vexel VPN"
OutFile "${Output}"
InstallDir "$PROGRAMFILES64\Vexel VPN"
RequestExecutionLevel admin
CRCCheck force
SetCompressor /SOLID lzma
Icon "..\client\images\vexel.ico"
VIProductVersion "0.2.1.0"
VIAddVersionKey "ProductName" "Vexel VPN"
VIAddVersionKey "FileDescription" "Vexel VPN installer"
VIAddVersionKey "FileVersion" "0.2.1"
VIAddVersionKey "LegalCopyright" "Vexel contributors"

Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section "Vexel VPN"
    SetRegView 64
    StrCpy $INSTDIR "$PROGRAMFILES64\Vexel VPN"
    SetShellVarContext all
    nsExec::ExecToLog '"$SYSDIR\taskkill.exe" /IM Vexel.exe'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" stop VexelWGTunnel$$Vexel'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" stop Vexel-service'
    Pop $0
    SetOutPath "$INSTDIR"
    File /r "${Stage}\*"
    nsExec::ExecToLog '"$SYSDIR\sc.exe" query Vexel-service'
    Pop $0
    StrCmp $0 "0" update_service
    nsExec::ExecToLog '"$SYSDIR\sc.exe" create Vexel-service binPath= "\"$INSTDIR\Vexel-service.exe\"" start= auto DisplayName= "Vexel VPN service"'
    Goto check_service
    update_service:
    nsExec::ExecToLog '"$SYSDIR\sc.exe" config Vexel-service binPath= "\"$INSTDIR\Vexel-service.exe\"" start= auto'
    check_service:
    Pop $0
    StrCmp $0 "0" start_service
    Abort "Could not register the Vexel VPN service."
    start_service:
    nsExec::ExecToLog '"$SYSDIR\sc.exe" start Vexel-service'
    Pop $0
    StrCmp $0 "0" register_uninstaller
    StrCmp $0 "1056" register_uninstaller
    Abort "Could not start the Vexel VPN service."
    register_uninstaller:
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\VexelVPN" "DisplayName" "Vexel VPN"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\VexelVPN" "DisplayVersion" "0.2.1"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\VexelVPN" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    CreateShortCut "$SMPROGRAMS\Vexel VPN.lnk" "$INSTDIR\Vexel.exe"
SectionEnd

Section "Uninstall"
    SetRegView 64
    StrCpy $INSTDIR "$PROGRAMFILES64\Vexel VPN"
    SetShellVarContext all
    nsExec::ExecToLog '"$SYSDIR\taskkill.exe" /IM Vexel.exe'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" stop VexelWGTunnel$$Vexel'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" delete VexelWGTunnel$$Vexel'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" stop Vexel-service'
    Pop $0
    nsExec::ExecToLog '"$SYSDIR\sc.exe" delete Vexel-service'
    Pop $0
    Delete "$SMPROGRAMS\Vexel VPN.lnk"
    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\VexelVPN"
    RMDir /r /REBOOTOK "$INSTDIR"
SectionEnd
