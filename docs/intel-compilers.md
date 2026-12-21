# Intel C/C++ compilers: builds, sources and searches

This document records what we know about the old Intel C/C++ compilers for
Win32. It gives the builds that this repository has, the builds that we
want, the media that carried them, and the searches that we did. Read it
before you search again, so that you do not repeat work.

The trees and the procedures that make them are in `README.md`. This
document does not replace that file.

## 1. Builds in this repository

| Tree | Build | Build string in `icl.exe` / `mcpcom.exe` | Source |
|---|---|---|---|
| `icl-2.4/` | 2.4 P98012 (January 1998) | `Intel %s Version 2.4 P98012` / `Intel C/C++ Compiler Version 2.4 P98012` | `ICC98012.EXE`, Developer Insight CD, August 1998, disc 3 (`DESIGN/PERFTOOL/ICL24/EXES/`) |
| `icl-3.0/` | 3.0 98309 (November 1998) | `Intel %s Version 3.0 98309` / `Intel C Compiler Version 3.0 98309` | `P98309.EXE`, Developers Insight CD, May 1999, Technologies disc (`support/perfor~1/c/`) |
| `icl-4.0/` | 4.0 99100 | | evaluation release, archive.org `intel-c-compilers` |
| `icl-4.5/` | 4.5 00015 | | `c45eval.exe`, archive.org `programmer-2001-disc-2` |
| `icl-5.0.1/` | 5.0.1 010525Z | | archive.org `latest-versions-of-c` |
| `icl-6.0.078/` | 6.0 020321Z | | archive.org `intel-c-compilers` |
| `icl-8.0.046/` | 8.0 20040211Z | | archive.org `intel-c-compilers` |
| `icl-9.0.022/` | 9.0 20050809Z | | archive.org `intel-c-compilers` |

## 2. Builds that we want

| Build | Date (from the build number) | Why | Status |
|---|---|---|---|
| 2.4 P97176 | 25 June 1997 (day 176) | Shogo's `d3d.ren` (1998) and Blood II 1.0. First 2.4 release. | Not found |
| 2.4 P97241 | 29 August 1997 (day 241) | As P97176. Said to be on the VTune 2.5.2 CD. | Not found |
| 3.0 B98121 | 1 May 1998 | Shogo's `soft.ren` | Not found |
| 3.0 B98152 | 1 June 1998 | Shogo's `soft.ren` | Not found |
| 3.0 B98171 | 20 June 1998 | Shogo's `soft.ren`. Blood II 2.1 already matches 98309 well. | Not found |
| 5.0 (before 5.0.1) | 2000 | NOLF, NOLF2 | Not found |
| 4.5, builds other than 00015 | 2000 | NOLF, NOLF2 | Not found |

Priority: 2.4 P97176 and P97241 first, then the 3.0 betas.

The release notes of `P98309.EXE` (`Iccnotes.wri`) give the 3.0 builds
B98121, B98152, B98171 and 98309. Build 98309 adds Visual C++ 6.0 support
(`/Qvc6`).

## 3. Builds that we found but do not use

### 3.1 Intel C/C++ 2.4 Beta B97013 (January 1997)

This is the first beta of 2.4, before P97176. It is not a wanted build. Its
release notes say that its C++ support is "pre-Beta quality". Keep it for
the archive only.

- Source: archive.org item `storm-1` ("Storm #1 (4 CD Set)", a compilation
  CD of February 1997). File `Storm_1_CD3.iso`, entry `install/30.RAR`
  (6,890,847 bytes, LBA 110237 in the ISO). The RAR password is `storm`.
  The description lists it as "Intel C/C++ Compiler v2.4 Beta".
- SHA-256 of `30.RAR`:
  `212dda2b14ca660c3cc2037ed6ddd4922290320f60aad101c059045bdf3d1cb5`
