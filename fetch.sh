#!/usr/bin/env bash
# Assemble toolchain/ from public copies of the original compiler media.
#
#   bash toolchain/fetch.sh [--force] [msvc-4.00-5270] [msvc-4.10-6038] [msvc-4.20-6166] [msvc-5.00-7022] [msvc-5.00-7153] [msvc-5.00-7303] [msvc-7.00-9466] [msvc-7.10-3077] [msvc-6.00-9782] [msvc-6.00-8168] [msvc-6.00-8447]
#                           [msvc-6.00-8966] [msvc-6.00-9044] [msvc-6.00-8168-c1xx7307] [dxsdk-6.0] [dxsdk-8.0] [dxsdk-8.1] [dxsdk-9.0] [icl-2.4] [icl-3.0] [icl-4.0] [icl-4.5] [icl-5.0.1] [icl-6.0.078]
#                           [icl-8.0.046] [icl-9.0.022] [directmusic-5.3.1.904]
#                           [maxsdk-3.0] [maxsdk-4.0] [maxsdk-5.1] [maya-1.0-devkit] [maya-3.0-devkit] [maya-4.0-devkit]
#                           [msvc-10.00-40219] [msvc-14.16-27054] [winsdk-7.1] [winsdk-10.0.19041] [dxsdk-2010-06]
#
# `make toolchain` runs this in the build container, which has every tool it
# needs (curl, bsdtar, 7z, cabextract, unar, unshield, python3). With no names
# it builds every tree. A tree that is already present and matches its
# digest is left alone; one that does not match is an error unless --force.
#
# Downloads (about 7 GB) are verified by SHA-256 and kept in
# toolchain/downloads/ so a rerun fetches nothing; delete that directory once
# the trees are built if you want the space back. Every finished tree is
# checked against a digest of its full contents (every file's SHA-256), so
# what you get is byte-for-byte the toolchain this source was matched with.
set -euo pipefail

TC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DL="$TC/downloads"
WORK="$TC/.work"
FORCE=0

# --- the media -------------------------------------------------------------
VS6RTM_URL='https://archive.org/download/visualstudiov60enterpriseedition_199807/Visual%20Studio%20v6.0%20Enterprise%20Edition%20%28Disc%201%29%28X03-78941%29%28Microsoft%20Corporation%29%28August%201998%29.iso'
VS6RTM_SHA=fbcc23765fd3377b8e05f4c1f90151e2f7b3c928b1d4f2595242c92ebe99fab8
VS6SP3_URL='https://archive.org/download/msvs6sp3/Microsoft%20Visual%20Studio%206.0%20Service%20Pack%203.iso'
VS6SP3_SHA=92122f31beb62d99eb6a0545f5af0366caaa940b46515cd393ca15fe03741814
TECHNET_URL='https://archive.org/download/ms-technet-tnsb9908/TNSB9908.iso'
TECHNET_SHA=f3eefbd0b7d7958a44ef63c2bb28bcf75ef8d5adcd2e65082f54fb399004a928
VS6SP4_URL='https://archive.org/download/X05-86594/2000-08_X05-86594_X05-86829_vs6sp4.7z'
VS6SP4_SHA=d67c8795c59fcbf0d67c468cb747bc28a9f15cb88a532896c1449e1e6da7251a
VS6SP5_URL='https://archive.org/download/vs6sp5/vs6sp5.exe'
VS6SP5_SHA=10a834041223ad21181c0e87c0a90930d976498556af2e8f959a044101e6a604
# Visual C++ 4.0 (cl 10.00.5270, the Subscription CD of 1995), 4.1 (cl
# 10.10.6038, MSDN July 1996, Disc 2) and 4.2 (cl 10.20.6166, the Enterprise
# Edition, disc 1), whose MSDEV/ trees lie uncompressed on the discs.
VC40_URL='https://archive.org/download/msvc4x/MSVC40.iso'
VC40_SHA=961326efbfbd299794e2cbb102e9ff3bfe78ebf91a11b89978095f59e0aea93e
VC41_URL='https://archive.org/download/MSDN_July_1996_Disc_2_Visual_C_4.1/MSDN_July_1996_Disc_2_Visual_C%2B%2B_4.1.iso'
VC41_SHA=babbcd7dcefec092c6168330a9b7b7157b05baea20fe5c593992d0e50ddc1e72
VC42_URL='https://archive.org/download/msvc4x/MSVC42EE1.iso'
VC42_SHA=fdf6c4f696f80759a9a1d7d1aa0b6b6d455debd4fa12b6d1711799a2ca1320a3
# Visual C++ 5.0 Enterprise Edition CD 1 (1997; the RTM, msvc-5.00-7022) and
# Visual Studio 97 Service Pack 3 (December 1997), for LithRez 1.00 (1998,
# link 5.10.7303).
VC50D1_URL='https://archive.org/download/microsoft-visual-cpp-5.0-enterprise/microsoft-visual-c%2B%2B-5.0-enterprise-edition-cd1.iso'
VC50D1_SHA=b570a6733f4bd50af4b01594c063294d0808ac2708d66daa34ce176c673c981a
VS97SP3_URL='https://archive.org/download/vs97sp3/vs97sp3.zip'
VS97SP3_SHA=bd47cf619297b3d4b27b5a5fe60d9c0df09b1519e0e7e2c8ea8a09cf98cf882c
# Visual Studio 97 Service Pack 2 (October 1997), the VSSP2/ folder of the
# disc archive.org holds as ms-vc50tp-ie40 (it also has the Visual C++ 5.0
# Technology Preview and Internet Explorer 4.0), where its files lie
# uncompressed.
VS97SP2_URL='https://archive.org/download/ms-vc50tp-ie40/VC_TECH_PRE.ISO'
VS97SP2_SHA=b45a94cd0c143fd9c3efd0de83e00af4bf925d58b28405c5909f164753ebd3ba
VCPP5_URL='https://archive.org/download/vcpp5/vcpp5.exe'
VCPP5_SHA=96817df1bb0cb58e5b1d0fbcc5b993a63548182add1fbff66365401203ecfb6c
# Visual Studio .NET 2003 Professional (May 2003), the two discs as archive.org
# holds them: Disc 1 a 7z of a raw (2448-byte sector) MDF image, Disc 2 a plain
# ISO from another dump.
VS71D1_URL='https://archive.org/download/X09-46364/2003-05_X09-46364_X09-17449_VSPROD1.7z'
VS71D1_SHA=ef23e22c458e509e5427851f06adecdb7472ff4369de573388326083b87aa6e3
VS71D2_URL='https://archive.org/download/microsoft-visual-studio-.-net-2003-professional-disc-2/Microsoft%20Visual%20Studio%20.NET%202003%20Professional%20-%20Disc%202.iso'
VS71D2_SHA=75a818e81ea1609da61f2916a74548e0448fd85787245b67f3acc5805461ae17
# Visual Studio .NET 2002 Professional (February 2002, the release: cl
# 13.00.9466), Discs 1 to 3, each a 7z of a raw (2448-byte sector) MDF image
# as for VS.NET 2003's Disc 1. Setup spreads Vc7/ over the three discs.
VS70D1_URL='https://archive.org/download/X08-65717/2002-02_X08-65717_X08-65353_VSPROD1.7z'
VS70D1_SHA=29ee9517c033a99621f9753cf061658b25abae64328952674abe30a19088b9e4
VS70D2_URL='https://archive.org/download/X08-65718/2002-02_X08-65718_X08-49474_VSPROD2.7z'
VS70D2_SHA=7e6f479b2df7cafa0ade8b0d20c0dc5be9dbdc6c737e26347989390fd76c8f6a
VS70D3_URL='https://archive.org/download/X08-65719/2002-02_X08-65719_X08-49475_VSPROD3.7z'
VS70D3_SHA=a39a04c32d7228f64df0d38389e0107f2fb16f99cadd187622fc87023b46fcd7
# The DirectX 6.0 SDK CD (July 1998), for Shogo and Blood II: its INCLUDE/
# and LIB/ lie uncompressed on the disc. Its import libraries (ddraw,
# dsound, dplayx, d3dim) are lib 5.12.8034, the "linker 5.12 build 8034"
# rows of those games' images; 6.1's are the same build.
DXSDK60_URL='https://archive.org/download/dx-6-sdk/Dx6SDK.iso'
DXSDK60_SHA=f592938992031fd0e68ecd34211b0c14f902ac3b346a50720ba16b3e12245abe
# The DirectX 8.0 SDK (November 2000), a self-extracting zip. Its d3dx8.lib
# is cl 13.00.8830, and its import libraries are tool 0x25 build 8755: the
# rows of Die Hard's and KISS's engines and of AvP2's d3d.ren.
DXSDK80_URL='https://archive.org/download/dx8sdk/dx8sdk.exe'
DXSDK80_SHA=719f8fe4f02af5f435aac4a90bf9ef958210e6bd1d1e9715f26d13b10a73cb6c
DXSDK81_URL='https://archive.org/download/dx81sdk_full/dx81sdk_full.exe'
DXSDK81_SHA=73f6791e0ae7f8a1d74f71d8ebe517a79c0cbf03fd344424696fd7a3816d2d02
# The DirectX 9.0 SDK (December 2002), a self-extracting zip. 9.0a and 9.0b
# ship the same Include/ and Lib/, byte for byte (Tron 2.0's engine links its
# d3dx9.lib, D3D_SDK_VERSION 31).
DXSDK90_URL='https://archive.org/download/dx9sdk/dx9sdk.exe'
DXSDK90_SHA=3825dec89efddf2501a66d50ccddc92030b5f9c9b207f9ade4c15ae16292a20a
# The February 2010 DirectX End-User Runtime redistributable (the one
# winetricks' DirectMusic verbs use), from the Wayback Machine's copy of
# Microsoft's download.
DXFEB2010_URL='https://web.archive.org/web/20100205000000id_/https://download.microsoft.com/download/E/E/1/EE17FF74-6C45-4575-9CF4-7FC2597ACD18/directx_feb2010_redist.exe'
DXFEB2010_SHA=f6d191e89a963d7cca34f169d30f49eab99c1ed3bb92da73ec43617caaa1e93f
# Visual C++ 2010 SP1 (cl 16.00.40219): Microsoft's "Visual C++ 2010 SP1
# Compiler Update for the Windows SDK 7.1" (KB2519277, March 2011). It holds
# the whole compiler package, not a patch. For BloodRayne and BloodRayne 2.
VC10SP1_URL='https://download.microsoft.com/download/7/5/0/75040801-126C-4591-BCE4-4CD1FD1499AA/VC-Compiler-KB2519277.exe'
VC10SP1_SHA=46497a249dac03f8a6d6b4f4a737546246752ca751ae16c34127a1d784232645
# The Windows SDK 7.1 (May 2010), the x86 disc: its headers, libraries and rc.
WINSDK71_URL='https://download.microsoft.com/download/F/1/0/F10113F5-B750-4969-A255-274341AC6BCE/GRMSDK_EN_DVD.iso'
WINSDK71_SHA=27cb38f76095c0acb9b558109f8693b39cbceb796856c15bd575f9e9d0b316c3
# The DirectX SDK of June 2010, the last one: BloodRayne 2 links its
# dinput8.lib and dxguid.lib.
DXSDKJUN10_URL='https://download.microsoft.com/download/A/E/7/AE743F1F-632B-4809-87A9-AA1BB3458E31/DXSDK_Jun10.exe'
DXSDKJUN10_SHA=705271dc83bfee54d9b94e028426e288d5f070784b7446d164f48ecfbb2a02cb
# Visual C++ 2017 (cl 19.16.27054, x64): the packages of Visual Studio 2017
# 15.9.87, with the SHA-256 that its manifest (VisualStudio.vsman) gives. For
# BloodRayne Betrayal, whose compiler is 19.16.27045 (README.md, "Wanted").
VS2017_PR='https://download.visualstudio.microsoft.com/download/pr'
VS2017_PKGS="\
vs2017-15.9.87-headers.vsix 3711d8f0-a82d-4a7e-a28d-aacdd736535a/425eafe779e747c4dc78821729b8073a/microsoft.visualcpp.crt.headers.vsix 5aa335488aca59ed221acea56f47f1457711d44081fee3d7a97acfda9904a116
vs2017-15.9.87-crt-x64.vsix 540afcb9-22c7-4e2a-a139-405d1b7047fb/c71a55b328b47e044fc767dfbd4421aa/microsoft.visualcpp.crt.x64.desktop.vsix 13de82b70972a1b72e9d7137b830b175a7e0056cd710c02c372b06be5a3f8b31
vs2017-15.9.87-crt-x64-store.vsix 6c1bc354-dadb-4c15-8ac8-44beae63e096/f511b234f2023b58fb21d6df51c45969/microsoft.visualcpp.crt.x64.store.vsix 8e30f67f0118d3ed4c82b7a44657126574da3c7a53012b3a0ae400cc17cb69c1
vs2017-15.9.87-premium-x64.vsix 94d4a461-6613-44da-a5a8-a4bbffb73a2b/31341cd32c0e81945ad97e7b79a77424/microsoft.visualcpp.premium.tools.hostx64.targetx64.vsix 21b062410098d5f6bfcb1c6bcdf91acae3a5083e8c7f59f17e36471b2dd51d98
vs2017-15.9.87-tools-x64.vsix 4ec86bdf-e72c-4d25-97c1-ec39b9811b0d/0aa9bb0f5696e3376575d6fa68fdeabe18e57f86c6ab68b23ec1e8668d8d0fe1/Microsoft.VisualCpp.Tools.HostX64.TargetX64.vsix 0aa9bb0f5696e3376575d6fa68fdeabe18e57f86c6ab68b23ec1e8668d8d0fe1
vs2017-15.9.87-tools-x64-enu.vsix 4ec86bdf-e72c-4d25-97c1-ec39b9811b0d/819e75f154d5c2fb1e688425e39591340447c50eabfc56a49fdcfa401bb89b99/Microsoft.VisualCpp.Tools.HostX64.TargetX64.Resources.enu.vsix 819e75f154d5c2fb1e688425e39591340447c50eabfc56a49fdcfa401bb89b99
"
# The Windows SDK 10.0.19041, from Microsoft's NuGet packages.
WINSDK10_URL='https://api.nuget.org/v3-flatcontainer'
WINSDK10_SHA=35074cafacc99a47e87c25641f98e0952576487fe29607103f83d61540ad0523
WINSDK10X64_SHA=ee8b7bc43ed58d17be795c8062ad32e355847aadad7dc8096cc04ccd1f2fdc2e
# The Intel compilers, as collected at archive.org/details/intel-c-compilers.
ICL_ITEM='https://archive.org/download/intel-c-compilers'
ICL_URL="$ICL_ITEM/ICL.ver.4.0%20%28trial%20%26%20patch%29.English.rar"
ICL_SHA=2a62ca821286df3d62be22482cd5241bac846efb5ca98635101f416f09a0d85b
ICL6_URL="$ICL_ITEM/Intel%20C%2B%2B%20Compiler.ver.6.0.078.English.zip"
ICL6_SHA=a716606db12b219ba7710ccc4040e18f954a5e820c7ee05898e887afce510b08
ICL8_URL="$ICL_ITEM/Intel%20C%2B%2B%20Compiler.ver.8.0.046.English.zip"
ICL8_SHA=0f03ac30d5c09410e197583212178bb84ff958013a69f761e5be361784620437
ICL9_URL="$ICL_ITEM/Intel%20C%2B%2B%20Compiler.ver.9.0.022.English.zip"
ICL9_SHA=914b82108181c1cf56a76ddb64c178ded66045c4013cd577e86a662b7e143dfa
# Intel C/C++ 2.4 (build P98012, January 1998): the update installer
# ICC98012.EXE on Intel's Developer Insight CD of August 1998, disc 3,
# fetched alone from inside the ISO.
ICL24_URL='https://archive.org/download/intel-developer-insight-august-1998-1/Intel_Developer_Insight_August_1998_3.iso/DESIGN%2FPERFTOOL%2FICL24%2FEXES%2FICC98012.EXE'
ICL24_SHA=510e2f2584c78371dfc08b2669ca29318ae839f86b06073ac1498f649d75cbc2
# Intel C/C++ 3.0 (build 98309, November 1998): the patch P98309.EXE of the
# "Intel C/C++ Compiler Plug-in" support pages on Intel's Developers Insight
# CD of May 1999 (Technologies disc), fetched alone from inside the ISO.
ICL30_URL='https://archive.org/download/Intel_Technologies_Developers_Insight_CD-ROM_May_1999/Intel%20Technologies%20Developers%20Insight%20CD-ROM%20May%201999.ISO/support/perfor~1/c/p98309.exe'
ICL30_SHA=dfb09cd09bad8820c6cf8ee7bb9f5415bc14bb703d5e76b9a17371ce1ac6456b
# Intel C/C++ 4.5 and 5.0.1 come from two Russian compilation CDs; archive.org
# serves single files out of their ISOs, so only the compiler is downloaded.
ICL45_DIR='https://archive.org/download/programmer-2001-disc-2/%D0%9F%D1%80%D0%BE%D0%B3%D1%80%D0%B0%D0%BC%D0%BC%D0%B8%D1%81%D1%82%D1%83%202001%20%D0%B4%D0%B8%D1%81%D0%BA%202.iso/C/Intel%20C%20Plus%20Plus%20Compiler%20v4.5'
ICL45_URL="$ICL45_DIR/c45eval.exe"
ICL45_SHA=0dcfa923f636507043353f1c30df39050978f58b9be705857a3e263653e14a45
ICL5_DIR='https://archive.org/download/latest-versions-of-c/C%2B%2B%20%D0%9F%D0%BE%D1%81%D0%BB%D0%B5%D0%B4%D0%BD%D0%B8%D0%B5%20%D0%B2%D0%B5%D1%80%D1%81%D0%B8%D0%B8.iso/Cpp/INTEL%20C%2B%2B%20COMPILER%20v5.0115'
ICL5_CAB_URL="$ICL5_DIR/compiler/icl/data1.cab"
ICL5_CAB_SHA=7164806eb89e115e96872b6167ae62e43ee13b00b4aa37e55608ac5a21969d9c
ICL5_HDR_URL="$ICL5_DIR/compiler/icl/data1.hdr"
ICL5_HDR_SHA=1a8e0f5cce8694ef209296cb55fc5decd2a0bff07548513718fc06cc4d6d81bb
ICL5_LIC_URL="$ICL5_DIR/WINDOW~1.LIC"
ICL5_LIC_SHA=c7af001728c3e53c6e945120fb80ba347d9cd78a697a2a2776419f45bd7d09ad
# The 3ds Max 3 and 4 SDKs and the Maya 3.0 and 4.0 developer kits, for the
# LithTech plug-ins built against them (talon: AvP2 Tools Update 2's
# *30/*40 exporters), and the Maya 1.0 (for Windows NT, API 101) kit, for
# AvP2 v1.0's LithMayaExport.mll (1999). The Max SDKs are archive.org's copies of the SDK
# folders (3.0 as shipped; 4.0 from the 4.2 SDK, see build_maxsdk40); the
# Maya kits are the "Developer Include Files" and "Developer Libraries"
# file groups of the Windows install CDs.
MAXSDK30_URL='https://archive.org/download/3d-studio-max-sdks/Max3sdk.zip'
MAXSDK30_SHA=a2c3419fad899410cf35cff1291f4b3d693e83bede8f859b2f26982982a54c14
MAXSDK42_URL='https://archive.org/download/maxsdk-4.2.0.85/maxsdk.zip'
MAXSDK42_SHA=731b0a01d48f0a2053a0fd5c69fe5a9e5d8dcf00e72621f88436804f6e4cc14c
# The 3ds Max 5 SDK, for NovaLogic's 3ds Max 5.1 ASCII exporter (dfsrc:
# Delta Force: Black Hawk Down's nlascexp.dle); see build_maxsdk51.
MAXSDK50_URL='https://archive.org/download/3d-studio-max-sdks/max5sdk.zip'
MAXSDK50_SHA=a91f5fbd3feab01f9693c662c242aa0cdc66d0486175cd59d0c730577a13dd03
MAYA10_URL='https://archive.org/download/maya_1.0/maya_1.0.iso'
MAYA10_SHA=fcc03081aaf0f43e14e4d5a59a2de774e643dd4aa30be9f11ec5a5e096d2952b
MAYA30_URL='https://archive.org/download/maya_30/maya30.iso'
MAYA30_SHA=1de79a8159ad2cca9705920298b2f7852a81848df538aaf6384df3b4dbc9216b
MAYA40_URL='https://archive.org/download/maya40/maya40.iso'
MAYA40_SHA=ac25cbb58e4a4730e4cc53c47003ffd61cd7d508a39f2976aaa4905353bc9efe
# A portable VC6 SP6 tree, pinned to one commit. GitHub does not promise that
# its generated tarballs are byte-stable, so the archive itself is not
# pinned; the extracted tree is, by its digest below.
MSVC600_COMMIT=001c4bafdcf2ef4b474d693acccd35a91e848f40
MSVC600_URL="https://codeload.github.com/itsmattkc/MSVC600/tar.gz/$MSVC600_COMMIT"

