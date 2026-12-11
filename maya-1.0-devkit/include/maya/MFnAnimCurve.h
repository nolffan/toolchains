#pragma once
#ifndef _MFnAnimCurve
#define _MFnAnimCurve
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
// CLASS:    MFnAnimCurve
//
// *****************************************************************************
//
// CLASS DESCRIPTION (MFnAnimCurve)
//
//	In Maya Animation Curves (AnimCurves) are implemented as Dependency Graph
//	(DG) Nodes.  Each Node has multiple ordered and indexed keyframes.
//
//	The AnimCurve Function Set provides methods for creating, querying and
//	editing AnimCurve Nodes and the keyframes which are internal to the Nodes.
//
// *****************************************************************************

#if defined __cplusplus

// *****************************************************************************

// INCLUDED HEADER FILES

#include <maya/MFnDependencyNode.h>
#include <maya/MTime.h>

// *****************************************************************************

// DECLARATIONS

class MAnimCurveChange;
class MPlug;
class MDGModifier;

// *****************************************************************************

// CLASS DECLARATION (MFnAnimCurve)

///  Anim Curve Function Set
/**

Create, query and edit Anim Curve Nodes and the keyframes internal to
the Nodes.

Create a Anim Curve Node and attach its output to any animatible
attribute on another Node.

Evaluate a curve at a partciular time.

Determine  the number of keyframes held by a Node.

Determine the time and value of individual keyframes, as well as the
x,y values and type of the tangent to the curve entering (in tangent)
and leaving (out tangent) the keyframe.

Find the index of the keyframe at, or closest to a particular time.

Set the time and value of individual keyframes, as well as the type of
the tangent to the curve entering (in tangent) and leaving (out
tangent) the keyframe.

Add and remove keyframes from the Node.

*/
#ifdef _WIN32
#pragma warning(disable: 4522)
#endif // _WIN32

class OPENMAYA_EXPORT MFnAnimCurve : public MFnDependencyNode 
{
	declareMFn(MFnAnimCurve, MFnDependencyNode);

public:
    ///
	enum TangentType {
        ///
		kTangentGlobal = 0,
        ///
		kTangentFixed,
        ///
		kTangentLinear,
        ///
		kTangentFlat,
        ///
		kTangentSmooth,
        ///
		kTangentStep,
        ///
		kTangentSlow,
        ///
		kTangentFast,
        ///
		kTangentClamped
    };
    ///
	MObject     create( const MObject & dependencyNode,
						const MObject & attribute,
						MDGModifier * modifier = NULL,
						MStatus * ReturnStatus = NULL );
    ///
	MObject     create( MPlug & plug,
						MDGModifier * modifier = NULL,
						MStatus * ReturnStatus = NULL );

    ///
	double      evaluate( const MTime &atTime,
						  MStatus * ReturnStatus = NULL ) const;
    ///
	unsigned    numKeyframes( MStatus * ReturnStatus = NULL ) const;
    ///
	MStatus     remove( unsigned index, MAnimCurveChange * change = NULL );
    ///
	MStatus     addKeyframe( MTime time, double value, 
							 MAnimCurveChange * change = NULL );
    ///
	MStatus     addKeyframe( MTime time, double value, TangentType tangetInType,
							 TangentType tangetOutType, 
							 MAnimCurveChange * change = NULL );

    ///
	bool        find( MTime time, unsigned &index, 
					         MStatus * ReturnStatus = NULL ) const;
    ///
	unsigned    findClosest( MTime time, MStatus * ReturnStatus = NULL ) const;
    ///
	MTime       time( unsigned index, MStatus * ReturnStatus = NULL ) const;
    ///
	double      value( unsigned index, MStatus * ReturnStatus = NULL ) const;
    ///
	MStatus     setValue( unsigned index, double value );
    ///
	MStatus     setTime( unsigned index, MTime time );
    ///
	TangentType inTangentType( unsigned index,
							   MStatus * ReturnStatus = NULL ) const;
    ///
	TangentType outTangentType( unsigned index, 
								MStatus * ReturnStatus = NULL ) const;
    ///
	MStatus     setInTangentType( unsigned index, TangentType tangentType );
    ///
	MStatus     setOutTangentType( unsigned index, TangentType tangentType );
    ///
	MStatus     getTangentOut( unsigned index, float &x, float &y ) const;
    ///
	MStatus     getTangentIn( unsigned index, float &x, float &y ) const;
	///
	bool		tangentsLocked( unsigned index,
								MStatus * ReturnStatus = NULL ) const;
	///
	MStatus		setTangentsLocked(unsigned index, bool locked);

protected:
// No protected members

private:
// No private members

// *****************************************************************************
};

#ifdef _WIN32
#pragma warning(default: 4522)
#endif // _WIN32

#endif /* __cplusplus */
#endif /* _MFnAnimCurve */
