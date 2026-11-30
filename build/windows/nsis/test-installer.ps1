$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$compiler = (Get-Command makensis -ErrorAction Stop).Source
$id = [Guid]::NewGuid().ToString('N')
$product = "OhneGuessr-InstallerTest-$id"
$extension = ".ohne-test-$id"
$registryPath = "Software\Microsoft\Windows\CurrentVersion\Uninstall\OhneB$product"
$classes = @("Software\Classes\$extension", "Software\Classes\$product.Challenge")
$stage = Join-Path ([IO.Path]::GetTempPath()) $product
$custom = Join-Path $stage "custom ' folder\OhneGuessr"
$other = Join-Path $stage 'ignored destination'
$registry = [Microsoft.Win32.RegistryKey]::OpenBaseKey('CurrentUser', 'Registry64')
$blocked = $null
$originalAcl = $null

function Assert-True($Condition, [string]$Message) {
    if (!$Condition) { throw $Message }
}

function Run-Setup([string]$File, [string]$Arguments, [bool]$Success = $true) {
    $process = Start-Process -FilePath $File -ArgumentList $Arguments -WindowStyle Hidden -PassThru
    if (!$process.WaitForExit(30000)) {
        $process.Kill()
        throw 'Fixture installer did not finish within 30 seconds.'
    }
    $process.Refresh()
    Assert-True (($process.ExitCode -eq 0) -eq $Success) "Unexpected installer exit code: $($process.ExitCode)"
}

function Read-Location {
    $key = $registry.OpenSubKey($registryPath)
    if (!$key) { return $null }
    try { return $key.GetValue('InstallLocation') } finally { $key.Dispose() }
}