# --- the finished trees: SHA-256 over `sha256sum` of every file, sorted -----
declare -A TREE_SHA=(
    [msvc-4.00-5270]=2e3708a9aa0e42ee59f73de8881cf1aae433e8942e4958d0cb2511114b830e77
    [msvc-4.10-6038]=7eb93003f09ba2aeebce59e0d0a27594402d195edd27997d005025d5e9c02d2e
    [msvc-4.20-6166]=aa37e4e65099bf9b59675152491f4235ea55e6db9056b399221b297c4c21f6cc
    [msvc-5.00-7022]=600f38ae6b8215a88053fb8dfc7c89993178de1b59ae82e605724dbb994f6866
    [msvc-5.00-7153]=293a3d9d24dd49b9116f36129462b3824d95450d2b0453c6ae62237cddef24fc
    [msvc-5.00-7303]=beb48dbb01e6dbbbca7d2c145e6a68ccd79c684149eeb3748a1f930c74601e22
    [msvc-7.00-9466]=453fae59553260c0c5cd79e333d4abb278974df040830ba737c176158c7af9ad
    [msvc-7.10-3077]=566e648d62eca82c7a035a2eb3cdcc8467480a02e4d905784dfb55eda5d7ce6f
    [msvc-6.00-9782]=78ff2ccc2c2c5f9e38cb0155811672b0a4de56f1e673ef779442ce4e89d93edb
    [msvc-6.00-8168]=17b81cd04ffa07047450a2f6c706f51f76b1610f30835e12e25d0b742b2c986a
    [msvc-6.00-8447]=a395f322bc376675f232fdf54d127b38f40383571715e968ecf7343bebf2890e
    [msvc-6.00-8799]=01a57583a0fcfddde94d7d823c56b2df3976a4bff0bcaaf3dfe17d28f39d1ec4
    [msvc-6.00-8966]=43aa462a12e7dfc72055ee8253a11a995d8c092f61a2ccc2985bb1150d39a3ca
    [msvc-6.00-9044]=41ba040bfa329c9d33d780b38cf99b2b976e05391961e702ff879c247ec59793
    [msvc-6.00-8168-c1xx7307]=c46d2632f8e19ebe7ab5a94283d5930c6c4674bec3ea86090119d02a90baae83
    [dxsdk-6.0]=00cd6980c0a9d4c83c6b263cd5c4038453efbc48f88d115276819d946538215c
    [dxsdk-8.0]=9669c34688b8396e63b438d8b41b06494decb47a940ab4c05f42093f615ca832
    [dxsdk-8.1]=f086a340ad92e84b0e28325088c47247ae4048467e5cee6208cb396028c17df8
    [dxsdk-9.0]=e6e801bed8c67a6b15ab6154b2a3b4b830fb9df7a3ec612ee0cc6074f81992ea
    [icl-2.4]=a1a5956d4e1f19abd127ca6e0ef9e384ebef7df85adfc286cd77e87f5423ef7a
    [icl-3.0]=dd5c3ebfb41f5c2f4fac0b02bf6d3cd16f038ac7c8e4fb0600c9ff5f08940a75
    [icl-4.0]=0355308ba40347b1ec7d75ffc46736735b5230a25c27aa9e5f4f6e399a6bb8f7
    [icl-4.5]=c7e45803afa919a8b256e6050c92cb1021e98c11b59e416e72f05a25126fdbab
    [icl-5.0.1]=2f050e98b9985a39652b167a6b7fa853cc9dddc7b048775e7778af24fc46650f
    [icl-6.0.078]=9cbdd9f09e77bf65bf4f64246df57147b1f83dbc2b7bdae546a1a8af24a2633c
    [icl-8.0.046]=733c6bbded14217994057c2eb50d5e3832c43f5466f2da6b4b0976f98929db4d
    [icl-9.0.022]=161d54d0cec4b79dbc0022763f6bc00df4d2bf314679aa61bef78c2d130a991c
    [directmusic-5.3.1.904]=f9ebf333a683b7c9e7df7b94ab7351a38a8f5e1eab72468899d6be199623a1be
    [maxsdk-3.0]=8e3eaf80b7d08568c0844d5245526d19493c61c9369d02b6be208b521532b9be
    [maxsdk-4.0]=612a2e56a1970c535ef6a97c03e83b9e3ac59ad9bde04fba798b6cad52c69af1
    [maxsdk-5.1]=89c9bb3184f03fea6f5ee461f2dc5a6ec3b264f453bb7d9f699b164397931364
    [maya-1.0-devkit]=ef34543d44b4e92ee793f10171da29a5c4d3e2d1b4596e048aa00d8eb1f51a4b
    [maya-3.0-devkit]=f48a4cff2fdd7d940376ed22ece6f7657e00d13fd0a77aa3efaad8bd9b392f88
    [maya-4.0-devkit]=a8c95d7e5bd252520ee8a3f5354a5390e894fbc983b62a5082a3651d514d3581
    [msvc-10.00-40219]=6ac9fc08451a84c0f7ebc75e7ac7ce8ba75c10d868ba63070c1d9f5b1b494635
    [msvc-14.16-27054]=fe9ba354da351b8ace727dc7008aa8f1fa0d9c1c72a850fb5fa3a6cdeac20bc6
    [winsdk-7.1]=d62879953f6d4a4813c15100251819b8898c3e0cca2ec71169562bea8e4f5ede
    [winsdk-10.0.19041]=7bcdd9f9f211a441b722b4ad1d7d99581bfe09a8727ff398d7a9a8fae3220a49
    [dxsdk-2010-06]=31f53ba9f23edc57899d35c9d94e465d85507aacec7e6fa4c6ca481cae4c8ef3
)
ALL=(msvc-4.00-5270 msvc-4.10-6038 msvc-4.20-6166 msvc-5.00-7022 msvc-5.00-7153 msvc-5.00-7303 msvc-7.00-9466 msvc-7.10-3077 msvc-6.00-9782 msvc-6.00-8168 msvc-6.00-8447 msvc-6.00-8799 msvc-6.00-8966 msvc-6.00-9044 msvc-6.00-8168-c1xx7307 dxsdk-6.0 dxsdk-8.0 dxsdk-8.1 dxsdk-9.0 icl-2.4 icl-3.0 icl-4.0 icl-4.5 icl-5.0.1 icl-6.0.078 icl-8.0.046 icl-9.0.022 directmusic-5.3.1.904 maxsdk-3.0 maxsdk-4.0 maxsdk-5.1 maya-1.0-devkit maya-3.0-devkit maya-4.0-devkit msvc-10.00-40219 msvc-14.16-27054 winsdk-7.1 winsdk-10.0.19041 dxsdk-2010-06)
# What each tree's build needs beyond curl, sha256sum and python3.
declare -A NEEDS=(
    [msvc-4.00-5270]="bsdtar" [msvc-4.10-6038]="bsdtar" [msvc-4.20-6166]="bsdtar"
    [msvc-5.00-7022]="bsdtar" [msvc-5.00-7153]="bsdtar" [msvc-5.00-7303]="bsdtar cabextract"
    [msvc-7.00-9466]="7z cabextract" [msvc-7.10-3077]="bsdtar 7z cabextract unar unshield" [msvc-6.00-9782]="" [msvc-6.00-8168]="bsdtar 7z cabextract unar unshield"
    [msvc-6.00-8447]="bsdtar 7z cabextract unar unshield" [msvc-6.00-8799]="bsdtar 7z cabextract unar unshield"
    [msvc-6.00-8966]="bsdtar 7z cabextract unar unshield"
    [msvc-6.00-9044]="bsdtar 7z cabextract unar unshield"
    [msvc-6.00-8168-c1xx7307]="bsdtar 7z cabextract unar unshield" [dxsdk-6.0]="7z" [dxsdk-8.0]="" [dxsdk-8.1]="7z" [dxsdk-9.0]="" [icl-2.4]="" [icl-3.0]="7z unshield" [icl-4.0]="7z unar unshield"
    [icl-4.5]="7z cabextract unar unshield" [icl-5.0.1]="unshield" [icl-6.0.078]="7z unshield" [icl-8.0.046]="7z"
    [icl-9.0.022]="7z" [directmusic-5.3.1.904]="7z cabextract"
    [maxsdk-3.0]="" [maxsdk-4.0]="" [maxsdk-5.1]="" [maya-1.0-devkit]="unshield" [maya-3.0-devkit]="unshield" [maya-4.0-devkit]="unshield"
    [msvc-10.00-40219]="7z cabextract" [msvc-14.16-27054]="" [winsdk-7.1]="7z cabextract" [winsdk-10.0.19041]="" [dxsdk-2010-06]="7z"
)

