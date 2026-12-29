# toolchain/ -- the compilers (not in the repository)

The build runs the original 2000-era Windows compilers under Wine, inside
the build container. They are not redistributable, so this directory is
gitignored except for this file, `fetch.sh`, `msi.py` and `is3.py`, which assemble it
from public copies of the original media:

```sh
make toolchain                          # every tree, in the build container
make shell  # then: bash toolchain/fetch.sh icl-4.0      (just one tree)
            #       bash toolchain/fetch.sh --force ...  (rebuild a tree)
```

Each download is checked against a pinned SHA-256, and each finished tree
against a digest of every file in it, so the result is byte-for-byte the
toolchain this source was matched with. A tree that is already present and
verified is left alone. The downloads (about 7 GB) are kept in
`toolchain/downloads/`, so a rerun fetches nothing; delete that directory
once the trees are built if you want the space back. `make` checks that the
four compiler executables exist before it starts.

| Directory | What | Used for | Size |
|---|---|---|---|
| `msvc-4.00-5270/` | Microsoft Visual C++ 4.0, from the CD: `BIN/` (`cl.exe` 10.00.5270, back end `c2.exe`, `link.exe` 3.00.5270, the PDB writer `mspdb40.dll`, `msvcrt40.dll` 4.00.5270 for the tools), `INCLUDE/`, `LIB/` and `MFC/` (MFC 4.0: `INCLUDE/`, `LIB/`) | Shogo's `CRegMgr32` (shogosrc: the six functions in `Shogo.exe` are byte-identical with `/O2`) | 94 MB |
| `msvc-4.10-6038/` | Microsoft Visual C++ 4.1, same layout: `cl.exe` 10.10.6038, `link.exe` 3.10.6038, `mspdb41.dll`, `msvcrt40.dll` 4.10.6038; MFC 4.1 | as `msvc-4.00-5270` | 97 MB |
| `msvc-4.20-6166/` | Microsoft Visual C++ 4.2, same layout: `cl.exe` 10.20.6166, `link.exe` 4.20.6164, `mspdb41.dll`, `msvcrt40.dll` (it forwards to `msvcrt.dll`) and `msvcrt.dll` 4.20.6201; MFC 4.2 | as `msvc-4.00-5270` | 120 MB |
| `msvc-5.00-7022/` | Microsoft Visual C++ 5.0 RTM, as the CD installs it: `BIN/` (`cl.exe` 11.00.7022, back end `c2.exe`, `link.exe` 5.00.7022, the PDB writer, `msvcrt.dll` 5.00.7022 for the linker), `INCLUDE/`, `LIB/` and `MFC/` (MFC 4.2: `INCLUDE/`, `LIB/`) | candidates for testing, not used by the build | 116 MB |
| `msvc-5.00-7153/` | Microsoft Visual C++ 5.0 with Visual Studio 97 Service Pack 2: `BIN/` (`cl.exe` 11.00.7022, `c1xx.dll` 11.00.7149, back end `c2.exe` 11.00.7153, `link.exe` 5.02.7132, the PDB writer, `msvcrt.dll` 5.00.7128 for the linker), `INCLUDE/`, `LIB/` (SP2's C runtime) and `MFC/` (MFC 4.2: `INCLUDE/`, and `LIB/` with SP2's libraries) | candidates for testing, not used by the build | 119 MB |
| `msvc-5.00-7303/` | Microsoft Visual C++ 5.0 with Visual Studio 97 Service Pack 3: `BIN/` (`cl.exe`, back end `c2.exe` 11.00.7303, `link.exe` 5.10.7303, the PDB writer, `msvcrt.dll` 5.00.7303 for the linker), `INCLUDE/`, `LIB/` (SP3's C runtime) and `MFC/` (MFC 4.2: `INCLUDE/`, and `LIB/` with SP3's `nafxcw.lib` and the other libraries) | LithRez 1.00 and TProcessor's StdLith and zlib (lithtools); Shogo and Blood II (their C runtime, and MFC in `Shogo.exe`, `ShogoSrv.exe`, `BLOOD2.EXE` and `cdaudio.dll`) | 117 MB |
| `msvc-7.00-9466/` | Microsoft Visual C++ .NET 2002 (7.0) command-line tools: `bin/` (`cl.exe`, back end `c2.dll` 13.00.9466, `link.exe` 7.00.9466, `lib.exe`, `ml.exe`, `rc.exe`, the PDB writer and the `msvcr70`/`msvcp70` DLLs they run on), `include/`, `lib/` (CRT), `atlmfc/` (ATL 7.0, MFC 7.0 static and DLL libraries) and `PlatformSDK/` (`include/`, `lib/`) | Delta Force: Black Hawk Down's `pack.exe` and `UPDATE.EXE` (their Rich headers name 13.00.9466 and link 7.00) | 235 MB |
| `msvc-7.10-3077/` | Microsoft Visual C++ .NET 2003 (7.1) command-line tools: `bin/` (`cl.exe`, back end `c2.dll` 13.10.3077, `link.exe` 7.10.3077, `lib.exe`, `ml.exe`, `rc.exe`, the PDB writer and the `msvcr71`/`msvcp71` DLLs they run on), `include/`, `lib/` (CRT), `atlmfc/` (ATL 7.1, MFC 7.1 static and DLL libraries) and `PlatformSDK/` (`include/`, `lib/`) | Contract J.A.C.K.: every Monolith binary of it (their Rich headers name 13.10.3077 throughout) | 235 MB |
| `msvc-10.00-40219/` | Microsoft Visual C++ 2010 SP1 (10.0) command-line tools, x86: `bin/` (`cl.exe`, back end `c2.dll` 16.00.40219, `link.exe` 10.00.40219, `lib.exe`, `ml.exe`, the PDB writer and the `msvcr100`/`msvcp100` DLLs), `include/`, `lib/` (CRT). No MFC or ATL | BloodRayne and BloodRayne 2, the *Terminal Cut* editions (bloodraynesrc) | 108 MB |
| `msvc-14.16-27054/` | Microsoft Visual C++ 2017 (15.9.87) command-line tools, x64 for x64: `bin/` (`cl.exe`, back end `c2.dll` 19.16.27054, `link.exe` 14.16.27054, `lib.exe`, `ml64.exe`, the PDB writer and the runtime DLLs), `include/`, `lib/` (CRT). It needs 64-bit Wine | BloodRayne Betrayal: Fresh Bites (bloodraynesrc). Its own compiler is 19.16.27045: see "Wanted: Visual C++ 19.16.27045" | 214 MB |
| `msvc-6.00-9782/` | Microsoft Visual C++ 6.0 SP6 command-line tools, portable layout: `VC98/` (`Bin/CL.EXE`, back end `C2.DLL` 12.00.9782, `LINK.EXE`, `LIB.EXE`, headers, CRT and MFC libraries) and `Common/MSDev98/Bin/` (`RC.EXE`) | the default compiler (game DLLs, `NOLF.exe`, `sres.dll`), and the linker, librarian and resource compiler for everything but `ltmsg.dll` | 176 MB |
| `msvc-6.00-8799/` | Visual C++ 6.0 SP4 compiler (`BIN/cl.exe` 12.00.8804, back end `c2.dll` 12.00.8799), linker and librarian, with its own `INCLUDE/`, `LIB/`, `MFC/` | the 21 objects of Delta Force: Black Hawk Down's `dfbhd.exe` that its Rich header names as build 8799 (dfsrc) | 132 MB |
| `msvc-6.00-8966/` | Visual C++ 6.0 SP5 compiler (`BIN/cl.exe` 12.00.8804, back end `c2.dll` 12.00.8966), linker and librarian, with its own `INCLUDE/`, `LIB/`, `MFC/` | NOLF2's game DLLs, launcher and dedicated server (their Rich headers name C++ build 8966) | 132 MB |
| `msvc-6.00-8447/` | Visual C++ 6.0 SP3 compiler (`BIN/cl.exe`, back end `c2.dll` 12.00.8447) with its own `INCLUDE/`, `LIB/`, `MFC/` | `server.dll`, `lithtech.exe`, the lithshared libraries (`CL_REV=8447`); the C runtime (`libcmt.lib`) the engine images link | 131 MB |
| `msvc-6.00-8168/` | Visual C++ 6.0 RTM compiler (`BIN/cl.exe`, back end 12.00.8168) with its own `INCLUDE/`, `LIB/`, `MFC/` | headers and libraries for the Intel compiler (`d3d.ren`); all of `ltmsg.dll` (compiler, `libcmt.lib`, `link.exe` with its `cvtres.exe` 5.00.1720); the old iostream library (`libcimt.lib`) the game DLLs and `NolfServ.exe` link | 131 MB |
| `msvc-6.00-9044/` | Visual C++ 6.0 SP5 with the Processor Pack: the `msvc-6.00-8966` tree with the pack's back end (`BIN/c2.dll` 13.00.9044, which emits build 9044), MASM 6.15 (`BIN/ml.exe`, `h2inc.exe`) and the SSE/SSE2/3DNow! intrinsic headers (`xmmintrin.h`, `emmintrin.h`, `mm3dnow.h`, ...) | candidates for testing, not used by the build | 133 MB |
| `msvc-6.00-8168-c1xx7307/` | Visual C++ 6.0 RTM's driver and back end with Visual C++ 5.0 SP3's C++ front end: the `msvc-6.00-8168` tree with `BIN/c1xx.dll` (11.00.7307) and `BIN/mspdb50.dll` from `msvc-5.00-7303`. A C++ object gets `@comp.id` 0x0a1fe8 ("C", build 8168). Build with `/D_MSC_VER=1100` (the driver defines 1200) and, as Shogo, VC5's headers | Shogo 2.2's game DLLs (shogosrc: `Object.lto` 2,495 of 2,526 functions identical, against 2,117 with `msvc-6.00-8168` and 1,821 with `msvc-5.00-7303`) | 131 MB |
| `dxsdk-6.0/` | Microsoft DirectX 6.0 SDK (July 1998): `include/`, `lib/` (with `lib/borland/`) and `dxreadme.txt`, lower-cased | Shogo and Blood II: `dplobby.h`, `ddraw.h`, `d3d.h`, `dinput.h`, and the import libraries whose descriptors are their images' "linker 5.12 build 8034" rows (`ddraw`, `dsound`, `dplayx`, `d3dim`.lib) | 1.2 MB |
| `dxsdk-8.0/` | Microsoft DirectX 8.0 SDK (November 2000): `include/`, `lib/` and `dxreadme.txt` | Die Hard: Nakatomi Plaza's and KISS Psycho Circus 1.13's engines, AvP2's `d3d.ren`: the static `d3dx8.lib` (cl 13.00.8830 objects) and the import libraries (tool 0x25, build 8755) their Rich headers name | 12 MB |
| `dxsdk-8.1/` | Microsoft DirectX 8.1 SDK (October 2001): `include/`, `lib/` and `DXReadme.txt` | NOLF2's launcher (`d3d8.h`, `d3d8.lib`) and the DirectInput 8 headers of the game DLLs | 17 MB |
| `dxsdk-9.0/` | Microsoft DirectX 9.0 SDK (December 2002): `Include/`, `Lib/` and `dxreadme.htm` | Tron 2.0's engine: `d3d9.h`, and the static `d3dx9.lib` its `Lithtech.exe` links (D3D_SDK_VERSION 31; its objects' compilers, cl 13.00.9178, 13.10.2067 and masm 6.14.8444, are the engine's Rich header's) | 30 MB |
| `dxsdk-2010-06/` | Microsoft DirectX SDK, June 2010 (the last one): `Include/`, `Lib/x86/` | BloodRayne 2 (its `dinput8.lib` and `dxguid.lib`) | 13 MB |
| `winsdk-7.1/` | Microsoft Windows SDK 7.1 (May 2010): `Include/`, `Lib/` (x86), `Bin/RC.Exe` | with `msvc-10.00-40219`: BloodRayne and BloodRayne 2 | 120 MB |
| `winsdk-10.0.19041/` | Microsoft Windows SDK 10.0.19041: `Include/` (`shared/`, `um/`, `ucrt/`), `Lib/` (`um/`, `ucrt/`, x64), `bin/rc.exe`; no WinRT | with `msvc-14.16-27054`: BloodRayne Betrayal (its PDB names this SDK) | 312 MB |
| `maxsdk-3.0/` | 3ds Max 3 SDK: `include/`, `lib/` (`MAX_RELEASE` 3000, API 7) | talon: the LithTech 3ds Max plug-ins' `*30` builds (AvP2 Tools Update 2) | 6.7 MB |
| `maxsdk-4.0/` | 3ds Max 4 SDK, from the 4.2 SDK: `include/`, `lib/` (`MAX_RELEASE` 4000, API 8) | talon: the 3ds Max plug-ins' `*40` builds | 8.0 MB |
| `maxsdk-5.1/` | 3ds Max 5.1 SDK, from the 5.0 SDK: `include/`, `lib/` (`MAX_RELEASE` 5100, API 8) | dfsrc: Delta Force: Black Hawk Down's 3ds Max 5.1 ASCII exporter, `nlascexp.dle` | 8.8 MB |
| `maya-1.0-devkit/` | Maya 1.0 for Windows NT developer kit: `include/`, `lib/` (`MAYA_API_VERSION` 101) | talon: AvP2 v1.0's Maya model exporter, `LithMayaExport.mll` (1999; its exported `MApiVersion` is "101") | 9.4 MB |
| `maya-3.0-devkit/` | Maya 3.0 developer kit: `include/`, `lib/` (`MAYA_API_VERSION` 300) | talon: the LithTech Maya plug-ins' `*30` builds | 7.3 MB |
| `maya-4.0-devkit/` | Maya 4.0 developer kit: `include/`, `lib/` (`MAYA_API_VERSION` 400) | talon: the Maya plug-ins' `*40` builds | 7.5 MB |
| `icl-2.4/` | Intel C/C++ Compiler 2.4 for Win32 (build P98012, January 1998), the plug-in for Visual C++ 4.x/5.0: `BIN/icl.exe`, `mcpcom.exe`, `xilink.exe`, `INCLUDE/`, `LIB/` (with Intel's `libm.lib`/`libmmt.lib`) | talon: the own code of `TProcessor.exe` (1998), and its math library | 4.9 MB |
| `icl-3.0/` | Intel C/C++ Compiler 3.0 for Win32 (build 98309, November 1998), the plug-in for Visual C++ 5.0/6.0: `BIN/icl.exe`, `mcpcom.exe`, `xilink.exe`, `LIB/` (with Intel's `libm.lib`/`libmmt.lib`); no `INCLUDE/` | Shogo's and Blood II's `soft.ren` (shogosrc: the floor, ceil and modf of its `libm.lib` are at one address in `soft.ren`; `/O2` gives 4 of 6 test functions byte-identical, 5 of 6 with an `int` loop counter in `CountBits`) | 5.0 MB |
| `icl-4.0/` | Intel C/C++ Compiler 4.0 for Windows (build 99100): `BIN/icl.exe` and its companions, `INCLUDE/`, `LIB/` | `d3d.ren` | 5.4 MB |
| `icl-4.5/` | Intel C/C++ Compiler 4.5 (build 00015), same layout | candidates for testing, not used by the build | 6.4 MB |
| `icl-5.0.1/` | Intel C++ Compiler 5.0.1 for 32-bit applications (build 010525Z), same layout | candidates for testing, not used by the build | 14 MB |
| `icl-6.0.078/` | Intel C++ Compiler 6.0 for 32-bit applications (build 020321Z), same layout | candidates for testing, not used by the build | 26 MB |
| `icl-8.0.046/` | Intel C++ Compiler 8.0 (build 20040211Z), same layout | candidates for testing, not used by the build | 29 MB |
| `icl-9.0.022/` | Intel C++ Compiler 9.0 (build 20050809Z), same layout | candidates for testing, not used by the build | 37 MB |
| `directmusic-5.3.1.904/` | Microsoft DirectMusic from DirectX 9.0c: `dmband`, `dmcompos`, `dmime`, `dmloader`, `dmscript`, `dmstyle`, `dmsynth`, `dmusic`, `dswave`.dll, with `SHA256SUMS`. File versions 5.3.1.904 (`dmime`, `dmusic`) and 5.3.0.900 (the rest); the directory is named after the newest | not a compiler: the modern build installs them in the game directory, renamed `ms_<name>.dll`, so the music plays under Wine and Proton without winetricks (nolfsrc `src/modern/directmusic/README.md`) | 0.7 MB |

About 2,620 MB in all.

Which revision built which retail binary, and the evidence for each, is in
each game's own `progress/COMPILERS.md` (nolfsrc's for NOLF, nolf2src's,
cjacksrc's, avp2src's, tron20src's and dfsrc's). lithtools keeps the same
for each tool in its notes (for example `legacy/talon/progress/TProcessor_map.md`).

`build/env.sh` is the one place these paths are spelled; it fails with a
clear message if `msvc-6.00-9782` is missing, and `run_icl` does the same for
`icl-4.0`. The revisions are not interchangeable: each binary is compiled
with the revision its original was built with, and a different one produces
different (though working) code.

## Driver banners and back ends

| Directory | Driver banner | c2.dll (back end) | Era |
|---|---|---|---|
| `msvc-4.00-5270/` | 10.00.5270 | c2.exe 10.00 (no build number in its version resource), link 3.00.5270 | VC 4.0 (1995) |
| `msvc-4.10-6038/` | 10.10.6038 | c2.exe 10.10, link 3.10.6038 | VC 4.1 (1996) |
| `msvc-4.20-6166/` | 10.20.6166 | c2.exe 10.20, link 4.20.6164 | VC 4.2 (1996) |
| `msvc-5.00-7022/` | 11.00.7022 | c2.exe 11.00 (no build number in its version resource; RTM, build 7022), link 5.00.7022 | VC5 RTM |
| `msvc-5.00-7153/` | 11.00.7022 (SP2 has no new `cl.exe`; c1xx 11.00.7149) | c2.exe **11.00.7153**, link 5.02.7132 | VC5 + VS97 SP2 |
| `msvc-5.00-7303/` | 11.00.7022 (SP3 has no new `cl.exe`; c1xx 11.00.7307) | c2.exe **11.00.7303**, link 5.10.7303 | VC5 + VS97 SP3 (lithrez.exe, TProcessor.exe: no Rich header, linker 5.10) |
| `msvc-7.00-9466/` | 13.00.9466 | **13.00.9466** | VS.NET 2002 RTM |
| `msvc-7.10-3077/` | 13.10.3077 | **13.10.3077** | VS.NET 2003 RTM |
| `msvc-10.00-40219/` | 16.00.40219.01 | **16.00.40219** | VS 2010 SP1 |
| `msvc-14.16-27054/` | 19.16.27054 | **19.16.27054** | VS 2017 15.9.87 |
| `msvc-6.00-8168/` | 12.00.8168 | **12.00.8168** | VC6 RTM |
| `msvc-6.00-8447/` | 12.00.8168 | **12.00.8447** | VC6 SP3 |
| `msvc-6.00-8799/` | 12.00.8804 | **12.00.8799** | VC6 SP4 |
| `msvc-6.00-8966/` | 12.00.8804 | **12.00.8966** | VC6 SP5 |
| `msvc-6.00-9044/` | 12.00.8804 | **13.00.9044** (Rich: build 9044) | VC6 SP5 + Processor Pack |
| `msvc-6.00-8168-c1xx7307/` | 12.00.8168 (c1xx 11.00.7307) | **12.00.8168** (Rich: "C" build 8168 for C++) | VC6 RTM + VC5 SP3 front end |
| `msvc-6.00-9782/` | 12.00.8804 | **12.00.9782** | VC6 SP6 (the default) |
| `icl-2.4/` | Intel C/C++ 2.4 build P98012 | -- | 1998 |
| `icl-3.0/` | Intel C/C++ 3.0 build 98309 | -- | 1998 |
| `icl-4.0/` | Intel C/C++ 4.0 build 99100 | -- | 1999 |
| `icl-4.5/` | Intel C/C++ 4.5 build 00015 | -- | 2000 |
| `icl-5.0.1/` | Intel C++ 5.0.1 build 010525Z | -- | 2001 |
| `icl-6.0.078/` | Intel C++ 6.0 build 020321Z | -- | 2002 |
| `icl-8.0.046/` | Intel C++ 8.0 build 20040211Z | -- | 2004 |
| `icl-9.0.022/` | Intel C++ 9.0 build 20050809Z | -- | 2005 |

The driver banner lies: `cl.exe` is often an older stub in front of newer
compiler DLLs. The **c2.dll version is the one the Rich header records** and
the one that decides codegen -- check it, not the banner. Each game's
`build/env.sh` selects the tree.

## Where each tree comes from

| Tree | Source |
|---|---|
| `msvc-7.00-9466` | Visual Studio .NET 2002 Professional, February 2002 (RTM): Disc 1 ([archive.org](https://archive.org/details/X08-65717)), Disc 2 ([archive.org](https://archive.org/details/X08-65718)) and Disc 3 ([archive.org](https://archive.org/details/X08-65719)), each a 7z of a raw MDF image; `fetch.sh` reads the 2,448-byte sectors as a plain ISO. `Vc7/` lies uncompressed but is divided between the discs: Disc 1 has `bin/`, `atlmfc/` and most of `include/` and `lib/`; Disc 2 has 42 C headers; Disc 3 has `undname.exe` and `kernel32.lib`. `fetch.sh` merges the three and compares the result with the `Vc7` file list of `vs_setup.msi`. `mspdb70.dll` and `msobj10.dll` are `Common7/IDE`'s, `msvcr70.dll` and `msvcp70.dll` `Win/System`'s. The Platform SDK comes from the merge-module cabinets stored in `vs_setup.msi`, placed by `msi.py`; its `Include`/`include` and `Lib`/`lib` directories are lower-cased. Only the tools the build needs are kept from `bin/`. |
| `msvc-7.10-3077` | Visual Studio .NET 2003 Professional, May 2003: Disc 1 ([archive.org](https://archive.org/details/X09-46364), a 7z of a raw MDF image; `fetch.sh` reads its 2,448-byte sectors as a plain ISO) and Disc 2 ([archive.org](https://archive.org/details/microsoft-visual-studio-.-net-2003-professional-disc-2), an ISO). `Vc7/{bin,include,lib,atlmfc}` lie uncompressed on the discs (Disc 2 adds `mfc71.lib` and the other MFC DLL import libraries, and `msobj71.dll`); `mspdb71.dll` is `Common7/IDE`'s, `msvcr71.dll` and `msvcp71.dll` `Win/System`'s. The Platform SDK setup installs under `Vc7/PlatformSDK` comes from the merge-module cabinets stored in `vs_setup.msi`, placed by `msi.py`; its `Include`/`include` and `Lib`/`lib` directories are lower-cased. Only the tools the build needs are kept from `bin/`. Under Wine, the C++ front end needs the native runtime DLLs beside it: with Wine's builtin `msvcp71` it never finishes. |
| `msvc-10.00-40219` | Microsoft's "Visual C++ 2010 SP1 Compiler Update for the Windows SDK 7.1", KB2519277 ([download.microsoft.com](https://download.microsoft.com/download/7/5/0/75040801-126C-4591-BCE4-4CD1FD1499AA/VC-Compiler-KB2519277.exe)). It holds the whole compiler package (`vc_stdx86.msi`), not a patch; `msi.py` places the files. `VC/{bin,include,lib}`, the PDB writer of `Common7/IDE` and the runtime DLLs of `Win/System`. Without the x64 and Itanium parts, the managed-code headers and libraries, the libraries' `.pdb` files and the CRT source. **`include/ammintrin.h` is not Microsoft's**: the package's own `intrin.h` includes it, but the package does not have it. `fetch.sh` writes one that declares nothing (it is for AMD's XOP and FMA4 instructions). `libscan.py` finds 1,134 functions of this `libcmt.lib` at exactly one address in BloodRayne's `rayne1.exe`, and 1,117 in BloodRayne 2's `rayne2.exe`. |
| `msvc-14.16-27054` | The x64 packages (`.vsix`) of Visual Studio 2017 15.9.87, from Microsoft, with the SHA-256 that the release's manifest gives: `Tools.HostX64.TargetX64` (27054) and its English resources, `Premium.Tools.HostX64.TargetX64` (27023), `CRT.Headers` (27033), `CRT.x64.Desktop` and `CRT.x64.Store` (27032; the second has `msvcrt.lib` and `oldnames.lib`). Without the managed-code headers and libraries, the `.pdb` files, and `vctip.exe` with its DLLs, which `cl.exe` starts to send telemetry. |
| `winsdk-7.1` | The x86 disc of the Windows SDK 7.1 ([download.microsoft.com](https://download.microsoft.com/download/F/1/0/F10113F5-B750-4969-A255-274341AC6BCE/GRMSDK_EN_DVD.iso)): `Include`, `Lib` (x86) and the resource compiler, out of the packages `WinSDKBuild` and `WinSDKWin32Tools`. |
| `winsdk-10.0.19041` | Microsoft's NuGet packages `Microsoft.Windows.SDK.CPP` and `Microsoft.Windows.SDK.CPP.x64` 10.0.19041.5 ([nuget.org](https://www.nuget.org/packages/Microsoft.Windows.SDK.CPP/10.0.19041.5)): `Include/{shared,um,ucrt}`, `Lib/{um,ucrt}` for x64, and the x64 `rc.exe`. |
| `dxsdk-2010-06` | `DXSDK/Include` and `DXSDK/Lib/x86` of `DXSDK_Jun10.exe` ([download.microsoft.com](https://download.microsoft.com/download/A/E/7/AE743F1F-632B-4809-87A9-AA1BB3458E31/DXSDK_Jun10.exe)). `compid.py` gives build 30319 (C++, 0xab766f) for `dxguid.lib` and build 30729 (0x837809, 0x937809) for `dinput8.lib`: rows of `rayne2.exe`. |
| `msvc-4.00-5270` | `MSVC40.iso` (the Visual C++ 4.0 Subscription CD, 1995) of archive.org's [msvc4x](https://archive.org/details/msvc4x): `MSDEV/{BIN,INCLUDE,LIB,MFC/INCLUDE,MFC/LIB}`, without `MSDEV/BIN/IDE` (the IDE's packages), and `MSDEV/REDIST/MSVCRT40.DLL` in `BIN/` (see "Native msvcrt.dll under Wine"). The files lie uncompressed on the disc. Names lower-cased. VC 4.x objects have no `@comp.id`, and `c1xx.exe` and `c2.exe` give only "10.00" as their version: the banner of `cl.exe` gives the build. |
| `msvc-4.10-6038` | MSDN July 1996, Disc 2, Visual C++ 4.1 ([archive.org](https://archive.org/details/MSDN_July_1996_Disc_2_Visual_C_4.1)), as for `msvc-4.00-5270`. The 4.1a and 4.1b patches (`VC41A.EXE`, `VC41B.EXE` in `Softlib/MSLFILES` of archive.org's [Softlib_2011](https://archive.org/details/Softlib_2011)) have no `cl.exe`, `c1xx.exe`, `c2.exe` or `link.exe`: they change MFC, headers, libraries and IDE files only. |
| `msvc-4.20-6166` | `MSVC42EE1.iso` (Visual C++ 4.2 Enterprise Edition, disc 1) of [msvc4x](https://archive.org/details/msvc4x), as for `msvc-4.00-5270`, with `MSDEV/REDIST/MSVCRT.DLL` in `BIN/` too: the 4.2 `msvcrt40.dll` forwards to it. The 4.2b patch (`VC42B.EXE`, September 1996, in the same `Softlib/MSLFILES`) changes MFC, the SDK headers and libraries and some IDE files, not `cl.exe`, `c1xx.exe`, `c2.exe` or `link.exe`; its files are binary patches (`.RTP`) that only its own Windows patch program applies, so no tree has them. Microsoft's article Q156934 names only the 4.2a and 4.2b patches: no 4.2c was found. |
| `msvc-5.00-7022` | Visual C++ 5.0 Enterprise Edition CD 1 ([archive.org](https://archive.org/details/microsoft-visual-cpp-5.0-enterprise)): `DEVSTUDIO/VC/{BIN,INCLUDE,LIB,MFC/INCLUDE,MFC/LIB}`, `SHAREDIDE/BIN/MSPDB50.DLL` and `MSDIS100.DLL` (which `link.exe` loads), and `VC/REDIST/MSVCP50.DLL` (which `MSDIS100.DLL` loads). Names lower-cased. `BIN/msvcrt.dll` is `VC/REDIST/MSVCRT.DLL`, 5.00.7022 (the same file as `icl-4.5/BIN/Msvcrt.dll`), for the linker (see "Native msvcrt.dll under Wine"). The `msvc-5.00-7303` tree starts as this tree. `c1.dll`, `c1xx.dll` and `c2.exe` give only "11.00" as their version, and VC5 objects have no `@comp.id`: only the banners of `cl.exe` (11.00.7022) and `link.exe` (5.00.7022) give the build. |
| `msvc-5.00-7303` | The `msvc-5.00-7022` tree (`fetch.sh` builds it again from the CD). Over it, from the Visual Studio 97 Service Pack 3 zip ([archive.org](https://archive.org/details/vs97sp3); its cabinets begin inside `vssp3_1.exe`): the English compiler and linker (`enu/vc/bin`), `msdis100.dll` and `mspdb50.dll` (`all/shared/bin`), the C runtime, its headers and `cvtres.exe` (`all/vc`), and the MFC libraries (`all/vc/mfc/lib`; SP3 has no new MFC headers). `BIN/msvcrt.dll` is SP3's `all/vc/redist/msvcrt.dll`, 5.00.7303, for the linker (see "Native msvcrt.dll under Wine"). Names lower-cased. SP3's `nafxcw.lib` is the MFC of the Shogo and Blood II images: `libscan.py` finds 506 of its functions at one address in `Shogo.exe` (Visual C++ 5.0 CD: 471, SP2: 499, the October 1997 Technology Preview: 327, VC6: 243), 782 in `ShogoSrv.exe`, 347 in `cdaudio.dll` and 481 in `BLOOD2.EXE`, more than any other. |
| `msvc-5.00-7153` | The `msvc-5.00-7022` tree (`fetch.sh` builds it again from the CD). Over it, from the `VSSP2/` folder of the disc that archive.org holds as [ms-vc50tp-ie40](https://archive.org/details/ms-vc50tp-ie40) (`VC_TECH_PRE.ISO`, which also has the Visual C++ 5.0 Technology Preview and Internet Explorer 4.0), where Visual Studio 97 Service Pack 2 lies uncompressed: the English compiler and linker (`ENU/VC/BIN`: `c1.dll` 11.00.7113, `c1xx.dll` 11.00.7149, `c2.exe` 11.00.7153, `cvpack.exe`, `link.exe` 5.02.7132), `MSDIS100.DLL` and `MSPDB50.DLL` (`ALL/SHARED/BIN`), the C runtime and its headers (`ALL/VC/LIB`, `ALL/VC/INCLUDE`) and the MFC libraries (`ALL/VC/MFC/LIB`; SP2 has no new MFC headers). `BIN/msvcrt.dll` is SP2's `ALL/VC/REDIST/MSVCRT.DLL`, 5.00.7128, for the linker (see "Native msvcrt.dll under Wine"). Names lower-cased. SP2 has no `cl.exe`. |
| `msvc-6.00-8168` | `VC98/{BIN,INCLUDE,LIB,MFC/INCLUDE,MFC/LIB}` and `COMMON/MSDEV98/BIN/MSPDB60.DLL` from Visual Studio 6.0 Enterprise, Disc 1 ([archive.org](https://archive.org/details/visualstudiov60enterpriseedition_199807)); names lower-cased, and the 17 `INCLUDE/` files the disc keeps under 8.3 names (`xception`, `algrithm`, `evntcpts.h`, ...) given the long names VC6 setup installs them as (`exception`, `algorithm`, `eventcpts.h`, ...). |
| `msvc-6.00-8168-c1xx7307` | Not a release: the `msvc-6.00-8168` and `msvc-5.00-7303` trees (copied when they are already here and verified, built otherwise), with `c1xx.dll` and `mspdb50.dll` of the second put in the first's `BIN/`. In a merged directory, VC6's `cl.exe` loads VC5's front end without error D2027. shogosrc found it: it is the only compiler held that writes the "C" 8168 rows of the Shogo 2.2 images' Rich headers for C++ objects. Monolith probably had Visual C++ 6.0 installed over 5.0, with 5.0's `c1xx.dll` found first. |
| `msvc-6.00-8447` | The 8168 tree with Service Pack 3's English `vc98/` files laid over it ([archive.org](https://archive.org/details/msvs6sp3)). The pressed SP3 disc lacks the new back end: it comes from the Internet/Core edition of SP3 on the August 1999 TechNet disc ([archive.org](https://archive.org/details/ms-technet-tnsb9908)), whose `msvcep.dll` is what SP3 setup installs as `c2.dll`. |
| `msvc-6.00-8799` | The 8447 tree (copied when it is already here and verified, built otherwise) with Visual Studio 6.0 Service Pack 4's English `vc98/` files laid over it, from the pressed SP4 disc of August 2000 (X05-86594; [archive.org](https://archive.org/details/X05-86594), a 7z of a raw MDF image of 2,448-byte sectors, which `fetch.sh` reads as a plain ISO). The disc keeps the files uncompressed under `enu/vc98/`, and the new back end as `enu/os/system/msvcep.dll`, which setup installs as `c2.dll`. A test object's `@comp.id` is 0x0a225f: product 10 (C), build 8799. |
| `msvc-6.00-8966` | The 8447 tree (copied when it is already here and verified, built otherwise) with Visual Studio 6.0 Service Pack 5's `vc98/` files laid over it, from the cumulative SP5 package ([archive.org](https://archive.org/details/vs6sp5)): `VS6sp51.cab` and the cabinets it continues into. Like the TechNet SP3, the package carries its new back end beside the cabinets as `msvcep.dll`, installed as `c2.dll`. Its compiler, linker, CRT and MFC files match the hashes [second-impressions/msvc-compilers](https://github.com/second-impressions/msvc-compilers) checks its 8966 image against. |
| `dxsdk-6.0` | `INCLUDE/`, `LIB/` and `DXREADME.TXT` from the DirectX 6.0 SDK CD of July 1998 (archive.org [dx-6-sdk](https://archive.org/details/dx-6-sdk), `Dx6SDK.iso`), where they lie uncompressed; names lower-cased. `compid.py` gives lib 5.12 build 8034 (`@comp.id` 0x131f62) for `ddraw.lib`, `dsound.lib`, `dplayx.lib` and `d3dim.lib`; `dinput.lib` and `dxguid.lib` have no `@comp.id`. The 6.1 SDK's libraries ([ms-dx61-sdk](https://archive.org/details/ms-dx61-sdk)) are of the same build. 6.0 is the SDK of the time of Shogo 1.0 and Blood II (October 1998); 6.1 was released in February 1999. |
| `dxsdk-8.0` | `include/`, `lib/` and `dxreadme.txt` from the DirectX 8.0 SDK, `dx8sdk.exe` ([archive.org](https://archive.org/details/dx8sdk)), a self-extracting zip; names as shipped. Its `d3dx8.lib` has objects of cl 13.00.8830 (C 0x1c227e, C++ 0x1d227e); its import libraries (`d3d8`, `dinput`, `dsound`, `dplayx`) are tool 0x25 build 8755 (0x252233). `libscan.py` finds 153 functions of this `d3dx8.lib` at exactly one address in Die Hard's `Lithtech.exe` (a run of 111 in the texture code); the 8.1 SDK's finds 51, all small math and inline functions. KISS 1.13's `client.exe` links no D3DX: its one C and one C++ object of 8830 agree with `dinput.lib` (which has C objects of 8830) and `dxguid.lib` (C++ objects of 8830). The 8.0a SDK has the same `d3dx8.lib` (the same size and time stamp on the MSDN disc X08-21083). |
| `dxsdk-8.1` | `DXSDK/include`, `DXSDK/lib` and `DXSDK/DXReadme.txt` from the DirectX 8.1 SDK's full download, `dx81sdk_full.exe` ([archive.org](https://archive.org/details/dx81sdk_full)), a self-extracting zip; names as shipped. |
| `dxsdk-9.0` | `Include/`, `Lib/` and `dxreadme.htm` from the DirectX 9.0 SDK, `dx9sdk.exe` ([archive.org](https://archive.org/details/dx9sdk)), a self-extracting zip; names as shipped. The 9.0a and 9.0b SDKs ([dx90asdk](https://archive.org/details/dx90asdk), [dx90bsdk](https://archive.org/details/dx90bsdk); IExpress packages around the same kind of zip) ship the same 209 `Include/` and `Lib/` files, byte for byte, so the tree is any of the three. |
| `maxsdk-3.0` | `Max3sdk/Include` and `Max3sdk/lib` from `Max3sdk.zip` in archive.org's [3D Studio Max SDKs](https://archive.org/details/3d-studio-max-sdks); folder names lower-cased, files as shipped. Its Character Studio headers (`phyexp.h`, `bipexp.h`) are not in it. |
| `maxsdk-4.0` | No copy of the 4.0 SDK has turned up: `maxsdk/Include` and `maxsdk/Lib` of the 4.2 SDK ([archive.org](https://archive.org/details/maxsdk-4.2.0.85), `maxsdk.zip`), which keeps 4.0's plug-in API (`MAX_API_NUM` 8; 4.x plug-ins are binary compatible), with `plugapi.h`'s `MAX_RELEASE` put back from 4200 to 4.0's 4000, the value a plug-in's `LibVersion()` reports, and the headers' `INT_PTR`/`UINT_PTR` spelled `int`/`unsigned int`, as the Platform SDK the 4.2 libraries were built with defines them (VC6's `basetsd.h` has `long`, which mangles differently from `core.lib`'s exports; the SDK's own `udmia64.h` does the same with `INT_PTR_MSVC70`). No Character Studio headers either. |
| `maxsdk-5.1` | No copy of the 5.1 SDK has turned up: `max5sdk/include` and `max5sdk/lib` of the 5.0 SDK (`max5sdk.zip` in archive.org's [3D Studio Max SDKs](https://archive.org/details/3d-studio-max-sdks); SHA-256 `a91f5fbd3feab01f9693c662c242aa0cdc66d0486175cd59d0c730577a13dd03`), which keeps the plug-in API (`MAX_API_NUM` 8; 5.x plug-ins are binary compatible), with `plugapi.h`'s `MAX_RELEASE` put forward from 5000 to 5.1's 5100, the value `nlascexp.dle`'s `LibVersion()` reports (0x13EC0800), and `INT_PTR`/`UINT_PTR` spelled `int`/`unsigned int` as for `maxsdk-4.0` (the 5.0 `core.lib` exports `ClassDesc::GetRsrcString(int)`). All 93 imports of `nlascexp.dle` from `core`, `geom`, `mesh` and `maxutil` are exports of the 5.0 libraries. |
| `maya-1.0-devkit` | The "Developer Include Files" and "Developer Libraries" file groups of the InstallShield cabinet (`DATA1.CAB`, at the root) on the Maya 1.0 for Windows NT CD ([archive.org](https://archive.org/details/maya_1.0), `maya_1.0.iso`), as `include/maya/` and `lib/`, as for 3.0. Only `DATA1.CAB` is read from the ISO. The CD's `MAYA_API_VERSION` is 101 (`Mtypes.h`). |
| `maya-3.0-devkit` | The "Developer Include Files" and "Developer Libraries" file groups of the InstallShield cabinet (`MAYA/DATA1.CAB`) on the Maya 3.0 Unlimited Windows CD ([archive.org](https://archive.org/details/maya_30)), as `include/maya/` (as Maya installs them: they `#include <maya/...>`) and `lib/`. |
| `maya-4.0-devkit` | The same file groups of the Maya 4.0 Windows CD's `DATA1.CAB` ([archive.org](https://archive.org/details/maya40)). |
| `msvc-6.00-9782` | The portable VC6 SP6 tree at [github.com/itsmattkc/MSVC600](https://github.com/itsmattkc/MSVC600), pinned to commit `001c4baf`. |
| `icl-2.4` | The update installer `ICC98012.EXE` (SHA-256 `510e2f2584c78371dfc08b2669ca29318ae839f86b06073ac1498f649d75cbc2`) on Intel's Developer Insight CD of August 1998, disc 3 ([archive.org](https://archive.org/details/intel-developer-insight-august-1998-1), `DESIGN/PERFTOOL/ICL24/EXES/`), fetched alone from inside the ISO. It is an InstallShield Launcher SE self-extractor around two InstallShield 3 archives; `is3.py` unpacks them (PKWARE DCL "implode"), so no setup runs. `icl/bin`, `icl/include` and `icl/lib` become `BIN/INCLUDE/LIB`, and `shared/`'s math libraries go in `LIB/` too. Unmodified: it has no licence check. Setup would also write `-Qvc5` to an `icl.cfg` when Visual C++ 5.0 is installed; there is no `icl.cfg` here. |
| `icl-3.0` | The patch `P98309.EXE` (SHA-256 `dfb09cd09bad8820c6cf8ee7bb9f5415bc14bb703d5e76b9a17371ce1ac6456b`, 12/18/98) of the "Intel C/C++ Compiler Plug-in" support pages on Intel's Developers Insight CD of May 1999, Technologies disc ([archive.org](https://archive.org/details/Intel_Technologies_Developers_Insight_CD-ROM_May_1999), `support/perfor~1/c/`; the same disc is `technologies.iso` of [intel-developers-insight-05-99](https://archive.org/details/intel-developers-insight-05-99)), fetched alone from inside the ISO. It is a self-extracting cabinet around an InstallShield 5 setup; `unshield` unpacks its `data1.cab`, so no setup runs. The patch has the full compiler and its libraries, but no headers: `compiler_bin_files` becomes `BIN/`, the two lib file groups `LIB/`. Unmodified: it has no licence check. Its release notes (`Iccnotes.wri`) give the 3.0 builds B98121, B98152, B98171 and 98309; 98309 adds Visual C++ 6.0 support (`/Qvc6`). |
| `icl-4.0` | Intel's evaluation release ([archive.org](https://archive.org/details/intel-c-compilers)): the RAR holds an InstallShield setup whose `data1.cab` has the compiler's file groups (`Compiler_Bin_Files`, `Compiler_Include_files`, `Compiler_Lib_files_*`, and `Msvcrt.dll`). The evaluation's licence check is disabled by one byte, as the archive's own `$ICL.COM` describes: `icl.exe` offset `0xA8D0`, `0x55` -> `0xC3`. `icl.exe.orig` is the unmodified file. It runs against `msvc-6.00-8168`'s headers and libraries. |
| `icl-4.5` | The evaluation installer `c45eval.exe` from the "Программисту 2001" compilation CD, disc 2 ([archive.org](https://archive.org/details/programmer-2001-disc-2)), fetched alone from inside the ISO. It unpacks like 4.0's (`compiler/icc/data1.cab`). The 30-day trial is one call in `icl.exe`'s `main` (offset `0x205A`), which also builds the evaluation watermark that `mcpcom` would embed in every object (`-mP2OPT_embed_string=`); it becomes `mov al,1` (`e8 d1 78 00 00` -> `b0 01 90 90 90`), so neither happens. The patch on the CD (`crack.exe`) is not used: it jumps over the argument parser too, and its compiler sees no files. `icl.exe.orig` is the unmodified file. |
| `icl-5.0.1` | The IA-32 compiler cabinet (`compiler/icl/data1.cab`) of the 5.0.1 release from the "C++ Последние версии" compilation CD ([archive.org](https://archive.org/details/latest-versions-of-c)), fetched alone from inside the ISO and unpacked like 4.0's, with the release's licence file (`WINDOW~1.LIC`) in `BIN/` as `intel.lic`; `icl.exe` is unmodified. 5.0.1 is the free update that replaces 5.0 when installed; 5.0 itself is still wanted. |
| `icl-6.0.078` | The x86 package of the 6.0.078 release ([archive.org](https://archive.org/details/intel-c-compilers)): `msi.py` reads the package's tables to place each file from `Data.Cab` where setup would install it, and `Intel/Compiler60/IA32/{Bin,Include,Lib}` become `BIN/INCLUDE/LIB`. The FLEXlm licence check is one call in `icl.exe`, which the release's own patcher (`Crack/crk-ic60078.exe`) replaces: offset `0x4063`, `e8 88 9c 00 00` -> `90 90 90 33 c0`. `icl.exe.orig` is the unmodified file. |
| `icl-8.0.046` | The IA32 package inside `W_CC_PC_8.0.046.exe` of the 8.0.046 release ([archive.org](https://archive.org/details/intel-c-compilers)), unpacked the same way from `Intel/CPP/Compiler80/Ia32`. FLEXlm reads licence files from the compiler's own `BIN/`, so the release's `intel.lic` is there; `icl.exe` is unmodified. |
| `icl-9.0.022` | The IA32 compiler package of the 9.0.022 release ([archive.org](https://archive.org/details/intel-c-compilers)), unpacked the same way from `Intel/Compiler/C++/9.0/IA32`, with the release's `Crack/intel_TBE.lic` in `BIN/`; `icl.exe` is unmodified. |
| `directmusic-5.3.1.904` | `dxnt.cab` inside Microsoft's February 2010 DirectX End-User Runtime redistributable, `directx_feb2010_redist.exe` (SHA-256 `f6d191e89a963d7cca34f169d30f49eab99c1ed3bb92da73ec43617caaa1e93f`, the file winetricks' DirectMusic verbs use; [download.microsoft.com](https://download.microsoft.com/download/E/E/1/EE17FF74-6C45-4575-9CF4-7FC2597ACD18/directx_feb2010_redist.exe), [archive.org](https://web.archive.org/web/20100205000000id_/https://download.microsoft.com/download/E/E/1/EE17FF74-6C45-4575-9CF4-7FC2597ACD18/directx_feb2010_redist.exe)): `cabextract -F dxnt.cab` on the redistributable, then `cabextract -L -F <name>.dll dxnt.cab`. Unmodified. |

## Native msvcrt.dll under Wine

`link.exe` of Visual C++ 5.0 imports `qsort` from `MSVCRT.dll`. It sorts
the COMDATs that `/OPT:ICF` folds, and it keeps the first COMDAT of each
group of equal COMDATs. Wine's builtin `qsort` puts equal elements in a
different order from Microsoft's. Thus, with Wine's `msvcrt`, the linker
keeps a different copy, and all the functions after it move. shogosrc
found this: Shogo's `Object.lto` has 541,941 different bytes with Wine's
`msvcrt`, and 195 (only in the header) with a native `msvcrt.dll`
5.00.7022.

Each VC5 tree (`msvc-5.00-7022`, `msvc-5.00-7153`, `msvc-5.00-7303`) has
Microsoft's `msvcrt.dll` in `BIN/`, beside `link.exe`. Run `link.exe` and
`lib.exe` with `WINEDLLOVERRIDES='msvcrt=n'`. Windows loads a DLL from the
directory of the executable first, so the linker then uses the tree's
`BIN/msvcrt.dll`. To make sure, run with `WINEDEBUG=+loaddll`: the log
must show `BIN\MSVCRT.dll` as `native`.

The VC 4.x tools import `qsort` from `MSVCRT40.dll`. Each VC 4.x tree has
Microsoft's `msvcrt40.dll` in `BIN/`. Use `WINEDLLOVERRIDES='msvcrt40=n'`
with `msvc-4.00-5270` and `msvc-4.10-6038`. The 4.2 `msvcrt40.dll` sends
its functions to `msvcrt.dll`, so `msvc-4.20-6166` also has `msvcrt.dll`
4.20.6201 in `BIN/`: use `WINEDLLOVERRIDES='msvcrt40,msvcrt=n'`. The log
of `WINEDEBUG=+loaddll` must show the DLLs of `BIN\` as `native`.

## Wanted: Visual C++ 19.16.27045

The PDB of BloodRayne Betrayal: Fresh Bites (linked 2021-11-06) names the
compiler 19.16.27045.0 (toolset 14.16.27023) for the game's own code. It is a
servicing release of Visual Studio 2017 15.9 from before November 2021.
`msvc-14.16-27054` is a later one, with the same headers. Microsoft's
manifest gives only the packages of the newest release (15.9.87).

| Source | Toolset |
|---|---|
| Microsoft's 15.9 channel, 2026-12 | 27054 |
| archive.org `vs2017c_offline` | 27051 |
| The `vs_BuildTools.exe` of 15.9.40 (Chocolatey's package 15.9.40.0 links to it) | none: it names only the channel, which gives the newest release |

Not examined: the Wayback Machine's captures of
`https://aka.ms/vs/15/release/channel`, if it has any (it refused our
requests). One of 2021 would name the manifest that has the package.

If you have an offline layout of Visual Studio 2017 15.9 from 2020 or 2021,
please open an issue on this repository. The package is
`Microsoft.VisualCpp.Tools.HostX64.TargetX64`, version 14.16.27045.

## Wanted: Intel C++ 5.0

The original Intel C++ 5.0 release (before the 5.0.1 update held here) is
missing from this toolchain, as are any other 4.5 builds than 00015. NOLF
and NOLF2 may have been built with one of them, and that cannot be ruled out
until they have been tried: byte-matching needs the exact compiler.

If you have one -- original media, an evaluation release, or an installed
copy -- please open an issue on this repository. Matching the
binaries needs the compiler itself (`icl.exe` and its companions), its
headers and its libraries.

## Wanted: other Intel C/C++ 2.4 and 3.0 builds

`icl-3.0` is the last 3.0 build (98309). The earlier 3.0 builds
(B98121, B98152, B98171) and the 2.4 builds before `icl-2.4` (P97176,
the first release, and P97241, on the VTune 2.5.2 CD) are not held. The
Developers Insight CDs on archive.org of May 1998, August 1998 (three
discs), November 1998 and May 1999 do not have them. These discs have
only the 2.4 P98012 update (May and August 1998), the 3.0 98309 patch
(May 1999) and a 4.0 evaluation (`compeval.exe`, May 1999). The
November 1998 disc has no compiler files. The VTune 2.5.2 packages of
August 1998 (`TRYVTUNE.EXE`, `VTUNE252.EXE`) do not have the compiler.
No VTune 3.0 CD (which had the 3.0 plug-in) was found.
`docs/intel-compilers.md` lists all the searches, the leads and the
beta builds that were found.

## Wanted: link 5.10.7287

Most DLLs of Shogo and Blood II (1998-99) have a Rich header row "linker
5.10 build 7287" (id 0x02, `Linker510`), ×1. This row is not the linker
itself. It is the exports object (`.exp`) that the linker makes for a DLL
with exports: a test DLL with one export, linked with `msvc-5.00-7303`,
has the row "linker 5.10 build 7303" ×1, and `compid.py` gives 0x021c87
(build 7303) for its `.exp`. An image without exports (an EXE, a resource
DLL) gets no such row. Thus all the images of these games can be of the
one linker, build 7287, and the images without the row do not show that
the linker was 7303.

No tree here has build 7287. These linkers were examined (the
`FileVersion` or the banner of `link.exe`):

| Source (archive.org) | `link.exe` |
|---|---|
| Visual C++ 5.0 CD (`microsoft-visual-cpp-5.0-enterprise`, and the Professional, Select and Visual Studio 97 discs; `msvc-5.00-7022`) | 5.00.7022 |
| Visual Studio 97 SP1, July 1997 (`patchwork-397-software-up-to-date`, `PW397_2.mdf`: `SOFTWARE/MICROSFT/MSVB40/VSSP1/VSSP1.EXE`) | none: SP1 has no Visual C++ compiler or linker, only `mspdb50.dll` 5.00.7113, `msvcrt.dll` 5.00.7128 and the MFC DLLs |
| Visual Studio 97 SP2 (`ms-vc50tp-ie40`, `VSSP2/ENU/VC/BIN`; `msvc-5.00-7153`) | 5.02.7132 |
| Visual Studio 97 SP3 (`vs97sp3`, `Microsoft_Visual_Studio_97_Service_Pack_3_X03-50158_1997`, `MSDN_VisualStudio_97_SP3_December_1997`) | 5.10.7303 |
| Platform SDK, MSDN November 1997 (`msdn-disc5-november-1997-1197-partno-99609`, `mssdk/Bin/i386`) | 5.10.7168 |
| Windows CE 2.0 Toolkit for Visual C++ 5.0, Beta 1 (`ms-wince20-toolskit-beta1`) | 5.10.7255 |
| Windows CE Toolkit for Visual C++ 5.0 (`wincetoolkits`) | 5.11.7351 |
| Visual C++ for Windows CE 1.0 (`msvcceu.100`) | 5.02.7132 (the size of SP2's) |
| PDC 1997 (`msft-pdc-1997`, the COM+ samples' `BIN`) | 6.00.7247 |

The Visual C++ 5.0 Technology Preview of October 1997 (`vc-tech-pre`)
has new MFC libraries but no linker. The MSDN discs of July and October
1998 and January 1999 on archive.org have no Platform SDK with tools, and
no Platform SDK of January to October 1998 was found. Build 7287 falls
between the Platform SDK of November 1997 (7168) and SP3 (7303), so the
likely sources are a Platform SDK of early 1998, a later beta of the
Windows CE 2.0 toolkit, or a pre-release of SP3.

If you have a `link.exe` of version 5.10.7287, or the kit that installs it,
please open an issue on this repository.

## The C runtime of Visual C++ 6.0 SP4 (build 8797)

The game DLLs (`CShell.dll`, `Object.lto`), `NOLF.exe` and `NolfServ.exe`
link a static C runtime (`libcmt.lib`) whose C objects the retail images'
Rich headers count as cl **12.00.8797** (`CShell.dll`: ×152, `Object.lto`:
×124, `NOLF.exe`: ×138, `NolfServ.exe`: ×158). `msvc-6.00-8799` (Visual
C++ 6.0 Service Pack 4) has this runtime: the objects of its
`LIB/libcmt.lib` and `LIB/msvcrt.lib` are build 8797 (C 0x0a225d, C++
0x0b225d; `tools/compid.py` reads them). The other trees have other builds:
8168 in `msvc-6.00-8168` and `msvc-6.00-8447`, 8047 in `msvc-6.00-8966`,
9782 in `msvc-6.00-9782`.

## Thanks

The way the two versioned VC6 trees are rebuilt from the original
Microsoft media -- which discs, which files, and where the SP3 and SP5 back ends hide
-- comes from
[second-impressions/msvc-compilers](https://github.com/second-impressions/msvc-compilers).
