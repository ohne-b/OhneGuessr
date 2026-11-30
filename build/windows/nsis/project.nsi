Unicode true

!ifndef ARG_WAILS_AMD64_BINARY
  !error "ARG_WAILS_AMD64_BINARY is required"
!endif
!ifndef INFO_PRODUCTVERSION
  !define INFO_PRODUCTVERSION "0.0.0"
!endif

!ifndef PRODUCT_NAME
  !define PRODUCT_NAME "OhneGuessr"
!endif
!ifndef CHALLENGE_EXTENSION
  !define CHALLENGE_EXTENSION ".ohne"
!endif
!ifndef ARG_ARTWORK_DIR
  !error "ARG_ARTWORK_DIR is required"
!endif
!ifndef ARG_OUTPUT
  !define ARG_OUTPUT "..\..\..\bin\OhneGuessr-amd64-installer.exe"
!endif
!ifndef ARG_WEBVIEW2_BOOTSTRAPPER
  !define ARG_WEBVIEW2_BOOTSTRAPPER "MicrosoftEdgeWebview2Setup.exe"
!endif
!define PRODUCT_EXECUTABLE "OhneGuessr.exe"
!ifndef UNINSTALL_KEY
  !define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\OhneB${PRODUCT_NAME}"
!endif
!define CHALLENGE_CLASS "${PRODUCT_NAME}.Challenge"

RequestExecutionLevel user

!include "FileFunc.nsh"
!include "LogicLib.nsh"
!include "MUI2.nsh"
!include "WinVer.nsh"
!include "x64.nsh"

VIProductVersion "${INFO_PRODUCTVERSION}.0"
VIFileVersion "${INFO_PRODUCTVERSION}.0"
VIAddVersionKey "CompanyName" "OhneB"
VIAddVersionKey "FileDescription" "${PRODUCT_NAME} Installer"
VIAddVersionKey "ProductVersion" "${INFO_PRODUCTVERSION}"
VIAddVersionKey "FileVersion" "${INFO_PRODUCTVERSION}"
VIAddVersionKey "LegalCopyright" "Copyright (c) 2026 OhneB"
VIAddVersionKey "ProductName" "${PRODUCT_NAME}"

ManifestDPIAware true
BrandingText " "

!define MUI_ICON "..\icon.ico"
!define MUI_UNICON "..\icon.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${ARG_ARTWORK_DIR}\welcome.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "${ARG_ARTWORK_DIR}\welcome.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${ARG_ARTWORK_DIR}\header.bmp"
!define MUI_HEADERIMAGE_UNBITMAP "${ARG_ARTWORK_DIR}\header.bmp"
!define MUI_WELCOMEPAGE_TEXT "Install ${PRODUCT_NAME} for your Windows account."
!define MUI_FINISHPAGE_NOAUTOCLOSE
!define MUI_FINISHPAGE_RUN "$INSTDIR\${PRODUCT_EXECUTABLE}"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!define MUI_COMPONENTSPAGE_NODESC
!insertmacro MUI_PAGE_COMPONENTS
!define MUI_PAGE_CUSTOMFUNCTION_PRE DirectoryPre
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckInstallDirectory
!define MUI_DIRECTORYPAGE_TEXT_TOP "Choose a folder your Windows account can write to. Maps and settings stay in AppData."
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Name "${PRODUCT_NAME}"
OutFile "${ARG_OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\${PRODUCT_NAME}"
ShowInstDetails show

Var PreviousLocation