die() { echo "toolchain: $*" >&2; exit 1; }

tree_sha() {
    (cd "$1" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) \
        | sha256sum | cut -c1-64
}

# fetch FILE URL [SHA256]: download into downloads/ unless already there (and valid).
fetch() {
    local dest="$DL/$1" url="$2" sha="${3:-}"
    if [ -f "$dest" ] && { [ -z "$sha" ] || echo "$sha  $dest" | sha256sum -c --status; }; then
        echo "   have    $1"
        return
    fi
    mkdir -p "$DL"
    echo "   fetch   $1"
    curl --fail --location --retry 5 --retry-all-errors --connect-timeout 30 \
        --continue-at - --progress-bar --output "$dest.part" "$url" \
        || die "download failed: $url"
    if [ -n "$sha" ] && ! echo "$sha  $dest.part" | sha256sum -c --status; then
        rm -f "$dest.part"
        die "$1: SHA-256 mismatch (expected $sha)"
    fi
    mv -f "$dest.part" "$dest"
}

# Lower-case every name below the given directories, so a service-pack overlay
# replaces a file instead of creating a second copy that differs only in case.
lowercase() {
    local path name lower
    while IFS= read -r -d '' path; do
        name=$(basename "$path")
        lower=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')
        [ "$name" = "$lower" ] || mv "$path" "$(dirname "$path")/$lower"
    done < <(find "$@" -depth -mindepth 1 -print0)
}

VC_DIRS=(BIN INCLUDE LIB MFC/INCLUDE MFC/LIB)

# The discs keep some of VC98/INCLUDE under 8.3 names, which VC6 setup
# renames as it installs; without <exception>, <new> and the whole STL fail
# to compile. Each pair is byte-identical to the long-named file of an
# installed VC6 (msvc-6.00-9782).
INCLUDE_LONG_NAMES=(
    algrithm:algorithm      fctional:functional     stdxcept:stdexcept
    streambf:streambuf      strstrem:strstream      xception:exception
    evncptsi.c:eventcpts_i.c                        evntcpts.h:eventcpts.h
    mtsevnts.h:mtsevents.h  mtsevt_i.c:mtsevents_i.c
    mtxadm_i.c:mtxadmin_i.c oledbspc.hh:oledb11spec.hh
    scrddt_i.c:scarddat_i.c scrmgr_i.c:scardmgr_i.c scrsrv_i.c:scardsrv_i.c
    sdkprbld.mak:sdkpropbld.mak                     sspsdl_i.c:sspsidl_i.c
)
long_names() {
    local p
    for p in "${INCLUDE_LONG_NAMES[@]}"; do
        [ ! -f "$1/${p%%:*}" ] || mv -f "$1/${p%%:*}" "$1/${p#*:}"
    done
}

# Visual C++ 4.x: build_vc4 OUT ISO URL SHA DLL...: the disc's MSDEV/BIN
# (without BIN/IDE, the IDE's packages), INCLUDE, LIB, MFC/INCLUDE and
# MFC/LIB, names lower-cased, and the named run-time DLLs of MSDEV/REDIST
# in BIN/. cl.exe, c1xx.exe, c2.exe and link.exe import MSVCRT40.dll (in
# 4.2 it forwards to MSVCRT.DLL 4.20, so that goes in BIN/ too); link.exe
# sorts with its qsort, so, as with VC5, run the tools on these DLLs:
# WINEDLLOVERRIDES='msvcrt40=n' (4.0, 4.1) or 'msvcrt40,msvcrt=n' (4.2).
build_vc4() {
    local out="$1" iso="$2" url="$3" sha="$4" x="$WORK/vc4" f
    shift 4
    fetch "$iso" "$url" "$sha"
    rm -rf "$x"
    mkdir -p "$x" "$out/MFC"
    bsdtar -xf "$DL/$iso" -C "$x" --exclude 'MSDEV/BIN/IDE' MSDEV/BIN MSDEV/INCLUDE MSDEV/LIB \
        MSDEV/MFC/INCLUDE MSDEV/MFC/LIB "${@/#/MSDEV/REDIST/}"
    chmod -R u+w "$x"
    for f in BIN INCLUDE LIB MFC/INCLUDE MFC/LIB; do mv "$x/MSDEV/$f" "$out/$f"; done
    for f in "$@"; do cp "$x/MSDEV/REDIST/$f" "$out/BIN/"; done
    lowercase "$out/BIN" "$out/INCLUDE" "$out/LIB" "$out/MFC/INCLUDE" "$out/MFC/LIB"
    rm -rf "$x"
}

# Visual C++ 5.0 RTM (cl 11.00.7022, link 5.00.7022): CD 1's DevStudio/VC
# command-line tools, headers and libraries, MFC 4.2's MFC/INCLUDE and
# MFC/LIB, the PDB writer and the disassembler that link.exe loads
# (msdis100.dll) from SharedIDE, and msvcp50.dll (which msdis100.dll needs)
# and msvcrt.dll 5.00.7022 from VC/REDIST, all names lower-cased. Under Wine
# the linker must run on this msvcrt.dll (WINEDLLOVERRIDES=msvcrt=n), not on
# Wine's: link.exe sorts the COMDATs that /OPT:ICF folds with msvcrt's qsort
# and keeps the first of each group of equal ones, and Wine's qsort puts
# equal elements in a different order. build_500 and build_500sp2 lay a
# service pack over the tree.
build_500cd() {
    local out="$1" x="$WORK/vc5cd" f
    fetch vc50-cd1.iso "$VC50D1_URL" "$VC50D1_SHA"
    rm -rf "$x"
    mkdir -p "$x" "$out/MFC"
    bsdtar -xf "$DL/vc50-cd1.iso" -C "$x" DEVSTUDIO/VC/BIN DEVSTUDIO/VC/INCLUDE DEVSTUDIO/VC/LIB \
        DEVSTUDIO/VC/MFC/INCLUDE DEVSTUDIO/VC/MFC/LIB \
        DEVSTUDIO/SHAREDIDE/BIN/MSPDB50.DLL DEVSTUDIO/SHAREDIDE/BIN/MSDIS100.DLL \
        DEVSTUDIO/VC/REDIST/MSVCP50.DLL DEVSTUDIO/VC/REDIST/MSVCRT.DLL
    chmod -R u+w "$x"
    for f in BIN INCLUDE LIB MFC/INCLUDE MFC/LIB; do mv "$x/DEVSTUDIO/VC/$f" "$out/$f"; done
    cp "$x/DEVSTUDIO/SHAREDIDE/BIN/MSPDB50.DLL" "$x/DEVSTUDIO/SHAREDIDE/BIN/MSDIS100.DLL" \
        "$x/DEVSTUDIO/VC/REDIST/MSVCP50.DLL" "$x/DEVSTUDIO/VC/REDIST/MSVCRT.DLL" "$out/BIN/"
    chmod -R u+w "$out"
    lowercase "$out/BIN" "$out/INCLUDE" "$out/LIB" "$out/MFC/INCLUDE" "$out/MFC/LIB"
    rm -rf "$x"
}

