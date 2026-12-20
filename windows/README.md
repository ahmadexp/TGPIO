# TGPIO on Windows

Author: Ahmad Byagowi

## Time Card Studio

[![Get Time Card Studio from the Microsoft Store](../assets/microsoft-store-badge.svg)](https://apps.microsoft.com/detail/9NQJ789T89VQ)

Time Card Studio 1.55.1 lets you monitor both motherboard pins, log timestamps
and measure intervals on Windows 11 x64 without a PCIe Time Card.
The Windows driver installer supports **ASUS Pro WS W890E-SAGE SE**,
**ASUS ROG MAXIMUS Z890 EXTREME** and **ASUS ProArt Z890-CREATOR WIFI**.
For ProArt, follow the [board-specific instructions](#proart-z890-creator-wifi).
See the [additional ASUS and ASRock models](#asus-and-asrock-motherboard-coverage)
for the rest of the PTM Readiness list. The linked Studio and Hardware Setup
releases predate ProArt and the nine additional models.

Install Studio from the [Microsoft Store](https://apps.microsoft.com/detail/9NQJ789T89VQ)
or extract the [offline ZIP](https://github.com/Time-Appliances-Project/Time-Card/releases/tag/windows-studio-v1.55.1)
and run `TimeCardControlCenter.exe`. In **TGPIO Control Panel**, select
**Connect TGPIO** if available. Monitoring starts immediately and you can
skip setup.

### First-time setup

If Studio shows **Set up motherboard timing**, leave the panel open.
An administrator runs Hardware Setup **once per PC** to install the local
hardware service and Microsoft-signed TGPIO driver.

- In the **Microsoft Store** edition, **Open setup guide** brings you here.
  [Download Time Card Hardware Setup](https://github.com/Time-Appliances-Project/Time-Card/releases/download/windows-studio-v1.55.0/TimeCardHardwareSetup-1.55.0-x64.exe)
  and run it as administrator.
- In the **offline edition**, select **Run Hardware Setup** to start the
  included installer.

1. Check that Windows shows **ASIX Electronics Corporation** as the publisher.
   In Hardware Setup, select the motherboard profile shown in Studio.
2. To monitor without changing permissions, clear the prefilled account field.
   To configure pins, enter the Windows account you use for Studio, choose
   **Configuration** and check **Allow this account to configure TGPIO pins**.
3. Select **Install / repair**.

Studio checks every five seconds for up to five minutes after you select
either setup button. It connects automatically when the hardware is ready.
If the checks time out, select **Check and connect**. If you left the panel,
reopen it and select **Connect TGPIO** when available.

<details>
<summary>See the first-time setup screens for both editions</summary>

**Microsoft Store**

![Store edition showing the detected Z890 profile and Open setup guide](../assets/time-card-studio/setup-store.png)

**Offline ZIP**

![Offline edition showing the detected Z890 profile and Run Hardware Setup](../assets/time-card-studio/setup-offline.png)

</details>

### TGPIO Control Panel screenshots

The **Pin controls** tab shows both pins side by side. Connecting starts
monitoring and leaves both pin configurations unchanged.

![Pin controls for TGPIO 0 and TGPIO 1, including direction, input edge and output timing](../assets/time-card-studio/pin-controls.png)

<details>
<summary><strong>Timestamp log</strong> (hardware timestamps and CSV export)</summary>

![Raw hardware timestamp table with event counters, intervals and phase](../assets/time-card-studio/timestamp-log.png)

</details>

<details>
<summary><strong>TDC</strong> (time between edges on the two inputs)</summary>

![Time-to-digital measurement controls with start pin selection, cable correction and an interval plot](../assets/time-card-studio/tdc.png)

</details>

<details>
<summary><strong>Clock &amp; calibration</strong> (output clock and loopback phase calibration)</summary>

![Output scheduling clock, offset, rate trim and loopback phase calibration controls](../assets/time-card-studio/clock-calibration.png)

</details>

<details>
<summary><strong>Settings &amp; activity</strong> (capture polling and activity log export)</summary>

![Capture polling interval, log size, signal-loss settings and activity log](../assets/time-card-studio/settings-activity.png)

</details>

## Driver and command-line tool

**Studio users can skip the manual driver installation below.** Hardware
Setup installs the driver and the broker service Studio uses to access it.
The standalone PowerShell installer installs only the driver.

The Windows package includes a root-enumerated KMDF driver (`tgpio.sys`)
and a command-line tool (`tgpioctl.exe`). The driver uses the motherboard
profile's register addresses, so it works even when firmware omits the
TGPIO devices from ACPI. Each register block spans `0x38` bytes.

The kernel driver works in raw ART cycles. It uses the invariant TSC,
CPUID leaf `0x15` and `IA32_TSC_ADJUST` to calculate ART time and provides
a TSC-bracketed cross-timestamp. Applications convert these readings to
wall-clock time in user space.

## Microsoft-signed driver, version 18.0.0.4

[Download the signed x64 release](https://github.com/ahmadexp/TGPIO/releases/tag/windows-18.0.0.4)
or use the identical files in [releases/18.0.0.4](releases/18.0.0.4).
The driver catalog is signed by **Microsoft Windows Hardware Compatibility
Publisher**. Microsoft approved the package for **Windows 11 Client 25H2 x64**.
The package retains Ahmad Byagowi as its provider and author.

The release includes the original signed SYS, INF, catalog and icon, the
matching `tgpioctl.exe`, checksums, license and release metadata. A source build
produces a new binary and needs its own signing process.

### Install the signed release

Open x64 PowerShell as administrator in the repository's `windows` directory.
Run **only the command matching your motherboard**.

```powershell
# ASUS Pro WS W890E-SAGE SE
.\Install-SignedDriver.ps1 -Profile W890

# ASUS ROG MAXIMUS Z890 EXTREME or ProArt Z890-CREATOR WIFI
.\Install-SignedDriver.ps1 -Profile Z890
```

Choose the profile for the actual motherboard. The installer verifies the
package checksums and Microsoft catalog, creates or locates `ROOT\TGPIO`,
keeps the device disabled while binding the driver and setting the address
profile, then enables it and reads each configured block. It does not change boot or
Windows security settings and does not arm either pin.

To check the package and motherboard without installing:

```powershell
.\Install-SignedDriver.ps1 -Profile W890 -ValidateOnly
```

| Profile | Motherboard | Block 0 | Block 1 | Signed-driver validation |
|---|---|---|---|---|
| W890 | ASUS Pro WS W890E-SAGE SE, BIOS 0603 | `0xF6801210` | `0xF6801310` | Wired loopback before and after warm restart; 10 captured rising edges per run, all nine intervals 25,000,000 ART ticks |
| Z890 | ASUS ROG MAXIMUS Z890 EXTREME, BIOS 3401 | `0xFE001210` | `0xFE001310` | Driver installation and read-only interface checks on Windows build 26300; loopback and warm restart remain unqualified |
| Z890 | ASUS ProArt Z890-CREATOR WIFI | `0xFE001210` | `0xFE001310` | Reported working by the board owner. No Windows loopback or restart measurements recorded here. |

## ASUS and ASRock motherboard coverage

The board owner tested TGPIO on these nine additional models. The table
separates the signal routing reported in the survey from Windows software
checks. A signal under the BGA does not provide an external header.

| Manufacturer | Windows product name | Survey label | TGPIO access |
| --- | --- | --- | --- |
| ASRock | SP2C741D16-2T | SP2C741D16-2T | Two U.FL connectors |
| ASRock | W790D8UD-1L1N2T/BCM | W790D8UD-1L1N2T/BCM | Two U.FL connectors |
| ASUS | Pro WS W790E-SAGE SE | W790SE | One signal under BGA |
| ASUS | ROG MAXIMUS Z790 EXTREME | Z790 Maximus Extreme | One signal under BGA |
| ASUS | ROG STRIX Z690-I GAMING WIFI | Z690-I | One signal under BGA |
| ASUS | ROG STRIX Z790-G GAMING WIFI | Z790-G WIFI | One signal under BGA |
| ASUS | ROG MAXIMUS Z690 EXTREME | Z690-Extreme | One signal under BGA |
| ASUS | Pro WS W790-ACE | W790-ACE | One signal under BGA |
| ASUS | ROG STRIX Z790-I GAMING WIFI | Z790-I | One signal under BGA |

The two ASRock models use `FE00Dual` with blocks 0 and 1 at `0xFE001210`
and `0xFE001310`. The seven ASUS models below use `FE00Single` with only
block 0 at `0xFE001210`. These mappings come from the owner's tests.
Single-block setup disables the second block. Dual-input TDC requires two blocks.

Only the full listed product names select a board. Matching ignores case and
outer spaces. The ASRock W790D8UD-1L1N is a different model. The
[W790D8UD manual](https://download.asrock.com/Manual/W790D8UD-1L1N2TBCM.pdf)
specifies the two TGPIO headers for the 1L1N2T/BCM variant.

Adapted from the [PTM Readiness table](https://github.com/Time-Appliances-Project/wiki/wiki/PTM-Readiness) by the Open Compute Project Foundation and contributors ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)). Model names are expanded for Windows and grouped by physical access.

Use the updated installer. Run the matching check in Windows PowerShell.
Verify the exact model, valid catalog, block count and addresses before
running the same command without `-ValidateOnly` as administrator.

```powershell
# ASRock SP2C741D16-2T or W790D8UD-1L1N2T/BCM
.\Install-SignedDriver.ps1 -Profile FE00Dual -ValidateOnly

# The seven ASUS models in the table above
.\Install-SignedDriver.ps1 -Profile FE00Single -ValidateOnly
```

Check `tgpioctl.exe info` and `tgpioctl.exe status 0` after installation.
Check `status 1` only for a two-block profile. Use the updated Studio and
broker for the graphical controls. The original signed driver stays unchanged.

### ProArt Z890-CREATOR WIFI

Use the updated installer from this repository. The original release ZIP
and Hardware Setup 1.55 predate the ProArt profile. The signed driver files
are unchanged. The Studio panel requires both the updated app and broker.
The command-line utility can read the driver independently.

Start with a non-installing check from the `windows` directory.

```powershell
.\Install-SignedDriver.ps1 -Profile Z890 -ValidateOnly
```

The check validates the catalog, package hashes and exact board name.
It displays the expected addresses without probing hardware. Confirm the
address pair against the target firmware before installation. A chipset
label or PTM support alone cannot establish the address map.

After installation, use elevated x64 PowerShell to check both blocks.

```powershell
$ctl = '.\releases\18.0.0.4\Tools\tgpioctl.exe'
& $ctl info
& $ctl status 0
& $ctl status 1
& $ctl info
```

Check that the addresses match the table and the ART counter advances.
These queries leave the pins unchanged.

**ACPI advertising is optional.** The Z890 validation system does not expose
the TGPIO ACPI nodes. A missing ACPI device does not establish absence of the
hardware. Verify the actual address and pin configuration on other boards.

The signed INF contains the W890 defaults. The installer applies the Z890
profile through supported service parameters before starting the device,
without modifying any signed file. Use the installer again for future package
reinstallations so the correct profile is reapplied.

Windows can retain an old test-signed package when its INF is identical to
the signed release. If the installer reports that condition, identify only
the TGPIO `oemNN.inf` in Device Manager or `pnputil /enum-drivers`, export it
for recovery, then uninstall that package before rerunning the installer:

```powershell
# Substitute the actual TGPIO package name. Do not use another device's INF.
pnputil /export-driver oemNN.inf C:\TGPIO-backup
pnputil /delete-driver oemNN.inf /uninstall
```

### Timing and feature coverage

The signed driver can load with Memory Integrity running. **Precision ART/TSC
timing still requires a boot without the Windows hypervisor.** A successful
installation or `info` query does not qualify timing in a virtualized boot.
The W890 loopback checks ran with test signing off in temporary bare-metal
boots; normal Windows protections were restored afterward. These checks
measure raw ART intervals and do not establish external UTC accuracy or
Secure Boot qualification.

## Scope (v1 bring-up)

Ported: hardware periodic output (toggle engine, grid-aligned start,
late-arm guard, level-flop parity tracking, glitch-free polarity invert,
PM-paused compare rewrites), external timestamp input with per-edge
selection, capture/event-count readout, ART/TSC crosststamps.

Not yet ported: asymmetric duty (needs the per-edge PIV service loop),
one-shot pulses, phase nudging/servo, auto-polarity, PPS, discipline.

## Host-side tests

`tests/host/run.sh` compiles `hw.c`/`art.c` against stub kernel headers and
unit-tests the programming sequences (arm ordering, flop parity, late-arm
guard, PM-paused rewrites) on any machine with a C compiler -- no WDK
needed. Run it after touching `hw.c`.

## Build

On the Windows test machine, install Visual Studio (Community is fine) with
C++ workload plus the matching [WDK](https://learn.microsoft.com/windows-hardware/drivers/download-the-wdk),
or use a standalone EWDK ISO. Then:

```bat
cd windows
build.cmd
```

Outputs: `driver\x64\Release\tgpio\` (driver package) and `out\tgpioctl.exe`.

For the W890 qualification workstation, build with
`Prepare-Submission.ps1 -Board W890`. This selects the verified ACPI ranges
at 0xF6801210 and 0xF6801310 before catalog creation. The default package
uses the Z890 addresses.

Windows quiesces the pins before leaving D0. On resume, the driver reads the
current ART calibration and restores the input edge selection. A scheduled
output returns to the off state. Read the hardware clock and arm a new first
edge after wake, since an absolute deadline can expire during sleep.

## Unsigned Microsoft signing submission

`Prepare-Submission.ps1` builds a Release x64 package without test signatures,
runs INF and catalog validation, and creates a CAB for the signing partner.
Use an x64 Visual Studio 2022 developer environment with the WDK build tools.
Restore the pinned, matching SDK/WDK packages before running it:

```powershell
nuget restore packages.config -PackagesDirectory packages -NonInteractive
.\Prepare-Submission.ps1
```

Start with no `out/signing` directory. The output includes
`out/signing/TGPIO-18.0.0.4-x64-unsigned.cab`, matching PDB symbols, the control
tool, checksums, build logs, and a source-revision record. The CAB contains
`tgpio.sys`, `tgpio.inf`, `tgpio.cat`, `tgpio.ico` and `tgpio.pdb` inside a
`TGPIOx64` subfolder. The signing partner must sign the CAB and complete the
Microsoft Hardware Dev Center submission before installation on a normal
Windows system.

The compiler/linker target is explicitly Windows 10 1709 (build 16299),
matching the INF's minimum build. KMDF remains 1.15. The pinned WDK version
is the build tool version, not the minimum Windows version. Catalog checks
cover x64 Windows 10 1709 through the listed Windows 11 25H2 target.
These checks do not constitute runtime, HLK, Secure Boot or HVCI validation;
the bare-metal restrictions below still apply.

The `Windows signing package` workflow builds this same package on a Windows
runner and retains its logs and artifacts. It does not hold a signing key,
install the driver, or upload a submission to Microsoft.

## Install a locally built test package

The build test-signs the driver. Enable test signing once and reboot:

```bat
bcdedit /set testsigning on
shutdown /r /t 0
```

Then install the driver package and create the root-enumerated device
(devcon ships with the WDK under `Tools\x64`):

```bat
pnputil /add-driver driver\x64\Release\tgpio\tgpio.inf /install
devcon install driver\x64\Release\tgpio\tgpio.inf ROOT\TGPIO
```

Windows will warn that the driver is test-signed; accept. If `devcon` is
not on PATH it lives in the WDK under `Tools\x64\devcon.exe`.

After installation, Device Manager lists **Intel Time-Aware GPIO (TGPIO)**
under **System devices** and loads the custom icon bundled with the driver package:

![TGPIO custom icon in Windows Device Manager](../assets/windows-device-manager-tgpio.png)

To change MMIO addresses, edit
`HKLM\SYSTEM\CurrentControlSet\Services\tgpio\Parameters`
(`Addr0Low/High`, `Addr1Low/High`, `MmioSize`, `UseSecond`,
`ArtFrequencyHz`) and restart the device (`devcon restart ROOT\TGPIO`).
Client SKUs often report the TSC/ART ratio but not the crystal frequency
in CPUID leaf 0x15; if `tgpioctl info` fails to start, set
`ArtFrequencyHz` (e.g. 38400000 for a 38.4 MHz crystal).

## Timing test environment

For a deliberate timing qualification boot:

- **Disable Hyper-V / virtualization-based security** (Memory Integrity /
  Core Isolation, WSL2, Hyper-V features). Under a hypervisor the TSC can
  be offset or virtualized, which silently breaks the TSC-to-ART
  correlation this driver depends on. Bare metal only.
- A locally built test package requires test signing. The Microsoft-signed
  release above does not require a test certificate or test signing.
- The TGPIO MMIO blocks must not be power-gated by firmware; use the same
  BIOS settings as the Linux DUT if this is the same platform class.

## Usage

```bat
tgpioctl info                 :: ART frequency, ratio, crosststamp
tgpioctl output 0 1s align    :: 1 PPS on block 0, edges on UTC seconds
tgpioctl input 1 rising       :: capture rising edges on block 1
tgpioctl watch 1              :: poll and print captures with UTC times
tgpioctl status 0             :: raw block state
tgpioctl invert 0             :: fix polarity if the waveform is inverted
tgpioctl stop 0
```

Successful Windows bring-up with both TGPIO MMIO blocks detected and block 0
armed for a UTC-aligned 1 Hz periodic output:

![TGPIO running on Windows](../assets/windows-tgpioctl-success.png)

## Bring-up test plan

1. `tgpioctl info` -- sanity: ART frequency matches the Linux DUT
   (CPUID 15h crystal), TSC bracket small.
2. Loopback block 0 -> block 1 (or onto the Saleae): `tgpioctl output 0 1s`,
   confirm a 1 Hz square wave on the pin.
3. `tgpioctl input 1 rising` + `tgpioctl watch 1` -- event count advances
   1/s, capture-to-capture deltas within a few ART cycles of nominal.
4. `tgpioctl output 0 1s align` -- compare edge times on the analyzer
   against a reference PPS; expect crystal-ppm drift (no discipline yet).
5. Polarity: same caveat as Linux -- the level flop is write-only and
   nondeterministic after power cycles; use `invert` if the waveform is
   upside down.

## Safety notes

- The device maps raw physical MMIO; the INF restricts open to
  Administrators/SYSTEM. Wrong `Addr*` values can touch unrelated hardware
  -- keep the Linux-verified addresses.
- Register writes while a block runs follow the same rules as Linux: full
  disable/arm cycles only, PIV/COMPV hot rules enforced in `hw.c`.
