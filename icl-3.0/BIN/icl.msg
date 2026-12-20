                      Intel C/C++ Compiler Help
                      =========================
Contents
--------
  Notes
  Performance Options
  Intel-added Performance Options
  Miscellaneous Options
  Intel-added Miscellaneous Options

Notes
-----
1. Most CL options are supported; a warning is printed for unsupported options.
   The precise behavior of performance options does not always match CL.
2. Intel-specific options may be placed in your icl.cfg file.
3. Consult the Online User's Guide for the complete list of user options;
   this file lists a useful subset of the supported options.  You can also
   type "CL /?" to see a list of Microsoft compiler options, most of which are
   supported by the Intel C/C++ Compiler.

(*) indicates Intel-added options.

Performance Options
-------------------
/O1    optimize for maximum speed, but disable some optimizations which
       increase code size for a small speed benefit: /Gfsy /Ob1gysi-
/O2    optimize for maximum speed (DEFAULT):         /Gfsy /Ob1gyti
/Ob<n> control inline expansion:
  n=0  disables inlining
  n=1  inline functions declared with __inline, and perform C++ inlining
  n=2  inline any function, at the compiler's discretion (same as /Qip)
/Od    disable optimizations; useful for selective optimizations (i.e. /Od /Og)
/Og    enable global optimizations
/Oi[-] enable/disable inline expansion of intrinsic functions
/Op[-] enable/disable better floating-point precision
/Os    enable speed optimizations, but disable some optimizations which
       increase code size for small speed benefit (overrides /Ot)
/Ot    enable speed optimizations (overrides /Os)
/Ox    enable maximum optimizations: /Gs /Ob1gyti (same as /O2 without /Gfy)
/Oy[-] enable/disable using EBP as general purpose register (no frame pointer)

/G3    target optimizations to Intel x86 processors		
/G4    target optimizations to Intel i486(TM) processor	
/G5    target optimizations to Pentium(R) processor  
/G6    target optimizations to Pentium(R) Pro and Pentium(R) II processor(*)
/GB    target optimizations to Intel x86 processors         
/GR[-] control C++ RTTI
/GX[-] control C++ exception handling
/Ge    enable stack checks for all functions
/Gs[n] disable stack checks for functions with less than n bytes of locals
/Gh    enable calls to __penter function in each function prolog
/Gf    enable string pooling optimization
/GF    enable read-only string pooling optimization
/Gy    separate functions for the linker (COMDAT)
/Gd    make __cdecl the default calling convention
/Gr    make __fastcall the default calling convention
/Gz    make __stdcall the default calling convention

Intel-added Performance Options (/Q*)
-------------------------------------
/Qip   enable/disable interprocedural optimizations (same as /Ob2)
/Qipo  enable optimization across files (produces .il files)
/Qmem  enable memory optimizations

/Qprof_dir <dir> specify directory for profiling output files (*.dyn and *.dpi)
/Qprof_gen[x] instrument program for profiling; with the x qualifier, extra
	      information is gathered for use with the PROFORDER tool
/Qprof_use  enable use of profiling information during optimization
/Qpc32      set internal FPU precision to 24 bit significand
/Qpc64      set internal FPU precision to 53 bit significand (DEFAULT)
/Qpc80      set internal FPU precision to 64 bit significand
/Qprec      improve floating-point precision (speed impact is less than /Op)
/Qprec_div  improve precision of floating-point divides (some speed impact)
/Qrcd       disable FPU rounding control changes in float-to-int conversions
/Qrct       set internal FPU rounding control to truncate
/Qxi        enable generation of Pentium Pro instructions

Miscellaneous Options
---------------------
/?         (or /help) print this help message
/c         compile to object (.OBJ) only, do not link
/S         compile to assembly (.ASM) only, do not link (*)
/link      specify that all following options are for the linker
/Fa[file]  name assembly file (or directory for multiple files; i.e. /FaMYDIR\)
/Fo[file]  name object file (or directory for multiple files; i.e. /FoMYDIR2\)
/Fe<file>  name executable file or directory
/Fm[file]  name map file or directory
/Tc<file>  compile file as C source
/Tp<file>  compile file as C++ source
/TC        compile all source or unrecognized file types as C source files
/TP        compile all source or unrecognized file types as C++ source files
/w         disable all warnings
/Zi or /Z7 produce symbolic debug information
/QIfdiv[-] enable/disable the patch for the Pentium FDIV erratum

Intel-added Miscellaneous Options
---------------------------------
/QH           print include file order; don't compile
/QM	      generate makefile include dependencies; don't compile
/Qnobss_init  disable placement of zero-initialized variables in BSS (use DATA)
/Qscope_alloc allocate only the maximum stack space needed for any nested scope
/Quse_asm     produce objects through MASM
/Qvc4         enable Visual C++ 4.x compatibility (DEFAULT)
/Qvc5         enable Visual C++ 5.0 compatibility
/Qvc6         enable Visual C++ 6.0 compatibility
/Qwn<n>       print a maximum of n errors
/Qwd<L1>[,<L2>,...] disable diagnostics L1 through LN
/Qwe<L1>[,<L2>,...] change severity of diagnostics L1 through LN to error
/Qww<L1>[,<L2>,...] change severity of diagnostics L1 through LN to warning
/Qwr<L1>[,<L2>,...] change severity of diagnostics L1 through LN to remark