# Visual C++ 5.0 SP3 (cl/c2 11.00.7303, link 5.10.7303): the RTM tree
# (build_500cd) with Service Pack 3's English compiler and linker (VC/BIN),
# its shared msdis100.dll and mspdb50.dll, its run-time libraries and
# headers (all/vc), its MFC libraries (all/vc/mfc/lib) and its msvcrt.dll
# 5.00.7303 (all/vc/redist) laid over it. SP3's cabinet set begins inside
# vssp3_1.exe.
build_500() {
    local out="$1" x="$WORK/vc5" f
    fetch vs97sp3.zip "$VS97SP3_URL" "$VS97SP3_SHA"
    build_500cd "$out"
    rm -rf "$x"
    mkdir -p "$x/sp3"
    bsdtar -xf "$DL/vs97sp3.zip" -C "$x/sp3"
    python3 - "$x/sp3/vssp3_1.exe" "$x/sp3/VSSP3_1.cab" <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
i = d.find(b'MSCF')
while i >= 0:
    n = struct.unpack_from('<I', d, i + 8)[0]
    if 0 < n <= len(d) - i:
        open(sys.argv[2], 'wb').write(d[i:i + n]); break
    i = d.find(b'MSCF', i + 1)
PY
    for f in 2 3 4 5 6 7 8 9; do mv "$x/sp3/vssp3_$f.cab" "$x/sp3/VSSP3_$f.cab"; done
    cabextract -q -d "$x/sp3/x" "$x/sp3/VSSP3_1.cab"
    for f in c1.dll c1xx.dll c2.exe cvpack.exe link.exe; do
        cp "$x/sp3/x/VS97_SP3/enu/vc/bin/$f" "$out/BIN/$f"
    done
    for f in msdis100.dll mspdb50.dll; do
        cp "$x/sp3/x/VS97_SP3/all/shared/bin/$f" "$out/BIN/$f"
    done
    # SP3's run-time libraries and headers (all/vc: lib, include, bin's
    # cvtres.exe, redist's msvcrt.dll), over the CD's, lower-case like them
    cp "$x/sp3/x/VS97_SP3/all/vc/bin/cvtres.exe" "$x/sp3/x/VS97_SP3/all/vc/redist/msvcrt.dll" "$out/BIN/"
    cp -r "$x/sp3/x/VS97_SP3/all/vc/include/." "$out/INCLUDE/"
    cp "$x/sp3/x/VS97_SP3/all/vc/lib/"* "$out/LIB/"
    # and its MFC libraries (SP3 has no new MFC headers)
    [ -d "$x/sp3/x/VS97_SP3/all/vc/mfc/lib" ] || die "vs97sp3.zip has no all/vc/mfc/lib"
    cp "$x/sp3/x/VS97_SP3/all/vc/mfc/lib/"* "$out/MFC/LIB/"
    chmod -R u+w "$out"
    lowercase "$out/INCLUDE" "$out/LIB" "$out/MFC/LIB"
    rm -rf "$x"
}

