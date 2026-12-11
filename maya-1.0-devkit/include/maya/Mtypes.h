
#pragma once
#ifndef _MTypes
#define _MTypes
//
// *****************************************************************************
//
// Copyright (C) 1997-1998 Alias|Wavefront Inc.
//
// These coded instructions, statements and computer programs contain
// unpublished information proprietary to Alias|Wavefront Inc. and are 
// protected by Canadian and US federal copyright laws. They may not be 
// disclosed to third parties or copied or duplicated, in whole or in part, 
// without prior written consent of Alias|Wavefront Inc.
//
// Unpublished-rights reserved under the Copyright Laws of the United States.
//
// *****************************************************************************
//
// FILE:    MTypes.h
//
// *****************************************************************************
//
// DESCRIPTION (MTypes)
//
//		This file contains the definitions for NULL, numeric array types, type 
//		bool, and constants true and false
//
// *****************************************************************************

#if defined __cplusplus

// *****************************************************************************

class MStatus;

// *****************************************************************************

// DECLARATIONS

// *****************************************************************************

// Define a CPP variable that reflects the current Maya API version.
// This variable is designed to be an integer so that one can do
// CPP arithmetic and comparisons on it.  The digits in the number
// are derived by taking the Maya version number and deleting the '.'
// characters.  Thus, for example
//   Maya 1.0.1  would be 101
//   Maya 1.1    would be 110
//   Maya 2.0    would be 200
//   etc.
//
// since this variable did not exist in the Maya 1.0 API, it will
// default to zero in that release.  Thus a construct such as
//
//    #if MAYA_API_VERSION > 100
//
// will be true in all post 1.0 versions of the API.
// 
#define MAYA_API_VERSION 101
 
// PDB--These are being added here for use by external plug-in
// writers.  This way, they won't have to include HAWExport.h
// or other include files in their plug-in code.

#ifdef _WIN32

#ifndef FND_EXPORT
#define FND_EXPORT _declspec( dllimport ) 
#endif // FND_EXPORT

#ifndef OPENMAYA_EXPORT
#define OPENMAYA_EXPORT _declspec( dllimport )
#endif // OPENMAYA_EXPORT

#if defined(NT_PLUGIN) || defined(NT_APP)
#define STRICT
#define _BOOL

#include "windows.h"

#ifndef NT_APP
#define EXPORT _declspec(dllexport)
extern HINSTANCE MhInstPlugin;
#endif

#ifdef __cplusplus
extern "C" {
#endif

//from /usr/include/math.h
FND_EXPORT extern double	drand48(void);
FND_EXPORT extern double	erand48(unsigned short [3]);
FND_EXPORT extern long	lrand48(void);
FND_EXPORT extern long	nrand48(unsigned short [3]);
FND_EXPORT extern long	mrand48(void);
FND_EXPORT extern long	jrand48(unsigned short [3]);
FND_EXPORT extern void	srand48(long);
FND_EXPORT extern unsigned short * seed48(unsigned short int [3]);
FND_EXPORT extern void	lcong48(unsigned short int [7]);
FND_EXPORT extern long random(void);
FND_EXPORT extern int srandom( unsigned x );

#ifdef __cplusplus
}
#endif

#define uint UINT
#define ulong ULONG
#define strcasecmp stricmp

#define	M_PI		3.14159265358979323846	/* pi */

#define		fsqrt(x)	(float)sqrt((double)(x))
#define		fsin(x)		(float)sin((double)(x))
#define		fcos(x)		(float)cos((double)(x))
#define		ftan(x)		(float)tan((double)(x))
#define		ffloor(x)	(float)floor((double)(x))
#define		fatan2(y,x)	(float)atan2((double)(y),(double)(x))
#define		fatan(x)	(float)atan((double)(x))
#define		flog(x)		(float)log((double)(x))
#define		fexp(x)		(float)exp((double)(x))
#define		fexpm1(x)	(float)(expm1(x))
#define		isnan		_isnan
#define		isnanf		_isnan
#define		ftrunc(d)	((float)trunc(d))
#define		facos(d)	((float)acos((double)d))
#endif // NT_PLUGIN

#else // !_WIN32

#ifndef FND_EXPORT 
#define FND_EXPORT 
#define EXPORT
#endif // FND_EXPORT 

#ifndef OPENMAYA_EXPORT 
#define OPENMAYA_EXPORT 
#endif // OPENMAYA_EXPORT 

#endif // _WIN32 


#ifndef NULL
#	define NULL	0L
#endif 

#ifndef _BOOL
typedef unsigned char bool;
#if !defined(true) && !defined(false)
#ifndef TRUE_AND_FALSE_DEFINED
#define TRUE_AND_FALSE_DEFINED
	enum {false,true};
#endif // TRUE_AND_FALSE_DEFINED
#endif // true and false

#endif // _BOOL

typedef signed short short2[2];
typedef signed short short3[3];
typedef signed long  long2[2];
typedef signed long  long3[3];
typedef float        float2[2];
typedef float        float3[3];
typedef double       double2[2];
typedef double       double3[3];

typedef void *   (*MCreatorFunction)(); 
typedef MStatus  (*MInitializeFunction)();

/// Space transformation identifiers
/**
 MSpace encompasses all of the types of transformation possible
*/
class MSpace {
public:
	//
	enum Space {
		///
		kInvalid = 0,
        ///
	 	kTransform = 1,    				//	Transform matrix (relative) space
        ///
 		kPreTransform = 2,				//	Pre-transform matrix (geometry)
        ///
 		kPostTransform = 3,  			//	Post-transform matrix (world) space
        ///
 		kWorld = 4,						//	transform in world space
        ///
 		kObject = kPreTransform,		//	Same as pre-transform space
        ///
		kLast = 5
	};
};

// *****************************************************************************
#endif /* __cplusplus */
#endif /* _MTypes */
