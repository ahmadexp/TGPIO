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
        [string]$info.Block1 -ne $Second -or $info.BlockCount -ne (1+[int][bool]$Second) -or $info.Catalog -ne 'Valid') { throw "Invalid profile for $MockBoardNames" }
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
foreach ($model in 'SP2C741D16-2T','W790D8UD-1L1N2T/BCM') {
    Test-Board $model FE00Dual '0xFE001210' '0xFE001310'
    Test-Board $model FE00Single
    Test-Board $model Z890
}
foreach ($model in @(
    'Pro WS W790E-SAGE SE',
    'ROG MAXIMUS Z790 EXTREME',
    'ROG STRIX Z690-I GAMING WIFI',
    'ROG STRIX Z790-G GAMING WIFI',
    'ROG MAXIMUS Z690 EXTREME',
    'Pro WS W790-ACE',
    'ROG STRIX Z790-I GAMING WIFI')) {
    Test-Board $model FE00Single '0xFE001210'
    Test-Board $model FE00Dual
    Test-Board $model Z890
}
Test-Board '  pro ws w790-ace  ' FE00Single '0xFE001210'
Test-Board 'W790D8UD-1L1N' FE00Dual
Test-Board 'SP2C741D16X-2T' FE00Dual
Test-Board 'ROG STRIX Z790-I GAMING WIFI II' FE00Single
Test-Board 'Z690-I' FE00Single
Test-Board 'ROG MAXIMUS Z890 EXTREME' FE00Dual
'PASS signed catalog and 44 simulated motherboard checks'