# Visual C++ 5.0 SP2 (c1xx 11.00.7149, c2 11.00.7153, link 5.02.7132): the
# RTM tree (build_500cd) with Visual Studio 97 Service Pack 2's English
# compiler and linker (ENU/VC/BIN), its shared msdis100.dll and mspdb50.dll
# (ALL/SHARED/BIN), its run-time libraries and headers (ALL/VC/INCLUDE,
# ALL/VC/LIB), its MFC libraries (ALL/VC/MFC/LIB; SP2 has no new MFC
# headers) and its msvcrt.dll 5.00.7128 (ALL/VC/REDIST) laid over it, names
# lower-cased. SP2 has no new cl.exe: the driver stays the CD's 11.00.7022.
build_500sp2() {
    local out="$1" x="$WORK/vc5sp2" s
    fetch vc50tp-ie40.iso "$VS97SP2_URL" "$VS97SP2_SHA"
    build_500cd "$out"
    rm -rf "$x"
    mkdir -p "$x"
    # (ALL/VC/DEBUG too: three of the PDBs in LIB/ and MFC/LIB/ are links to
    # its files)
    bsdtar -xf "$DL/vc50tp-ie40.iso" -C "$x" VSSP2/ENU/VC/BIN VSSP2/ALL/SHARED/BIN/MSDIS100.DLL \
        VSSP2/ALL/SHARED/BIN/MSPDB50.DLL VSSP2/ALL/VC/INCLUDE VSSP2/ALL/VC/LIB \
        VSSP2/ALL/VC/MFC/LIB VSSP2/ALL/VC/REDIST/MSVCRT.DLL VSSP2/ALL/VC/DEBUG
    chmod -R u+w "$x"
    s="$x/VSSP2"
    lowercase "$s"
    cp "$s/enu/vc/bin/"* "$s/all/shared/bin/"* "$s/all/vc/redist/msvcrt.dll" "$out/BIN/"
    cp -r "$s/all/vc/include/." "$out/INCLUDE/"
    cp "$s/all/vc/lib/"* "$out/LIB/"
    cp "$s/all/vc/mfc/lib/"* "$out/MFC/LIB/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# VC6 RTM (cl/c2 12.00.8168): VC98's command-line tools, headers, CRT and MFC
# libraries from Disc 1, plus the PDB writer from Common.
build_8168() {
    local out="$1" x="$WORK/rtm"
    fetch VS6RTM.iso "$VS6RTM_URL" "$VS6RTM_SHA"
    mkdir -p "$x" "$out/MFC"
    bsdtar -xf "$DL/VS6RTM.iso" -C "$x" \
        VC98/BIN VC98/INCLUDE VC98/LIB VC98/MFC/INCLUDE VC98/MFC/LIB \
        COMMON/MSDEV98/BIN/MSPDB60.DLL
    local d
    for d in "${VC_DIRS[@]}"; do mv "$x/VC98/$d" "$out/$d"; done
    cp "$x/COMMON/MSDEV98/BIN/MSPDB60.DLL" "$out/BIN/"
    chmod -R u+w "$out"
    lowercase "${VC_DIRS[@]/#/$out/}"
    long_names "$out/INCLUDE"
    rm -rf "$x"
}

# VC6 SP3 (back end c2 12.00.8447): the RTM tree with Service Pack 3's English
# VC98 files laid over it. The pressed SP3 disc lacks the new back end; the
# Internet/Core edition of SP3 on the August 1999 TechNet disc carries it as
# msvcep.dll, which SP3 setup installs as VC98/BIN/C2.DLL.
build_8447() {
    local out="$1" x="$WORK/sp3" d
    build_8168 "$out"
    fetch VS6SP3.iso "$VS6SP3_URL" "$VS6SP3_SHA"
    fetch TNSB9908.iso "$TECHNET_URL" "$TECHNET_SHA"
    mkdir -p "$x/pressed" "$x/technet" "$x/core"
    7z x -y -o"$x/pressed" "$DL/VS6SP3.iso" \
        'enu/vc98/bin/*' 'enu/vc98/include/*' 'enu/vc98/lib/*' \
        'enu/vc98/mfc/include/*' 'enu/vc98/mfc/lib/*' >/dev/null
    7z x -y -o"$x/technet" "$DL/TNSB9908.iso" 'VSTUDIO/SP3/*' >/dev/null
    cabextract -q -d "$x/core" "$x/technet/VSTUDIO/SP3/VS6SP3_1.EXE"
    [ -f "$x/core/msvcep.dll" ] || die "the TechNet SP3 package has no msvcep.dll"
    chmod -R u+w "$x"
    lowercase "$x/pressed/enu/vc98"
    for d in "${VC_DIRS[@]}"; do
        d=$(printf '%s' "$d" | tr '[:upper:]' '[:lower:]')
        cp -a "$x/pressed/enu/vc98/$d/." "$out/${d^^}/"
    done
    long_names "$out/INCLUDE"
    cp "$x/core/msvcep.dll" "$out/BIN/c2.dll"
    chmod -R u+w "$out"
    rm -rf "$x"
}
# VC6 SP4 (front end 12.00.8804, back end c2 12.00.8799): the SP3 tree with
# Service Pack 4's English VC98 files laid over it, from the pressed SP4 disc
# (August 2000, X05-86594: a 7z of a raw MDF image of 2448-byte sectors). The
# disc keeps the files uncompressed (enu/vc98/...) and the new back end as
# enu/os/system/msvcep.dll, which setup installs as VC98/BIN/C2.DLL. A
# verified SP3 tree already here is copied rather than built again.
build_8799() {
    local out="$1" x="$WORK/sp4" d
    if [ -d "$TC/msvc-6.00-8447" ] && [ "$(tree_sha "$TC/msvc-6.00-8447")" = "${TREE_SHA[msvc-6.00-8447]}" ]; then
        cp -a "$TC/msvc-6.00-8447" "$out"
    else
        build_8447 "$out"
    fi
    fetch vs6sp4.7z "$VS6SP4_URL" "$VS6SP4_SHA"
    mkdir -p "$x/files"
    7z x -y -o"$x" "$DL/vs6sp4.7z" '*/image/vs6sp4.mdf' >/dev/null
    iso_raw2448 "$x"/*/image/vs6sp4.mdf "$x/sp4.iso"
    python3 -I "$TC/iso.py" x "$x/sp4.iso" "$x/files" enu/ >/dev/null
    chmod -R u+w "$x"
    lowercase "$x/files/enu"
    [ -f "$x/files/enu/os/system/msvcep.dll" ] || die "the SP4 disc has no msvcep.dll"
    [ -d "$x/files/enu/vc98/bin" ] || die "the SP4 disc has no vc98/bin"
    for d in "${VC_DIRS[@]}"; do
        d=$(printf '%s' "$d" | tr '[:upper:]' '[:lower:]')
        [ -d "$x/files/enu/vc98/$d" ] && cp -a "$x/files/enu/vc98/$d/." "$out/${d^^}/"
    done
    long_names "$out/INCLUDE"
    cp "$x/files/enu/os/system/msvcep.dll" "$out/BIN/c2.dll"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# VC6 SP5 (front end 12.00.8804, back end c2 12.00.8966): the SP3 tree with
# Service Pack 5's VC98 files laid over it. SP5 is cumulative and carries its
# new back end the way the TechNet SP3 does, as msvcep.dll beside the
# cabinets, which setup installs as VC98/BIN/C2.DLL. A verified SP3 tree
# already here is copied rather than built again.
build_8966() {
    local out="$1" x="$WORK/sp5" d
    if [ -d "$TC/msvc-6.00-8447" ] && [ "$(tree_sha "$TC/msvc-6.00-8447")" = "${TREE_SHA[msvc-6.00-8447]}" ]; then
        cp -a "$TC/msvc-6.00-8447" "$out"
    else
        build_8447 "$out"
    fi
    fetch VS6SP5.exe "$VS6SP5_URL" "$VS6SP5_SHA"
    mkdir -p "$x/pkg" "$x/files"
    cabextract -q -d "$x/pkg" "$DL/VS6SP5.exe"
    [ -f "$x/pkg/msvcep.dll" ] || die "the SP5 package has no msvcep.dll"
    (cd "$x/pkg" && cabextract -q -d "$x/files" VS6sp51.cab)
    chmod -R u+w "$x"
    lowercase "$x/files"
    [ -d "$x/files/vc98/bin" ] || die "the SP5 package has no vc98/bin"
    for d in "${VC_DIRS[@]}"; do
        d=$(printf '%s' "$d" | tr '[:upper:]' '[:lower:]')
        cp -a "$x/files/vc98/$d/." "$out/${d^^}/"
    done
    long_names "$out/INCLUDE"
    cp "$x/pkg/msvcep.dll" "$out/BIN/c2.dll"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# VC6 Processor Pack (back end c2 build 9044, file version 13.00.9044): the
# SP5 tree with the pack's VC98 files laid over it where its vcpp.inf puts
# them -- c2.dll and MASM 6.15 (ml.exe, h2inc.exe) in BIN/, the SSE/SSE2/3DNow!
# intrinsic headers in INCLUDE/, two of them renamed from their 8.3 names. Its
# CRT source (align.c), samples and documentation are left out. A verified
# SP5 tree already here is copied rather than built again.
build_9044() {
    local out="$1" x="$WORK/vcpp" f
    if [ -d "$TC/msvc-6.00-8966" ] && [ "$(tree_sha "$TC/msvc-6.00-8966")" = "${TREE_SHA[msvc-6.00-8966]}" ]; then
        cp -a "$TC/msvc-6.00-8966" "$out"
    else
        build_8966 "$out"
    fi
    fetch vcpp5.exe "$VCPP5_URL" "$VCPP5_SHA"
    mkdir -p "$x"
    cabextract -q -d "$x" "$DL/vcpp5.exe"
    chmod -R u+w "$x"
    for f in c2.dll ml.exe ml.err h2inc.exe h2inc.err; do
        [ -f "$x/$f" ] || die "the Processor Pack has no $f"
        cp "$x/$f" "$out/BIN/"
    done
    for f in dvec.h fpieee.h fvec.h ivec.h malloc.h mm3dnow.h mmintrin.h \
             emmint_1.h:emmintrin.h xmmint_1.h:xmmintrin.h; do
        [ -f "$x/${f%%:*}" ] || die "the Processor Pack has no ${f%%:*}"
        cp "$x/${f%%:*}" "$out/INCLUDE/${f#*:}"
    done
    chmod -R u+w "$out"
    rm -rf "$x"
}

# VC6 RTM's driver and back end (cl.exe, c2.dll 12.00.8168) with Visual C++
# 5.0 SP3's C++ front end (c1xx.dll 11.00.7307) and the PDB writer that front
# end loads (mspdb50.dll): the msvc-6.00-8168 tree with those two files of
# msvc-5.00-7303 laid into BIN/. A C++ object it compiles carries @comp.id
# "C" (0x0a) build 8168, as the Shogo 2.2 game objects do (shogosrc
# progress/COMPILERS.md); VC6's own c1xx.dll writes C++ (0x0b). The driver
# still defines _MSC_VER 1200: a build that wants VC5's 1100 passes
# /D_MSC_VER=1100. Verified trees already here are copied rather than built
# again.
build_8168c1xx() {
    local out="$1" t f
    for t in msvc-6.00-8168 msvc-5.00-7303; do
        if [ ! -d "$TC/$t" ] || [ "$(tree_sha "$TC/$t")" != "${TREE_SHA[$t]}" ]; then
            build "$t"
        fi
    done
    cp -a "$TC/msvc-6.00-8168" "$out"
    for f in c1xx.dll mspdb50.dll; do
        cp "$TC/msvc-5.00-7303/BIN/$f" "$out/BIN/$f"
    done
    chmod -R u+w "$out"
}

# Visual C++ .NET 2003 (cl/c2 13.10.3077, link 7.10.3077): the command-line
# tools, headers and libraries a VS.NET 2003 install puts in Vc7/, laid out
#   bin/  include/  lib/  atlmfc/include/  atlmfc/lib/
#   PlatformSDK/include/  PlatformSDK/lib/
# with the PDB writer (mspdb71.dll, msobj71.dll) beside cl.exe, and the
# C/C++ runtime DLLs the tools run on (msvcr71.dll, msvcp71.dll, which setup
# puts in system32): with Wine's own, the C++ front end never finishes. Most of Vc7/
# lies uncompressed on the discs (Disc 2 adds the MFC DLL import libraries,
# mfc71.lib and its kin, and msobj71.dll); the Platform SDK that setup installs under
# Vc7/PlatformSDK is in merge-module cabinets stored inside vs_setup.msi,
# which msi.py maps to their install paths. Names are as installed; the
# Platform SDK's directories, which the package spells both Include and
# include, are lower-cased.
VC71_BIN=(cl.exe c1.dll c1xx.dll c2.dll link.exe lib.exe ml.exe rc.exe rcdll.dll
          cvtres.exe dumpbin.exe editbin.exe nmake.exe undname.exe bscmake.exe atlprov.dll)
iso_raw2448() {
    # A raw image of 2448-byte sectors (2352 + subchannel) -> 2048-byte ISO.
    python3 -I -c '
import sys
with open(sys.argv[1], "rb") as f, open(sys.argv[2], "wb") as o:
    while True:
        s = f.read(2448)
        if not s:
            break
        o.write(s[16:2064] if s[15] == 1 else s[24:2072])
' "$1" "$2"
}
build_7103077() {
    local out="$1" x="$WORK/vs71" vc='Program Files/Microsoft Visual Studio .NET 2003'
    local f key cab path rel top
    fetch VSPROD1.7z "$VS71D1_URL" "$VS71D1_SHA"
    fetch VSPROD2.iso "$VS71D2_URL" "$VS71D2_SHA"
    mkdir -p "$x/d1" "$x/d2" "$x/msi" "$x/cab" "$out/bin" "$out/PlatformSDK"
    7z x -y -o"$x" "$DL/VSPROD1.7z" '*/image/VSPROD1.mdf' >/dev/null
    iso_raw2448 "$x"/*/image/VSPROD1.mdf "$x/d1.iso"
    rm -rf "$x"/2003-05_*
    7z x -y -o"$x/d1" "$x/d1.iso" "$vc/Vc7/include" "$vc/Vc7/lib" "$vc/Vc7/bin" \
        "$vc/Vc7/atlmfc/include" "$vc/Vc7/atlmfc/lib" \
        "$vc/Common7/IDE/mspdb71.dll" Win/System/msvcr71.dll Win/System/msvcp71.dll \
        vs_setup.msi >/dev/null
    7z x -y -o"$x/d2" "$DL/VSPROD2.iso" "$vc/Vc7/atlmfc/lib" "$vc/Common7/IDE/msobj71.dll" >/dev/null
    for f in "${VC71_BIN[@]}"; do
        [ -f "$x/d1/$vc/Vc7/bin/$f" ] || die "Disc 1 has no Vc7/bin/$f"
        cp "$x/d1/$vc/Vc7/bin/$f" "$out/bin/"
    done
    cp "$x/d1/$vc/Common7/IDE/mspdb71.dll" "$x/d2/$vc/Common7/IDE/msobj71.dll" \
       "$x/d1/Win/System/msvcr71.dll" "$x/d1/Win/System/msvcp71.dll" "$out/bin/"
    mv "$x/d1/$vc/Vc7/include" "$x/d1/$vc/Vc7/lib" "$x/d1/$vc/Vc7/atlmfc" "$out/"
    cp -a "$x/d2/$vc/Vc7/atlmfc/lib/." "$out/atlmfc/lib/"
    7z x -y -o"$x/msi" "$x/d1/vs_setup.msi" >/dev/null
    python3 -I "$TC/msi.py" "$x/msi" >"$x/files"
    while IFS=$'\t' read -r key cab path; do
        case "${path,,}" in
            "${vc,,}/vc7/platformsdk/include/"*|"${vc,,}/vc7/platformsdk/lib/"*) ;;
            *) continue ;;
        esac
        [ -n "$cab" ] || die "PlatformSDK file $path is not in a cabinet"
        if [ ! -d "$x/cab/$cab" ]; then
            mkdir -p "$x/cab/$cab"
            cabextract -q -d "$x/cab/$cab" "$x/msi/$cab"
        fi
        rel="${path:$(( ${#vc} + 17 ))}"          # past .../Vc7/PlatformSDK/
        top="${rel%%/*}"
        rel="${top,,}/${rel#*/}"
        mkdir -p "$out/PlatformSDK/$(dirname "$rel")"
        cp "$x/cab/$cab/$key" "$out/PlatformSDK/$rel"
    done <"$x/files"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Visual C++ .NET 2002 (cl/c2 13.00.9466, link 7.00.9466), in the layout of
# msvc-7.10-3077: the files a VS.NET 2002 install puts in Vc7/bin (only the
# tools the build needs), Vc7/include, Vc7/lib, Vc7/atlmfc/include,
# Vc7/atlmfc/lib, and the Platform SDK of Vc7/PlatformSDK, with the PDB
# writer (mspdb70.dll, msobj10.dll) and the runtime DLLs the tools run on
# (msvcr70.dll, msvcp70.dll) beside cl.exe. Vc7/ lies uncompressed on the
# discs, but setup spreads it over three of them: Disc 2 has 42 of the C
# headers of Vc7/include, Disc 3 has undname.exe and Vc7/lib/kernel32.lib.
# vs_setup.msi (read with -tCompound: 7z takes it for a PE image otherwise)
# lists what setup installs there, and the tree is checked against that list.
# The Platform SDK is in merge-module cabinets inside vs_setup.msi, as for
# 7.10.
VC70_BIN=(cl.exe c1.dll c1xx.dll c2.dll link.exe lib.exe ml.exe rc.exe rcdll.dll
          cvtres.exe dumpbin.exe editbin.exe nmake.exe undname.exe bscmake.exe atlprov.dll)
disc_7z() {   # disc_7z <7z of a raw MDF image> <iso out>
    local d; d=$(mktemp -d "$WORK/mdf.XXXXXX")
    7z x -y -o"$d" "$1" '*/image/*.mdf' >/dev/null
    iso_raw2448 "$d"/*/image/*.mdf "$2"
    rm -rf "$d"
}
build_7009466() {
    local out="$1" x="$WORK/vs70" vc='Program Files/Microsoft Visual Studio .NET'
    local f n key cab path rel top d line
    fetch vs70-VSPROD1.7z "$VS70D1_URL" "$VS70D1_SHA"
    fetch vs70-VSPROD2.7z "$VS70D2_URL" "$VS70D2_SHA"
    fetch vs70-VSPROD3.7z "$VS70D3_URL" "$VS70D3_SHA"
    mkdir -p "$x/msi" "$x/cab" "$out/bin" "$out/atlmfc" "$out/PlatformSDK"
    for n in 1 2 3; do
        disc_7z "$DL/vs70-VSPROD$n.7z" "$x/d$n.iso"
        7z x -y -o"$x/d$n" "$x/d$n.iso" "$vc/Vc7/include" "$vc/Vc7/lib" "$vc/Vc7/bin" \
            "$vc/Vc7/atlmfc/include" "$vc/Vc7/atlmfc/lib" >/dev/null
        for d in include lib atlmfc/include atlmfc/lib; do
            [ ! -d "$x/d$n/$vc/Vc7/$d" ] || { mkdir -p "$out/$d"; cp -a "$x/d$n/$vc/Vc7/$d/." "$out/$d/"; }
        done
    done
    7z x -y -o"$x/d1" "$x/d1.iso" "$vc/Common7/IDE/mspdb70.dll" "$vc/Common7/IDE/msobj10.dll" \
        Win/System/msvcr70.dll Win/System/msvcp70.dll vs_setup.msi >/dev/null
    for f in "${VC70_BIN[@]}"; do
        for n in 1 2 3; do
            [ ! -f "$x/d$n/$vc/Vc7/bin/$f" ] || { cp "$x/d$n/$vc/Vc7/bin/$f" "$out/bin/"; break; }
        done
        [ -f "$out/bin/$f" ] || die "no disc has Vc7/bin/$f"
    done
    cp "$x/d1/$vc/Common7/IDE/mspdb70.dll" "$x/d1/$vc/Common7/IDE/msobj10.dll" \
       "$x/d1/Win/System/msvcr70.dll" "$x/d1/Win/System/msvcp70.dll" "$out/bin/"
    7z x -tCompound -y -o"$x/msi" "$x/d1/vs_setup.msi" >/dev/null
    python3 -I "$TC/msi.py" "$x/msi" >"$x/files"
    : >"$x/want"
    while IFS= read -r line; do     # (not IFS=tab: the empty cabinet field of a file on the disc would collapse)
        key="${line%%$'\t'*}"; line="${line#*$'\t'}"; cab="${line%%$'\t'*}"; path="${line#*$'\t'}"
        case "${path,,}" in
            "${vc,,}/vc7/include/"*|"${vc,,}/vc7/lib/"*|"${vc,,}/vc7/atlmfc/include/"*|"${vc,,}/vc7/atlmfc/lib/"*)
                printf '%s\n' "${path:$(( ${#vc} + 5 ))}" >>"$x/want"; continue ;;
            "${vc,,}/vc7/platformsdk/include/"*|"${vc,,}/vc7/platformsdk/lib/"*) ;;
            *) continue ;;
        esac
        [ -n "$cab" ] || die "PlatformSDK file $path is not in a cabinet"
        if [ ! -d "$x/cab/$cab" ]; then
            mkdir -p "$x/cab/$cab"
            cabextract -q -d "$x/cab/$cab" "$x/msi/$cab"
        fi
        rel="${path:$(( ${#vc} + 17 ))}"          # past .../Vc7/PlatformSDK/
        top="${rel%%/*}"
        rel="${top,,}/${rel#*/}"
        mkdir -p "$out/PlatformSDK/$(dirname "$rel")"
        cp "$x/cab/$cab/$key" "$out/PlatformSDK/$rel"
    done <"$x/files"
    # Vc7/ as setup installs it, from the discs: no file missing, none extra
    (cd "$out" && find include lib atlmfc -type f) | LC_ALL=C sort >"$x/have"
    LC_ALL=C sort -u "$x/want" | cmp -s - "$x/have" \
        || die "Vc7/ on the discs does not match vs_setup.msi's list: $(LC_ALL=C sort -u "$x/want" | diff - "$x/have" | head -5)"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# The DirectX 8.1 SDK (October 2001): its include/ and lib/ as shipped, and
# its readme. The download is a self-extracting zip whose DXSDK/ folder is
# the SDK's install tree.
# The DirectX 9.0 SDK (December 2002): its Include/ and Lib/ as shipped, and
# its readme, read out of the self-extracting zip with python3.
build_dxsdk90() {
    local out="$1"
    fetch dx9sdk.exe "$DXSDK90_URL" "$DXSDK90_SHA"
    mkdir -p "$out"
    python3 -I - "$DL/dx9sdk.exe" "$out" <<'PY'
import os, sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
for n in z.namelist():
    if n.endswith('/') or not (n.startswith(('Include/', 'Lib/')) or n == 'dxreadme.htm'):
        continue
    dest = os.path.join(sys.argv[2], n)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, 'wb') as f:
        f.write(z.read(n))
PY
}