try {
    New-Item -ItemType Directory -Path $stage | Out-Null
    $payload = Join-Path $stage 'fixture.exe'
    Add-Type -TypeDefinition 'public static class InstallerFixture { public static void Main() {} }' -OutputAssembly $payload -OutputType WindowsApplication
    & (Join-Path $PSScriptRoot 'write-artwork.ps1') -OutputDirectory $stage
    $setup = Join-Path $stage 'fixture-installer.exe'
    & $compiler /V2 "-DPRODUCT_NAME=$product" "-DCHALLENGE_EXTENSION=$extension" '-DINFO_PRODUCTVERSION=1.0.0' "-DARG_WAILS_AMD64_BINARY=$payload" "-DARG_WEBVIEW2_BOOTSTRAPPER=$payload" "-DARG_ARTWORK_DIR=$stage" "-DARG_OUTPUT=$setup" (Join-Path $PSScriptRoot 'project.nsi')
    Assert-True ($LASTEXITCODE -eq 0) 'Fixture installer compilation failed.'

    $principal = [Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Run-Setup $setup "/S /D=$custom" $false
        Assert-True (!(Test-Path -LiteralPath $custom)) 'Elevated setup created an installation folder.'
        Assert-True ($null -eq (Read-Location)) 'Elevated setup wrote installation state.'
        Write-Output 'PASS: elevated setup is refused before changing files or registration.'
        Write-Output 'SKIPPED: path and upgrade cases require an unelevated PowerShell session.'
        return
    }

    Write-Output 'Checking new installation in a custom folder.'
    Run-Setup $setup "/S /D=$custom"
    Assert-True ((Read-Location) -eq $custom) 'Custom installation folder was not recorded.'
    Assert-True ((Get-FileHash -LiteralPath "$custom\OhneGuessr.exe").Hash -eq (Get-FileHash -LiteralPath $payload).Hash) 'Payload was not installed in the selected folder.'
    $commandKey = $registry.OpenSubKey("Software\Classes\$product.Challenge\shell\open\command")
    try {
        Assert-True ($commandKey.GetValue('') -eq ('"' + $custom + '\OhneGuessr.exe" "%1"')) 'Challenge association does not point to the chosen folder.'
    } finally { $commandKey.Dispose() }

    # Emulate the registry written by released installers, which had no InstallLocation.
    $key = $registry.OpenSubKey($registryPath, $true)
    try { $key.DeleteValue('InstallLocation') } finally { $key.Dispose() }
    Write-Output 'Checking upgrade from legacy registration.'
    Run-Setup $setup "/S /D=$other"
    Assert-True ((Read-Location) -eq $custom) 'Legacy installation moved during upgrade.'
    Assert-True (!(Test-Path -LiteralPath $other)) 'Upgrade created a second installation.'

    Write-Output 'Checking upgrade from current registration.'
    Run-Setup $setup "/S /D=$other"
    Assert-True ((Read-Location) -eq $custom) 'Recorded installation folder was not retained.'
    Assert-True (!(Test-Path -LiteralPath $other)) 'Recorded-path upgrade created a second installation.'

    $keep = Join-Path $custom 'unrelated\keep.txt'
    New-Item -ItemType Directory -Path (Split-Path -Parent $keep) | Out-Null
    Set-Content -LiteralPath $keep -Value 'keep this file'
    $data = Join-Path $stage 'data\maps.json'
    New-Item -ItemType Directory -Path (Split-Path -Parent $data) | Out-Null
    Set-Content -LiteralPath $data -Value '{"fixture":true}'
    Write-Output 'Checking uninstall preserves unrelated files and data.'
    Run-Setup "$custom\uninstall.exe" "/S _?=$custom"
    Assert-True (!(Test-Path -LiteralPath "$custom\OhneGuessr.exe")) 'Uninstall left the application executable.'
    Assert-True ((Get-Content -LiteralPath $keep -Raw).Trim() -eq 'keep this file') 'Uninstall changed an unrelated file.'
    Assert-True ((Get-Content -LiteralPath $data -Raw).Trim() -eq '{"fixture":true}') 'Uninstall changed data outside the installation folder.'
    Assert-True ($null -eq (Read-Location)) 'Uninstall left the registration behind.'

    Write-Output 'Checking nonempty and unwritable destinations are rejected.'
    Run-Setup $setup "/S /D=$custom" $false
    Assert-True (!(Test-Path -LiteralPath "$custom\OhneGuessr.exe")) 'Fresh install accepted a nonempty folder.'
    Assert-True ($null -eq (Read-Location)) 'Rejected installation wrote registry state.'

    $blocked = Join-Path $stage 'blocked'
    New-Item -ItemType Directory -Path $blocked | Out-Null
    $originalAcl = Get-Acl -LiteralPath $blocked
    $denyAcl = Get-Acl -LiteralPath $blocked
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $rule = [Security.AccessControl.FileSystemAccessRule]::new($sid, 'CreateFiles,CreateDirectories', 'ContainerInherit,ObjectInherit', 'None', 'Deny')
    $denyAcl.AddAccessRule($rule)
    Set-Acl -LiteralPath $blocked -AclObject $denyAcl
    Run-Setup $setup "/S /D=$blocked\OhneGuessr" $false
    Assert-True ($null -eq (Read-Location)) 'Unwritable destination wrote registry state.'
    Write-Output 'PASS: custom path, legacy/current upgrades, single installation, file association, safe uninstall, nonempty and unwritable destinations.'
} finally {
    if ($originalAcl) { Set-Acl -LiteralPath $blocked -AclObject $originalAcl }
    $registry.DeleteSubKeyTree($registryPath, $false)
    foreach ($key in $classes) { $registry.DeleteSubKeyTree($key, $false) }
    $registry.Dispose()
    foreach ($folder in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('DesktopDirectory'))) {
        $shortcut = Join-Path $folder "$product.lnk"
        if (Test-Path -LiteralPath $shortcut) { Remove-Item -LiteralPath $shortcut }
    }
    $expected = [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetTempPath()) $product))
    if ((Test-Path -LiteralPath $stage) -and (Resolve-Path -LiteralPath $stage).Path -eq $expected -and $product -match '^OhneGuessr-InstallerTest-[a-f0-9]{32}$') {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
