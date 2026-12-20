#Requires -Version 5.1
# Simulate only SMBIOS. Exercise the real package and catalog validation, never install.
$ErrorActionPreference='Stop'
$installer=Join-Path $PSScriptRoot '..\Install-SignedDriver.ps1'
function Get-CimInstance([string]$ClassName) {
    if ($ClassName -ne 'Win32_BaseBoard') { throw "Unexpected query $ClassName" }
    foreach ($name in $MockBoardNames) { [pscustomobject]@{Product=$name} }
}
function Test-Board([string[]]$MockBoardNames,[string]$Profile,[string]$First,[string]$Second) {
    try {
        $info=& $installer -Profile $Profile -ValidateOnly -WhatIf
    } catch {
        if (!$First -and $_.Exception.Message -match 'does not match the .* profile|Expected one motherboard') { return }
        throw
    }
    if (!$First -or $info.Profile -ne $Profile -or $info.Block0 -ne $First -or
        $info.Block1 -ne $Second -or $info.Catalog -ne 'Valid') { throw "Invalid profile for $MockBoardNames" }
}
$pro='ProArt Z890-CREATOR WIFI'
Test-Board $pro Z890 '0xFE001210' '0xFE001310'
Test-Board '  proart z890-creator wifi ' Z890 '0xFE001210' '0xFE001310'
Test-Board 'ROG MAXIMUS Z890 EXTREME' Z890 '0xFE001210' '0xFE001310'
Test-Board 'Pro WS W890E-SAGE SE' W890 '0xF6801210' '0xF6801310'
Test-Board $pro W890
Test-Board 'Pro WS W890E-SAGE SE' Z890
Test-Board 'ProArt Z790-CREATOR WIFI' Z890
Test-Board 'ProArt Z890-CREATOR WIFI II' Z890
Test-Board 'Z890' Z890
Test-Board @($pro,'Other') Z890
Test-Board @() Z890
'PASS signed catalog and 11 simulated motherboard checks'