# The DirectX 6.0 SDK (July 1998): INCLUDE/, LIB/ (with its Borland
# libraries in LIB/BORLAND/) and DXREADME.TXT from the SDK CD, lower-cased
# like the VC5 tree they are used with.
build_dxsdk60() {
    local out="$1"
    fetch Dx6SDK.iso "$DXSDK60_URL" "$DXSDK60_SHA"
    mkdir -p "$out"
    # (bsdtar reads no entries from this ISO; 7z does)
    7z x -y -o"$out" "$DL/Dx6SDK.iso" INCLUDE LIB DXREADME.TXT >/dev/null
    chmod -R u+w "$out"
    lowercase "$out"
}

# The DirectX 8.0 SDK (November 2000): its include/ and lib/ as shipped, and
# its readme, read out of the self-extracting zip with python3.
build_dxsdk80() {
    local out="$1"
    fetch dx8sdk.exe "$DXSDK80_URL" "$DXSDK80_SHA"
    mkdir -p "$out"
    python3 -I - "$DL/dx8sdk.exe" "$out" <<'PY'
import os, sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
for n in z.namelist():
    if n.endswith('/') or not (n.startswith(('include/', 'lib/')) or n == 'dxreadme.txt'):
        continue
    dest = os.path.join(sys.argv[2], n)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, 'wb') as f:
        f.write(z.read(n))
PY
}

build_dxsdk81() {
    local out="$1" x="$WORK/dx81"
    fetch dx81sdk_full.exe "$DXSDK81_URL" "$DXSDK81_SHA"
    mkdir -p "$x" "$out"
    7z x -y -o"$x" "$DL/dx81sdk_full.exe" \
        DXF/DXSDK/include DXF/DXSDK/lib DXF/DXSDK/DXReadme.txt >/dev/null
    mv "$x/DXF/DXSDK/include" "$x/DXF/DXSDK/lib" "$x/DXF/DXSDK/DXReadme.txt" "$out/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# A Max SDK zip's Include and Lib folders as include/ and lib/.
take_maxsdk() {   # take_maxsdk <zip> <top folder in the zip> <out>
    python3 -I - "$1" "$2" "$3" <<'PY'
import os, sys, zipfile
z, top, out = sys.argv[1:]
for info in zipfile.ZipFile(z).infolist():
    parts = info.filename.replace('\\', '/').split('/')
    if len(parts) < 3 or parts[0].lower() != top.lower() or info.is_dir():
        continue
    sub = parts[1].lower()
    if sub not in ('include', 'lib'):
        continue
    dest = os.path.join(out, sub, *parts[2:])
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with zipfile.ZipFile(z).open(info) as f, open(dest, 'wb') as o:
        o.write(f.read())
PY
}

# 3ds Max 3 (MAX_RELEASE 3000, API 7).
build_maxsdk30() {
    fetch Max3sdk.zip "$MAXSDK30_URL" "$MAXSDK30_SHA"
    take_maxsdk "$DL/Max3sdk.zip" Max3sdk "$1"
}

# 3ds Max 4: no copy of the 4.0 SDK has turned up, so the 4.2 SDK (2001-05),
# which keeps 4.0's plug-in API (MAX_API_NUM 8; 4.x plug-ins are binary
# compatible), with plugapi.h's MAX_RELEASE put back to 4.0's 4000: what a
# plug-in's LibVersion() returns (Update 2's *40 plug-ins: 0x0FA00800).
build_maxsdk40() {
    fetch maxsdk-4.2.0.85.zip "$MAXSDK42_URL" "$MAXSDK42_SHA"
    take_maxsdk "$DL/maxsdk-4.2.0.85.zip" maxsdk "$1"
    local h="$1/include/plugapi.h"
    grep -q '^#define MAX_RELEASE  4200' "$h" || die "maxsdk-4.0: plugapi.h is not the 4.2 one expected"
    sed -i 's|^#define MAX_RELEASE  4200 .*|#define MAX_RELEASE  4000        // toolchain/fetch.sh: 4.2 SDK, 4.0 release (was 4200)|' "$h"
    # The 4.2 headers spell some parameters and returns INT_PTR / UINT_PTR
    # (ClassDesc::GetRsrcString, MaxMsgBox, ...), which the Platform SDK its
    # libraries were built with defines as int / unsigned int and VC6's own
    # basetsd.h as long / unsigned long: under VC6 they mangle as long and
    # miss core.lib's (and the 4.0 core.dll's) exports. Spelled as the 4.2
    # build saw them (udmia64.h's INT_PTR_MSVC70 is the same fix, applied
    # where Discreet remembered to).
    find "$1/include" -type f -exec sed -i -E 's/\bUINT_PTR\b/unsigned int/g; s/\bINT_PTR\b/int/g' {} +
}

# 3ds Max 5.1: no copy of the 5.1 SDK has turned up, so the 5.0 SDK
# (2002-06), which keeps the plug-in API (MAX_API_NUM 8, as 4.x; 5.x
# plug-ins are binary compatible), with plugapi.h's MAX_RELEASE put
# forward to 5.1's 5100: what a plug-in's LibVersion() returns
# (nlascexp.dle: 0x13EC0800). INT_PTR / UINT_PTR as in build_maxsdk40: the
# 5.0 core.lib also exports ClassDesc::GetRsrcString(int).
build_maxsdk51() {
    fetch max5sdk.zip "$MAXSDK50_URL" "$MAXSDK50_SHA"
    take_maxsdk "$DL/max5sdk.zip" max5sdk "$1"
    local h="$1/include/plugapi.h"
    grep -q '^#define MAX_RELEASE  5000 ' "$h" || die "maxsdk-5.1: plugapi.h is not the 5.0 one expected"
    sed -i 's|^#define MAX_RELEASE  5000 .*|#define MAX_RELEASE  5100        // toolchain/fetch.sh: 5.0 SDK, 5.1 release (was 5000)|' "$h"
    find "$1/include" -type f -exec sed -i -E 's/\bUINT_PTR\b/unsigned int/g; s/\bINT_PTR\b/int/g' {} +
}

# A Maya Windows CD's developer kit: the InstallShield cabinets' include and
# library file groups.
build_mayadevkit() {   # build_mayadevkit <out> <iso> <url> <sha> <folder of DATA1.CAB on the CD>
    local out="$1" x="$WORK/maya"
    fetch "$2" "$3" "$4"
    rm -rf "$x"; mkdir -p "$x/cd" "$out"
    python3 -I "$TC/iso.py" x "$DL/$2" "$x/cd" "$5" >/dev/null
    local cab; cab=$(find "$x/cd" -maxdepth 2 -iname data1.cab | head -1)
    [ -n "$cab" ] || die "$2: no DATA1.CAB"
    unshield -d "$x/files" -g 'Developer Include Files' x "$cab" >/dev/null
    unshield -d "$x/files" -g 'Developer Libraries' x "$cab" >/dev/null
    mkdir -p "$out/include"   # as Maya installs them: include/maya/*.h (they #include <maya/...>)
    mv "$x/files/Developer_Include_Files" "$out/include/maya"
    mv "$x/files/Developer_Libraries" "$out/lib"
    rm -rf "$x"
}

# VC6 SP6 (c2 12.00.9782) as a portable Common/ + VC98/ tree.
build_9782() {
    local out="$1" x="$WORK/9782"
    fetch "MSVC600-$MSVC600_COMMIT.tar.gz" "$MSVC600_URL"
    mkdir -p "$x"
    tar -xzf "$DL/MSVC600-$MSVC600_COMMIT.tar.gz" -C "$x"
    mv "$x/MSVC600-$MSVC600_COMMIT" "$out"
    rm -rf "$x"
}

# Intel C/C++ 2.4 (build P98012), the "plug-in" for Visual C++ 4.x/5.0:
# ICC98012.EXE is an InstallShield Launcher SE self-extractor around two
# InstallShield 3 archives, _SETUP.LIB and the data; is3.py unpacks them
# (no setup is run). icl/bin, icl/include and icl/lib become BIN, INCLUDE
# and LIB, and LIB also gets shared/'s math libraries (libm.lib, libmmt.lib
# and their checking variants), which setup puts in a shared directory.
# No licence check.
build_icl24() {
    local out="$1" x="$WORK/icl24"
    fetch icl-2.4-ICC98012.EXE "$ICL24_URL" "$ICL24_SHA"
    mkdir -p "$x" "$out/BIN" "$out/INCLUDE" "$out/LIB"
    python3 -I "$TC/is3.py" x "$DL/icl-2.4-ICC98012.EXE" "$x"
    local f="$x/0"
    [ -f "$f/icl/bin/mcpcom.exe" ] || die "ICC98012.EXE: no icl/bin/mcpcom.exe in its first archive"
    cp "$f"/icl/bin/* "$out/BIN/"
    cp "$f"/icl/include/* "$out/INCLUDE/"
    cp "$f"/icl/lib/* "$f"/shared/*.lib "$out/LIB/"
    rm -rf "$x"
}

# Intel C/C++ 3.0 (build 98309), the plug-in for Visual C++ 5.0 and 6.0:
# P98309.EXE is a self-extracting cabinet around an InstallShield 5 setup,
# whose data1.cab has the compiler's file groups. The patch carries the
# whole compiler (icl.exe, mcpcom.exe, xilink.exe, ...) and its libraries,
# but no headers: compiler_bin_files becomes BIN, the two lib groups LIB.
# No licence check. There is no INCLUDE/: the compiler reads the headers of
# the Visual C++ it runs with.
build_icl30() {
    local out="$1" x="$WORK/icl30"
    fetch icl-3.0-P98309.EXE "$ICL30_URL" "$ICL30_SHA"
    mkdir -p "$x/sfx" "$x/files" "$out/BIN" "$out/LIB"
    7z x -y -o"$x/sfx" "$DL/icl-3.0-P98309.EXE" >/dev/null
    unshield -d "$x/files" x "$x/sfx/data1.cab" >/dev/null
    local f="$x/files"
    [ -f "$f/compiler_bin_files/mcpcom.exe" ] || die "P98309.EXE: no compiler_bin_files/mcpcom.exe in data1.cab"
    cp "$f"/compiler_bin_files/* "$out/BIN/"
    cp "$f"/compiler_lib_files_\(non-shared\)/* "$f"/Compiler_lib_files_\(shared\)/* "$out/LIB/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Intel C/C++ 4.0 (build 99100), the evaluation release: a RAR holding the
# InstallShield setup (COMPEVAL.EXE, a self-extracting archive) whose
# data1.cab has the compiler's file groups.
build_icl4() {
    local out="$1" x="$WORK/icl"
    fetch ICLv.4.0.rar "$ICL_URL" "$ICL_SHA"
    mkdir -p "$x/setup" "$x/files" "$out/BIN" "$out/INCLUDE" "$out/LIB"
    unar -q -o "$x/rar" "$DL/ICLv.4.0.rar" >/dev/null
    7z x -y -o"$x/setup" "$x/rar/ICL4.INS/COMPEVAL.EXE" >/dev/null
    unshield -d "$x/files" x "$x/setup/data1.cab" >/dev/null
    local f="$x/files"
    cp "$f"/Compiler_Bin_Files/* "$f"/Compiler_Bin_Files_\(shared\)/* \
       "$f"/Shared_DLLs/Msvcrt.dll "$out/BIN/"
    cp "$f"/Compiler_Include_files/* "$out/INCLUDE/"
    cp "$f"/Compiler_Lib_files_\(non-shared\)/* "$f"/Compiler_Lib_files_\(shared\)/* "$out/LIB/"
    # The evaluation's licence check is one function; the archive's own
    # $ICL.COM names the byte that turns it into an immediate return
    # (offset 0xA8D0, push ebp -> ret). The original is kept beside it.
    local icl="$out/BIN/icl.exe"
    [ "$(stat -c %s "$icl")" = 151041 ] || die "icl.exe is not the expected 151,041 bytes"
    [ "$(od -An -tx1 -j $((0xA8D0)) -N1 "$icl" | tr -d ' ')" = 55 ] \
        || die "icl.exe: unexpected byte at 0xA8D0"
    cp "$icl" "$icl.orig"
    printf '\xc3' | dd of="$icl" bs=1 seek=$((0xA8D0)) conv=notrunc status=none
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Intel C/C++ 4.5 (build 00015): the evaluation release, c45eval.exe, a
# self-extracting archive around an InstallShield setup laid out as 4.0's.
# The 30-day trial is one call in icl.exe's main, whose result decides
# whether to go on; it also builds the watermark that is passed to mcpcom
# as -mP2OPT_embed_string= and embedded in every object. Replacing the call
# (offset 0x205A) with mov al,1 drops both, as a licensed copy would. (The
# patch distributed with it, crack.exe, jumps over the argument parser as
# well and leaves a compiler that sees no files.)
build_icl45() {
    local out="$1" x="$WORK/icl45"
    fetch icl-4.5-c45eval.exe "$ICL45_URL" "$ICL45_SHA"
    mkdir -p "$x/setup" "$x/files" "$out/BIN" "$out/INCLUDE" "$out/LIB"
    7z x -y -o"$x/setup" "$DL/icl-4.5-c45eval.exe" >/dev/null
    unshield -d "$x/files" x "$x/setup/compiler/icc/data1.cab" >/dev/null
    local f="$x/files"
    cp "$f"/Compiler_Bin_Files/* "$f"/Compiler_Bin_Files_\(shared\)/* \
       "$f"/Shared_DLLs/Msvcrt.dll "$out/BIN/"
    cp "$f"/Compiler_Include_files/* "$out/INCLUDE/"
    cp "$f"/Compiler_Lib_files_\(shared\)/* "$out/LIB/"
    local icl="$out/BIN/icl.exe"
    [ "$(stat -c %s "$icl")" = 167936 ] || die "icl.exe is not the expected 167,936 bytes"
    [ "$(od -An -tx1 -j $((0x205A)) -N5 "$icl" | tr -d ' ')" = e8d1780000 ] \
        || die "icl.exe: unexpected bytes at 0x205A"
    cp "$icl" "$icl.orig"
    printf '\xb0\x01\x90\x90\x90' | dd of="$icl" bs=1 seek=$((0x205A)) conv=notrunc status=none
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Intel C++ 5.0.1 (build 010525Z): the IA-32 compiler's InstallShield cabinet
# from the 5.0.1 release, laid out as 4.0's, with the release's licence file
# (WINDOW~1.LIC on the disc) in BIN/ as intel.lic: FLEXlm finds it there.
build_icl5() {
    local out="$1" x="$WORK/icl5"
    fetch icl-5.0.1-data1.cab "$ICL5_CAB_URL" "$ICL5_CAB_SHA"
    fetch icl-5.0.1-data1.hdr "$ICL5_HDR_URL" "$ICL5_HDR_SHA"
    fetch icl-5.0.1.lic "$ICL5_LIC_URL" "$ICL5_LIC_SHA"
    mkdir -p "$x/cab" "$x/files" "$out/BIN" "$out/INCLUDE" "$out/LIB"
    cp "$DL/icl-5.0.1-data1.cab" "$x/cab/data1.cab"
    cp "$DL/icl-5.0.1-data1.hdr" "$x/cab/data1.hdr"
    unshield -d "$x/files" x "$x/cab/data1.cab" >/dev/null
    local f="$x/files"
    cp "$f"/Compiler32_Bin_Files/* "$f"/Compiler32_Bin_Files_\(shared\)/* \
       "$f"/Shared_DLLs/Msvcrt.dll "$out/BIN/"
    cp "$f"/Compiler32_Include_files/* "$out/INCLUDE/"
    cp "$f"/Compiler32_Lib_files_\(shared\)/* "$out/LIB/"
    cp "$DL/icl-5.0.1.lic" "$out/BIN/intel.lic"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# msi_tree MSI CAB PREFIX OUT: unpack what a Windows Installer package installs
# below PREFIX (a path from its TARGETDIR, matched without regard to case)
# into OUT, upper-casing the first directory below PREFIX (Bin -> BIN) to
# give icl-4.0's BIN/INCLUDE/LIB layout. msi.py reads the package's tables:
# Wine's msiexec cannot do an administrative install (msiexec /a).
msi_tree() {
    local msi="$1" cab="$2" prefix="${3,,}/" out="$4" x="$WORK/msi"
    local key path head rest top dst
    rm -rf "$x"
    mkdir -p "$x/streams" "$x/cab"
    7z x -y -o"$x/streams" "$msi" >/dev/null
    cabextract -q -d "$x/cab" "$cab"
    python3 -I "$TC/msi.py" "$x/streams" >"$x/files"
    while IFS=$'\t' read -r key _ path; do
        head="${path:0:${#prefix}}"
        [ "${head,,}" = "$prefix" ] || continue
        rest="${path:${#prefix}}"
        case "$rest" in */*) ;; *) continue ;; esac
        top="${rest%%/*}"
        dst="$out/${top^^}/${rest#*/}"
        mkdir -p "$(dirname "$dst")"
        cp "$x/cab/$key" "$dst"
    done <"$x/files"
    rm -rf "$x"
}

