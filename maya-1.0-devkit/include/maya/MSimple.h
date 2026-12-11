#pragma once
#ifndef _MSimple
#define _MSimple
//
// *****************************************************************************
//
// Copyright (C) 1997 Alias|Wavefront Inc.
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
// CLASS:    MSimple
//
// *****************************************************************************
//
// CLASS DESCRIPTION (MSimple)
//
//	Code to simplify plugin creation.  Use this macro in a command plugin as
//		DeclareSingle( name )
//	where name is both the name of the command that will be created, and a
//	pointer to a function that implements the doIt function of the command.
//
// *****************************************************************************

#if defined __cplusplus

// *****************************************************************************

// INCLUDED HEADER FILES

#include <stdlib.h>
#ifndef _WIN32
#include <libgen.h>
#include <strings.h>
#endif
#include <maya/MString.h>
#include <maya/MArgList.h>
#include <maya/MFnPlugin.h>
#include <maya/MPxCommand.h>
#include <maya/MObject.h>

#define DeclareSingle( _fnptr )									\
class _DoItCmd : public MPxCommand {							\
public:															\
	_DoItCmd() {};												\
	virtual MStatus doIt ( const MArgList& args );				\
	static void* creator();										\
};																\
void* _DoItCmd::creator()										\
{																\
	return new _DoItCmd;										\
}																\
MStatus _DoItCmd::doIt( const MArgList& args )					\
{																\
	return _fnptr(args);										\
}																\
extern "C" MStatus initializePlugin( MObject _obj )				\
{																\
	MFnPlugin _plugin( _obj );									\
	return _plugin.registerCommand( #_fnptr,                    \
	                                _DoItCmd::creator );	    \
}																\
extern "C" MStatus uninitializePlugin( MObject _obj )			\
{																\
	MFnPlugin plugin( _obj );									\
	MStatus stat = plugin.deregisterCommand( #_fnptr );			\
	return stat;												\
}

#endif /* __cplusplus */
#endif /* _MSimple */
