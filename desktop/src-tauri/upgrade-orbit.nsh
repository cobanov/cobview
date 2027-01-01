; Tauri uses the product name for its NSIS registry keys. Keep an existing
; per-user Orbit installation in place on the first CobView upgrade.
Var OrbitInstallDir

!macro NSIS_HOOK_PREINSTALL
  ReadRegStr $OrbitInstallDir HKCU "Software\Mert Cobanov\orbit" ""
  ReadRegStr $0 HKCU "${WINDOWSUNINSTKEY}\orbit" "Publisher"
  ReadRegStr $1 HKCU "${WINDOWSUNINSTKEY}\orbit" "MainBinaryName"
  ${If} $0 == "Mert Cobanov"
  ${AndIf} $1 == "orbit.exe"
  ${AndIf} $OrbitInstallDir != ""
  ${AndIf} ${FileExists} "$OrbitInstallDir\orbit.exe"
  ${AndIf} ${FileExists} "$OrbitInstallDir\uninstall.exe"
    ${If} $INSTDIR == "$LOCALAPPDATA\${PRODUCTNAME}"
      StrCpy $INSTDIR $OrbitInstallDir
      SetOutPath "$INSTDIR"
    ${EndIf}
  ${Else}
    StrCpy $OrbitInstallDir ""
  ${EndIf}
!macroend

!macro NSIS_HOOK_POSTINSTALL
  ${If} $OrbitInstallDir != ""
  ${AndIf} $INSTDIR == $OrbitInstallDir
    DeleteRegKey HKCU "${WINDOWSUNINSTKEY}\orbit"
    DeleteRegKey HKCU "Software\Mert Cobanov\orbit"
    !insertmacro IsShortcutTarget "$SMPROGRAMS\orbit.lnk" "$INSTDIR\orbit.exe"
    Pop $0
    ${If} $0 = 1
      Delete "$SMPROGRAMS\orbit.lnk"
    ${EndIf}
    !insertmacro IsShortcutTarget "$DESKTOP\orbit.lnk" "$INSTDIR\orbit.exe"
    Pop $0
    ${If} $0 = 1
      Rename "$DESKTOP\orbit.lnk" "$DESKTOP\CobView.lnk"
    ${EndIf}
  ${EndIf}
!macroend