# Intel C++ 6.0 (build 020321Z): the IA32 package of the 6.0.078 CD. Its
# FLEXlm licence check is one call in icl.exe; the release's own patcher
# (Crack/crk-ic60078.exe, PatchFX) replaces it at file offset 0x4063 with
# nop;nop;nop;xor eax,eax -- "licence obtained". The original is kept beside it.
build_icl6() {
    local out="$1" x="$WORK/icl6" d
    fetch icl-6.0.078.zip "$ICL6_URL" "$ICL6_SHA"
    mkdir -p "$x"
    bsdtar -xf "$DL/icl-6.0.078.zip" -C "$x" '6.0.078/x86/*'
    d="$x/6.0.078/x86"
    msi_tree "$d/Intel(R) C++ Compiler 6.0.msi" "$d/Data.Cab" Intel/Compiler60/IA32 "$out"
    local icl="$out/BIN/icl.exe"
    [ "$(stat -c %s "$icl")" = 688128 ] || die "icl.exe is not the expected 688,128 bytes"
    [ "$(od -An -tx1 -j $((0x4063)) -N5 "$icl" | tr -d ' ')" = e8889c0000 ] \
        || die "icl.exe: unexpected bytes at 0x4063"
    cp "$icl" "$icl.orig"
    printf '\x90\x90\x90\x33\xc0' | dd of="$icl" bs=1 seek=$((0x4063)) conv=notrunc status=none
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Intel C++ 8.0 (build 20040211Z, package W_CC_PC_8.0.046): the IA32 package
# inside the self-extracting W_CC_PC_8.0.046.exe. FLEXlm finds a licence file
# in the compiler's own BIN/, so the release's intel.lic goes there.
build_icl8() {
    local out="$1" x="$WORK/icl8" d
    fetch icl-8.0.046.zip "$ICL8_URL" "$ICL8_SHA"
    mkdir -p "$x/sfx"
    bsdtar -xf "$DL/icl-8.0.046.zip" -C "$x" 8.0.046/W_CC_PC_8.0.046.exe 8.0.046/intel.lic
    7z x -y -o"$x/sfx" "$x/8.0.046/W_CC_PC_8.0.046.exe" >/dev/null
    d="$x/sfx/IA32"
    msi_tree "$d/Intel(R) C++ Compiler 8.0.msi" "$d/Data1.cab" Intel/CPP/Compiler80/Ia32 "$out"
    cp "$x/8.0.046/intel.lic" "$out/BIN/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Intel C++ 9.0 (build 20050809Z): the IA32 compiler package of 9.0.022, with
# the release's intel_TBE.lic in BIN/ as for 8.0.
build_icl9() {
    local out="$1" x="$WORK/icl9" d
    fetch icl-9.0.022.zip "$ICL9_URL" "$ICL9_SHA"
    mkdir -p "$x"
    bsdtar -xf "$DL/icl-9.0.022.zip" -C "$x" '9.0.022/IA32/Compiler/IA32/*' 9.0.022/IA32/Crack/intel_TBE.lic
    d="$x/9.0.022/IA32/Compiler/IA32"
    msi_tree "$d/Intel(R) C++ Compiler 9.0.msi" "$d/Data1.cab" Intel/Compiler/C++/9.0/IA32 "$out"
    cp "$x/9.0.022/IA32/Crack/intel_TBE.lic" "$out/BIN/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Microsoft DirectMusic (file versions 5.3.1.904 and 5.3.0.900), not a
# compiler: nolfsrc's modern build installs it in the game directory so the
# music plays under Wine and Proton without winetricks. The nine DLLs as
# dxnt.cab inside the February 2010 redistributable holds them, unmodified,
# and SHA256SUMS of them, which the build checks before installing them.
DIRECTMUSIC_DLLS=(dmband.dll dmcompos.dll dmime.dll dmloader.dll dmscript.dll
                  dmstyle.dll dmsynth.dll dmusic.dll dswave.dll)
build_directmusic() {
    local out="$1" x="$WORK/dmusic" f
    fetch directx_feb2010_redist.exe "$DXFEB2010_URL" "$DXFEB2010_SHA"
    mkdir -p "$x" "$out"
    # (both cabinets carry a few bytes of padding after their last block,
    # which cabextract warns about; the tree digest checks what comes out)
    cabextract -q -d "$x" -F dxnt.cab "$DL/directx_feb2010_redist.exe" 2>/dev/null
    [ -f "$x/dxnt.cab" ] || die "the redistributable has no dxnt.cab"
    for f in "${DIRECTMUSIC_DLLS[@]}"; do
        cabextract -q -d "$out" -L -F "$f" "$x/dxnt.cab" 2>/dev/null
        [ -f "$out/$f" ] || die "dxnt.cab has no $f"
    done
    (cd "$out" && sha256sum "${DIRECTMUSIC_DLLS[@]}" >SHA256SUMS)
    chmod -R u+w "$out"
    rm -rf "$x"
}

# msi_files MSI CAB OUT SED: unpack a Windows Installer package's files, each
# to the path that the sed script SED makes of its install path. A path that
# the script deletes is left out.
msi_files() {
    local msi="$1" cabs="$2" out="$3" script="$4" x="$WORK/msi" c key path rel
    rm -rf "$x"
    mkdir -p "$x/streams" "$x/cab"
    7z x -y -o"$x/streams" "$msi" >/dev/null
    for c in $cabs; do cabextract -q -d "$x/cab" "$c" 2>/dev/null; done
    python3 -I "$TC/msi.py" "$x/streams" >"$x/files"
    while IFS=$'\t' read -r key _ path; do
        rel="$(sed -nE "$script" <<<"$path")"
        [ -n "$rel" ] || continue
        mkdir -p "$out/$(dirname "$rel")"
        cp "$x/cab/$key" "$out/$rel"
    done <"$x/files"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# Visual C++ 2010 SP1: VC/bin (the x86 compiler), include/ and lib/, with the
# PDB writer (Common7/IDE) and the runtime DLLs (System) in bin/. Not taken:
# the x64 and Itanium tools and libraries, the managed-code headers and
# libraries, the libraries' .pdb files, and the CRT source. The package lacks
# ammintrin.h, which its own intrin.h includes: an empty one takes its place.
build_msvc10() {
    local out="$1" x="$WORK/vc10"
    fetch vc10sp1-KB2519277.exe "$VC10SP1_URL" "$VC10SP1_SHA"
    mkdir -p "$x" "$out"
    7z x -y -o"$x" "$DL/vc10sp1-KB2519277.exe" vc_stdx86.msi vc_stdx86.cab >/dev/null
    msi_files "$x/vc_stdx86.msi" "$x/vc_stdx86.cab" "$out" '
        /\/(cliext|msclr)\//d; /\/lib\/.*(\.pdb|(msvcm|msvcu|ptrustm|ptrustu)[a-z]*\.lib)$/d
        s,^Program Files/Microsoft Visual Studio 10\.0/VC/((bin(/1033)?|lib)/[^/]*)$,\1,p; t
        s,^Program Files/Microsoft Visual Studio 10\.0/VC/(include/.*)$,\1,p; t
        s,^Program Files/Microsoft Visual Studio 10\.0/Common7/IDE/(ms[a-z0-9]*\.(dll|exe))$,bin/\1,p; t
        s,^Win/System/(ms[a-z0-9]*\.dll)$,bin/\1,p'
    [ ! -e "$out/include/ammintrin.h" ] || die "msvc-10.00-40219: ammintrin.h is there after all"
    cat >"$out/include/ammintrin.h" <<'H'
/* toolchain/fetch.sh wrote this file: it is not Microsoft's. The intrin.h of
   KB2519277 includes ammintrin.h (the AMD XOP and FMA4 intrinsics), but the
   package does not have it. This one declares nothing. */
#pragma once
H
    rm -rf "$x"
}

# The Windows SDK 7.1: Include/, Lib/ (x86) and the resource compiler.
build_winsdk71() {
    local out="$1" x="$WORK/winsdk71" d
    fetch winsdk71-GRMSDK_EN_DVD.iso "$WINSDK71_URL" "$WINSDK71_SHA"
    mkdir -p "$x" "$out"
    7z x -y -o"$x" "$DL/winsdk71-GRMSDK_EN_DVD.iso" Setup/WinSDKBuild Setup/WinSDKWin32Tools >/dev/null
    for d in WinSDKBuild WinSDKWin32Tools; do
        msi_files "$x/Setup/$d/${d}_x86.msi" "$(echo "$x/Setup/$d"/cab*.cab)" "$out" '
            s,^Program Files/Microsoft SDKs/Windows/v7\.1/(Include/.*|Lib/[^/]*)$,\1,p; t
            s,^Program Files/Microsoft SDKs/Windows/v7\.1/(Bin/(rc\.exe|rcdll\.dll))$,\1,Ip'
    done
    rm -rf "$x"
}

# The DirectX SDK of June 2010: Include/ and Lib/x86/, as shipped.
build_dxsdkjun10() {
    local out="$1" x="$WORK/dxjun10"
    fetch DXSDK_Jun10.exe "$DXSDKJUN10_URL" "$DXSDKJUN10_SHA"
    mkdir -p "$x" "$out/Lib"
    7z x -y -o"$x" "$DL/DXSDK_Jun10.exe" DXSDK/Include DXSDK/Lib/x86 >/dev/null
    mv "$x/DXSDK/Include" "$out/"
    mv "$x/DXSDK/Lib/x86" "$out/Lib/"
    chmod -R u+w "$out"
    rm -rf "$x"
}

# take_zip ZIP OUT REGEX REPLACEMENT [REGEX REPLACEMENT]...: the files of a zip
# (a .vsix or a .nupkg) whose whole name matches a REGEX, each to the path
# that its REPLACEMENT gives. An empty REPLACEMENT leaves the file out. The
# first REGEX that matches decides.
take_zip() {
    python3 -I - "$@" <<'PY'
import os, re, sys, urllib.parse, zipfile
z, out, rules = zipfile.ZipFile(sys.argv[1]), sys.argv[2], sys.argv[3:]
for n in z.namelist():
    name = urllib.parse.unquote(n)
    for rx, to in zip(rules[::2], rules[1::2]):
        m = re.fullmatch(rx, name, re.I)
        if m:
            break
    else:
        continue
    if not to or name.endswith('/'):
        continue
    dest = os.path.normpath(os.path.join(out, m.expand(to)))
    if not dest.startswith(os.path.normpath(out) + os.sep):
        sys.exit('unsafe path in %s: %s' % (sys.argv[1], n))
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, 'wb') as f:
        f.write(z.read(n))
PY
}

# Visual C++ 2017, x64 tools for x64: bin/, include/ and lib/. Not taken: the
# managed-code headers and libraries, the libraries' .pdb files, and vctip.exe
# with its DLLs, which cl.exe starts to send telemetry.
build_msvc1416() {
    local out="$1" f u s t='Contents/VC/Tools/MSVC/14\.16\.27023'
    mkdir -p "$out"
    while read -r f u s; do
        [ -n "$f" ] || continue
        fetch "$f" "$VS2017_PR/$u" "$s"
        take_zip "$DL/$f" "$out" \
            "$t/include/(cliext|msclr)/.*" '' \
            "$t/lib/x64/(.*\.pdb|(msvcm|msvcu|ptrustm|ptrustu)[a-z]*\.lib)" '' \
            "$t/bin/Hostx64/x64/(vctip\..*|(Microsoft|System|Newtonsoft)\..*)" '' \
            "$t/bin/Hostx64/x64/(.*)" 'bin/\1' \
            "$t/include/(.*)" 'include/\1' \
            "$t/lib/x64/([^/]*)" 'lib/\1'
    done <<<"$VS2017_PKGS"
}

# The Windows SDK 10.0.19041: Include/{shared,um,ucrt}, Lib/{um,ucrt} (x64) and
# the resource compiler. Not taken: WinRT.
build_winsdk10() {
    local out="$1" p=microsoft.windows.sdk.cpp v=10.0.19041.5
    mkdir -p "$out"
    fetch "$p.$v.nupkg" "$WINSDK10_URL/$p/$v/$p.$v.nupkg" "$WINSDK10_SHA"
    fetch "$p.x64.$v.nupkg" "$WINSDK10_URL/$p.x64/$v/$p.x64.$v.nupkg" "$WINSDK10X64_SHA"
    take_zip "$DL/$p.$v.nupkg" "$out" \
        'c/Include/10\.0\.19041\.0/((shared|um|ucrt)/.*)' 'Include/\1' \
        'c/bin/10\.0\.19041\.0/x64/(rc\.exe|rcdll\.dll)' 'bin/\1'
    take_zip "$DL/$p.x64.$v.nupkg" "$out" 'c/(um|ucrt)/x64/(.*\.lib)' 'Lib/\1/\2'
}

build() {
    local name="$1" dest="$TC/$1" tmp="$WORK/out-$1" got
    if [ -e "$dest" ]; then
        got=$(tree_sha "$dest")
        if [ "$got" = "${TREE_SHA[$name]}" ]; then
            echo "== $name: present and verified"
            return
        fi
        [ "$FORCE" = 1 ] || die "$name exists but does not match (rerun with --force to rebuild it)"
    fi
    echo "== $name"
    rm -rf "$tmp"
    case "$name" in
        msvc-4.00-5270) build_vc4 "$tmp" vc40.iso "$VC40_URL" "$VC40_SHA" MSVCRT40.DLL ;;
        msvc-4.10-6038) build_vc4 "$tmp" vc41-msdn9607d2.iso "$VC41_URL" "$VC41_SHA" MSVCRT40.DLL ;;
        msvc-4.20-6166) build_vc4 "$tmp" vc42-ee1.iso "$VC42_URL" "$VC42_SHA" MSVCRT40.DLL MSVCRT.DLL ;;
        msvc-5.00-7022) build_500cd "$tmp" ;;
        msvc-5.00-7153) build_500sp2 "$tmp" ;;
        msvc-5.00-7303) build_500 "$tmp" ;;
        msvc-7.00-9466) build_7009466 "$tmp" ;;
        msvc-7.10-3077) build_7103077 "$tmp" ;;
        msvc-6.00-9782) build_9782 "$tmp" ;;
        msvc-6.00-8168) build_8168 "$tmp" ;;
        msvc-6.00-8447) build_8447 "$tmp" ;;
        msvc-6.00-8799) build_8799 "$tmp" ;;
        msvc-6.00-8966) build_8966 "$tmp" ;;
        msvc-6.00-9044) build_9044 "$tmp" ;;
        msvc-6.00-8168-c1xx7307) build_8168c1xx "$tmp" ;;
        dxsdk-6.0)      build_dxsdk60 "$tmp" ;;
        dxsdk-8.0)      build_dxsdk80 "$tmp" ;;
        dxsdk-8.1)      build_dxsdk81 "$tmp" ;;
        dxsdk-9.0)      build_dxsdk90 "$tmp" ;;
        icl-2.4)        build_icl24 "$tmp" ;;
        icl-3.0)        build_icl30 "$tmp" ;;
        icl-4.0)        build_icl4 "$tmp" ;;
        icl-4.5)        build_icl45 "$tmp" ;;
        icl-5.0.1)      build_icl5 "$tmp" ;;
        icl-6.0.078)    build_icl6 "$tmp" ;;
        icl-8.0.046)    build_icl8 "$tmp" ;;
        icl-9.0.022)    build_icl9 "$tmp" ;;
        directmusic-5.3.1.904) build_directmusic "$tmp" ;;
        maxsdk-3.0)     build_maxsdk30 "$tmp" ;;
        maxsdk-4.0)     build_maxsdk40 "$tmp" ;;
        maxsdk-5.1)     build_maxsdk51 "$tmp" ;;
        maya-1.0-devkit) build_mayadevkit "$tmp" maya_1.0.iso "$MAYA10_URL" "$MAYA10_SHA" DATA1.CAB ;;
        maya-3.0-devkit) build_mayadevkit "$tmp" maya30.iso "$MAYA30_URL" "$MAYA30_SHA" MAYA ;;
        maya-4.0-devkit) build_mayadevkit "$tmp" maya40.iso "$MAYA40_URL" "$MAYA40_SHA" "" ;;
        msvc-10.00-40219) build_msvc10 "$tmp" ;;
        msvc-14.16-27054) build_msvc1416 "$tmp" ;;
        winsdk-7.1)     build_winsdk71 "$tmp" ;;
        winsdk-10.0.19041) build_winsdk10 "$tmp" ;;
        dxsdk-2010-06)  build_dxsdkjun10 "$tmp" ;;
    esac
    got=$(tree_sha "$tmp")
    [ "$got" = "${TREE_SHA[$name]}" ] \
        || die "$name: the assembled tree does not match (digest $got); left in ${tmp#$TC/}"
    rm -rf "$dest"
    mv "$tmp" "$dest"
    echo "   verified $name ($(du -sh "$dest" | cut -f1))"
}