- The RAR has an InstallShield setup (`ICL.Z`, `SETUP.EXE`) and also the
  unpacked files in `INTELC/PERFORM/`: `BIN/` (`ICL.EXE`, `MCPCOM.EXE`,
  `XILINK.EXE`, `XICL.EXE`, `PICKCOMP.EXE`, `NEWMERGE.EXE`), `LIB/`
  (`LIBM.LIB`, `LIBMMT.LIB`, `LIBIRC.LIB` and others),
  `INCLUDE/MMINTRIN.H` and `DOC/ICCNOTES.WRI`. It has no crack.
- Build strings: `Intel %s Version 2.4 Beta B97013` (`icl.exe`),
  `Intel C Compiler Version 2.4 Beta B97013` (`mcpcom.exe`).

| File | SHA-256 |
|---|---|
| `ICL.EXE` | `a960a0d4a8d4eb33ead408eee27ca558f171e98caa2253c279ae6b16f4b02e94` |
| `MCPCOM.EXE` | `0659f4a7f4ab77d21b1d3d452919d3b0ca9f4cc98046f248cdae44b708229dab` |
| `XILINK.EXE` | `56fe0beb23181f6ef9e6759434c88cb024b0f36b7a901c150362acf5e5b96f1e` |

### 3.2 Intel C/C++ 2.4 Beta 97071 (March 1997), not found

Intel's page `www1.intel.com/design/perftool/icl24/icl24ins.htm` (Wayback
capture of 15 April 1997) gives a second beta:

- `ftp://download.intel.com/design/perftool/icl24/exes/icc97071.exe`
  (5.19 MB, 03/18/97: compiler, release notes and manual)
- `ftp://download.intel.com/design/perftool/icl24/exes/icc97071.wri`
  (50 KB, release notes)

The Wayback Machine does not have these files.

## 4. How Intel distributed the builds

- **File names.** Intel named each 2.4 update `iccYYDDD.exe`, from the
  build number: `icc97071.exe` (beta), `ICC98012.EXE` (P98012). Thus the
  wanted 2.4 files are almost certainly `icc97176.exe` and `icc97241.exe`.
  The 3.0 patch is `P98309.EXE`. Use these names when you search an FTP
  mirror or a file list.
- **Download location (1997).**
  `ftp://download.intel.com/design/perftool/icl24/exes/`. The download page
  was `developer.intel.com/design/perftool/icl24/updates.htm`. The Wayback
  Machine does not have this page.
- **P97241 was a public update.** Intel's support page of 28 January 1998
  (`support.intel.com/support/performancetools/c/`, Wayback 19980128150026)
  says: "The most recent updates allow current users of the compiler to
  install new features and improvements provided by the Intel C/C++
  Compiler plug-in version 2.4 build P97241."
- **VTune CDs.** In February 1998 the compiler page said that the plug-in is
  "available as part of the VTune CD". The SPEC CPU95 disclosure
  `spec.org/cpu95/flags/DG-980213.txt` says: "The Intel C/C++ Compiler
  Version 2.4 P98012 is shipped as an upgrade to VTune 2.5". The disclosure
  `Compaq-971223.txt` refers to the documentation of VTune 2.4. VTune 3.0
  (planned for Q2 1998) carried the 3.0 plug-in.
- **Developer Insight CDs.** The August 1998 disc has `ICC98012.EXE` under
  `DESIGN/PERFTOOL/ICL24/EXES/`. Thus, the 1997 and early-1998 issues
  probably have P97176 or P97241 at the same path.
- **3.0 front end.** Intel's V3.0 technical notes say that 3.0 uses
  version 2.37 of the EDG front end.

## 5. Leads for a human follow-up

These media probably carried a wanted build, but we did not find them
online:

1. **Developer Insight CDs of 1997 to early 1998** (for example November
   1997 and February 1998). Look for `DESIGN/PERFTOOL/ICL24/EXES/` with
   `icc97176.exe` or `icc97241.exe`.