Function .onInit
  SetShellVarContext current
  SetRegView 64
  System::Call 'shell32::IsUserAnAdmin() i.r0'
  ${If} $0 != 0
    IfSilent +2
    MessageBox MB_ICONSTOP "Run setup normally, without 'Run as administrator'. This per-user installation must also be writable when OhneGuessr runs without administrator privileges."
    SetErrorLevel 1
    Abort
  ${EndIf}
  ${IfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "${PRODUCT_NAME} requires Windows 10 or later."
    Abort
  ${EndIf}
  ${IfNot} ${IsNativeAMD64}
    MessageBox MB_ICONSTOP "This installer requires 64-bit Windows."
    Abort
  ${EndIf}
  ReadRegStr $PreviousLocation HKCU "${UNINSTALL_KEY}" "InstallLocation"
  ${If} $PreviousLocation == ""
    ; Released installers recorded the executable path, but not InstallLocation.
    ReadRegStr $0 HKCU "${UNINSTALL_KEY}" "DisplayIcon"
    ${If} $0 != ""
      ${GetParent} "$0" $PreviousLocation
    ${EndIf}
  ${EndIf}
  ${If} $PreviousLocation != ""
    IfFileExists "$PreviousLocation\${PRODUCT_EXECUTABLE}" existing_install
    IfFileExists "$PreviousLocation\uninstall.exe" existing_install
    StrCpy $PreviousLocation ""
    Goto location_done
  existing_install:
    GetFullPathName $PreviousLocation "$PreviousLocation"
    StrCpy $INSTDIR $PreviousLocation
  ${EndIf}
  location_done:
FunctionEnd

Function DirectoryPre
  ${If} $PreviousLocation != ""
    Abort
  ${EndIf}
FunctionEnd

Function CheckInstallDirectory
  ${If} $PreviousLocation != ""
    StrCpy $INSTDIR $PreviousLocation
  ${EndIf}
  ; NSIS GetFullPathName requires an existing parent; new nested folders do not have one yet.
  StrCpy $0 $INSTDIR
  System::Call 'kernel32::GetFullPathNameW(w r0, i ${NSIS_MAX_STRLEN}, w .r1, p 0) i.r2'
  ${If} $2 == 0
  ${OrIf} $2 >= ${NSIS_MAX_STRLEN}
    Goto invalid_directory
  ${EndIf}
  StrCpy $INSTDIR $1
  ${GetRoot} "$INSTDIR" $0
  ${If} $0 == ""
  ${OrIf} $INSTDIR == "$0\"
    Goto invalid_directory
  ${EndIf}

  ${If} $PreviousLocation == ""
    FindFirst $0 $1 "$INSTDIR\*"
    ${DoWhile} $1 != ""
      ${If} $1 != "."
      ${AndIf} $1 != ".."
        FindClose $0
        IfSilent +2
        MessageBox MB_ICONSTOP "Choose an empty folder for a new installation."
        SetErrorLevel 1
        Abort
      ${EndIf}
      FindNext $0 $1
    ${Loop}
    FindClose $0
  ${EndIf}

  ; Check the nearest existing directory without leaving folders behind on Cancel.
  StrCpy $0 $INSTDIR
  find_parent:
    IfFileExists "$0\*" check_writable
    IfFileExists "$0" invalid_directory
    ${GetParent} "$0" $1
    ${If} $1 == ""
    ${OrIf} $1 == $0
      Goto invalid_directory
    ${EndIf}
    StrCpy $0 $1
    Goto find_parent
  check_writable:
    ClearErrors
    GetTempFileName $1 "$0"
    IfErrors invalid_directory
    Delete "$1"
    SetErrorLevel 0
    Return
  invalid_directory:
    IfSilent +2
    MessageBox MB_ICONSTOP "Choose a folder your Windows account can write to. Protected folders such as Program Files cannot be used for this per-user installation."
    SetErrorLevel 1
    Abort
FunctionEnd

Section "${PRODUCT_NAME} (required)" SEC_APP
  SectionIn RO
  SetShellVarContext current
  Call CheckInstallDirectory

  SetRegView 64
  ReadRegStr $0 HKLM "SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" "pv"
  ${If} $0 == ""
    ReadRegStr $0 HKCU "Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}" "pv"
    ${If} $0 == ""
      InitPluginsDir
      SetOutPath "$PLUGINSDIR\webview2"
      File "/oname=MicrosoftEdgeWebview2Setup.exe" "${ARG_WEBVIEW2_BOOTSTRAPPER}"
      ExecWait '"$PLUGINSDIR\webview2\MicrosoftEdgeWebview2Setup.exe" /silent /install'
    ${EndIf}
  ${EndIf}

  SetOutPath $INSTDIR
  File "/oname=${PRODUCT_EXECUTABLE}" "${ARG_WAILS_AMD64_BINARY}"
  CreateShortcut "$SMPROGRAMS\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_EXECUTABLE}"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "OhneB"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${PRODUCT_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${INFO_PRODUCTVERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\${PRODUCT_EXECUTABLE}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "Software\Classes\${CHALLENGE_EXTENSION}" "" "${CHALLENGE_CLASS}"
  WriteRegStr HKCU "Software\Classes\${CHALLENGE_CLASS}" "" "${PRODUCT_NAME} Challenge"
  WriteRegStr HKCU "Software\Classes\${CHALLENGE_CLASS}\DefaultIcon" "" '"$INSTDIR\${PRODUCT_EXECUTABLE}",0'
  WriteRegStr HKCU "Software\Classes\${CHALLENGE_CLASS}\shell\open\command" "" '"$INSTDIR\${PRODUCT_EXECUTABLE}" "%1"'
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, i 0, i 0)'
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "EstimatedSize" $0
SectionEnd

Section /o "Desktop shortcut" SEC_DESKTOP
  SetShellVarContext current
  CreateShortcut "$DESKTOP\${PRODUCT_NAME}.lnk" "$INSTDIR\${PRODUCT_EXECUTABLE}"
SectionEnd

Section "uninstall"
  SetShellVarContext current
  SetRegView 64
  Delete "$SMPROGRAMS\${PRODUCT_NAME}.lnk"
  Delete "$DESKTOP\${PRODUCT_NAME}.lnk"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  ReadRegStr $0 HKCU "Software\Classes\${CHALLENGE_EXTENSION}" ""
  ${If} $0 == "${CHALLENGE_CLASS}"
    DeleteRegKey HKCU "Software\Classes\${CHALLENGE_EXTENSION}"
  ${EndIf}
  DeleteRegKey HKCU "Software\Classes\${CHALLENGE_CLASS}"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, i 0, i 0)'
  Delete "$INSTDIR\${PRODUCT_EXECUTABLE}"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