targets=()
for a in "$@"; do
    case "$a" in
        --force) FORCE=1 ;;
        -h|--help) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        msvc-4.00-5270|msvc-4.10-6038|msvc-4.20-6166|msvc-5.00-7022|msvc-5.00-7153|msvc-5.00-7303|msvc-7.00-9466|msvc-7.10-3077|msvc-6.00-9782|msvc-6.00-8168|msvc-6.00-8447|msvc-6.00-8799|msvc-6.00-8966|msvc-6.00-9044|msvc-6.00-8168-c1xx7307|dxsdk-6.0|dxsdk-8.0|dxsdk-8.1|dxsdk-9.0|icl-2.4|icl-3.0|icl-4.0|icl-4.5|icl-5.0.1|icl-6.0.078|icl-8.0.046|icl-9.0.022|directmusic-5.3.1.904|maxsdk-3.0|maxsdk-4.0|maxsdk-5.1|maya-1.0-devkit|maya-3.0-devkit|maya-4.0-devkit|msvc-10.00-40219|msvc-14.16-27054|winsdk-7.1|winsdk-10.0.19041|dxsdk-2010-06)
            targets+=("$a") ;;
        *) die "unknown argument: $a (try --help)" ;;
    esac
done
[ ${#targets[@]} -gt 0 ] || targets=("${ALL[@]}")

need="curl sha256sum python3"
for t in "${targets[@]}"; do need="$need ${NEEDS[$t]}"; done
for tool in $need; do
    command -v "$tool" >/dev/null || die "$tool is required (make toolchain runs this in the build container, which has it)"
done
mkdir -p "$WORK"
for t in "${targets[@]}"; do build "$t"; done
rmdir "$WORK" 2>/dev/null || true
echo "== toolchain ready"