2. **Developer Insight, February 1999, Technologies disc.** The "Products
   Two and Tools" disc of February 1999 is on archive.org. Its compiler
   pages (`vtune/icl/index.htm`, `design/perftool/icl24/index.htm`) say
   "This page is on the Technologies disc". The Technologies disc is not
   online. It can have a 3.0 build from before 98309.
3. **VTune 2.5 and VTune 2.5.2 product CDs** (late 1997, 2.4 P97241) and the
   **VTune 3.0 CD** (1998, 3.0 B98xxx).
4. **A mirror of `ftp://download.intel.com/design/perftool/icl24/exes/`** from
   1997 to 1998, or any file collection with `icc97176.exe`,
   `icc97241.exe`, `icc98121.exe`, `icc98152.exe` or `icc98171.exe`.

## 6. Searches done (do not repeat)

### 6.1 archive.org items examined

| Item | Result |
|---|---|
| Developer Insight, May 1998 (`Intel_Technology_May_1998_Developer_Insight_CD-ROM`) | 2.4 P98012 only |
| Developer Insight, August 1998, three discs (`intel-developer-insight-august-1998-1` and others) | 2.4 P98012 (`ICC98012.EXE`) |
| Developer Insight, November 1998 (`Intel_Developers_Insight_CD-ROM_November_1998`) | no compiler files |
| Developer Insight, February 1999, "Products Two and Tools" (`Intel_Developers_Insight_CD-ROM_Products_Two_and_Tools_February_1999`) | HTML pages only, no compiler files (see 5.2) |
| Developers Insight, May 1999 (`Intel_Technologies_Developers_Insight_CD-ROM_May_1999`, `intel-developers-insight-05-99`) | 3.0 98309 patch, 4.0 evaluation (`compeval.exe`) |
| VTune 2.5.2 packages `TRYVTUNE.EXE`, `VTUNE252.EXE` (August 1998) | no compiler |
| `intel-c-compilers`, `latest-versions-of-c` | 4.0 and later only |
| `storm-1` (Storm #1, February 1997) | 2.4 Beta B97013 (see 3.1) |
| `twilight-cd04`, `cdmenu-july-96-vol-2`, `boi-jul-96`, `crazybytes-cd07`, `windows-nt-4-custom-retro-nl` | VTune 2.0 only (from their descriptions) |
| `twilight-cd43`, `iclv.-4.0` | icl 4.0 |
| `onyxdvd-42`, `onyxdvd-47` | icl 9.0 |
| `pc-compilers-99-cd`, `99_20250914_202509` ("Программисту 99"), `programmers-handbook-issue-3`, `cd-dev-mi-2` | no Intel compiler (file lists) |
| Compiler preservation catalog (`project:"compiler-preservation-archive"`, 991 items) | Intel 5.0.1 and later only; nothing at link 5.10.7287 |
| `intel-3-d-scalability-toolkit-build-1-0-1-a-1997`, `mmx_cd`, `intel-architecture-labs-internet-media-initiative-1998` | not likely (titles and descriptions only) |
| Intel Architecture Labs Software Developer CDs (1995, July 1996) | too early |

The descriptions of all Twilight items (531 results) and of all software
items with "intel" and "compiler" were searched for "Intel C", "VTune" and
the build numbers.

### 6.2 Wayback Machine (captures of 1996 to 2000)

- `developer.intel.com/design/perftool/*`: `icl24/` (24 February 1998,
  P98012 page), `vtune/`, `vtcd/` (1999 stubs only).
- `www.intel.com/design/perftool/*` and `www1.intel.com/design/perftool/*`:
  `icl24/` and `icl24/icl24ins.htm` (April 1997, beta 97071, see 3.2).
- `support.intel.com/support/performancetools/*`: `c/` (January 1998,
  P97241 text), `c/V2_4.HTM`, `c/V3_0.HTM` (1999 technical notes, no
  builds).
- `ftp://download.intel.com/design/perftool/*`, `download.intel.com/vtune/*`,
  `ftp.intel.com/pub/*`, `developer.intel.com/vtune/*`: no captures of
  `icc9*.exe` or other compiler files.

### 6.3 Web searches

Searches for P97176, P97241, B98121, B98152, B98171, `icc97176.exe`,
`icc97241.exe`, `icc98012.exe` and similar names found nothing. WinWorld
and vetusware searches found nothing. The SPEC CPU95 flag disclosures on
spec.org give only 2.4 P98012 (`DG-980213.txt`) and the general name
"Plug-In 2.4" (`Intergraph-970916.txt`, `Intel-981027.txt`,
`Compaq-971223.txt`).

## 7. Related: link 5.10.7287

Shogo and Blood II need this linker (see "Wanted: link 5.10.7287" in
`README.md`). Blood II also needs it for the incremental link of
`LAUNCH.DLL`. The linkers in this table are not build 7287. They add to the
table in `README.md`.

| Source (archive.org) | `link.exe` | SHA-256 of `link.exe` |
|---|---|---|
| Windows NT 5.0 DDK for Beta 2, September 1998 (`msdn-beta-september-1998-x03-85601`, `CABS/I386/NBIN_DDK.CAB`) | 5.12.8181 (with `mspdb50.dll` 6.00.7156) | `62a80af374052f78c82d7e1407b662646fc80425aa38b63ea6d67ee0ff3cd259` |
| Windows 98 DDK, October 1998 (`msdn-disc6-october-1998-x03-86662`, `CABS/I386/BINS_DDK.CAB`) | 5.12.8181 (the same file) | as above |
| Windows CE Platform Builder 2.11, disc 4, December 1998 (`windowsceplatformbuilderv211_x0405379`, `SDK/BIN/I386/LINK.EXE`) | 5.12.8069 | `8c0a7582dfeb5f4f7bfccbe922d577ac18fbbc5fd612007b659075b97bf8cf73` |
| Windows CE Platform Builder 2.11, disc 1 (`CEPB/CEPB211/BIN/link.exe`) | 6.01.8285 | `7421b37d13b617912f784e211ced0065355e169571bdad281c67e18194bf95d3` |
| Windows 95 DDK, April 1998 (`x03-63160_041998_Windows95_DDK.iso.7z`) and `win95_ddk.zip` (June 1998) | only `MSVC20/LINK.EXE` (Visual C++ 2.0) | |
| Windows CE Platform SDK (H/PC) 2.0, February 1998 (`MPLATSDK.20`) | no linker | |
| Smart Card DDK Beta 2, 1997 (`ms-smartcard-ddk-win95nt-b2`) | no linker | |

`msdn-jan-98-disk3` (January 1998) has only `WINDOWS_95.ISO`. We did not
find a Platform SDK of early 1998 on archive.org. Build 7287 is between the
Platform SDK of November 1997 (5.10.7168) and 5.12.8069.

## 8. Procedures that help

- **List an ISO on archive.org without a download.** Open
  `https://archive.org/download/<item>/<file.iso>/`. The page lists all
  files with their dates and sizes.
- **Get one file from an ISO.** Use
  `https://archive.org/download/<item>/<file.iso>/<path>` (encode `/` in
  `<path>` as `%2F`). This URL does not accept byte ranges.
- **Get part of a file in an ISO.** The ISO itself accepts HTTP byte ranges.
  Read the ISO 9660 directory (the primary volume descriptor is at sector
  16) to find the LBA and the size of the file. Then request
  `LBA * 2048` to `LBA * 2048 + size - 1`. Use this to read only the header
  of each RAR in a compilation CD, and to download only the RAR that you
  need.
- **Wayback Machine.** Use the CDX API
  (`https://web.archive.org/cdx/search/cdx?url=<prefix>&matchType=prefix`)
  to list captures. Get the raw page with
  `https://web.archive.org/web/<timestamp>id_/<url>`. The service limits
  the request rate (HTTP 429). Wait between requests.
- **Unpack.** RAR and CAB: 7-Zip (`7zz`). InstallShield 5 cabinets:
  `unshield`. InstallShield 3 archives: `is3.py`.
