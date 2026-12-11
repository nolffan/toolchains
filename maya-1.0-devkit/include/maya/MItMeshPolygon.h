#pragma once
#ifndef _MItMeshPolygon
#define _MItMeshPolygon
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
// CLASS:    MItMeshPolygon
//
// *****************************************************************************
//
// CLASS DESCRIPTION (MItMeshPolygon)
//
//	This class is the iterator for polygonal surfaces.
//
//	The iterator functions in two modes depending on whether a component
//	is specified. When a component is not given or is NULL the iteration
//	will be over all polygons for the surface.  When a component is given
//	this iterator will iterate over the polygons specified in the component.
//	When iterating over components a DAG path to the surface must also be
//	supplied.
//
// *****************************************************************************

#if defined __cplusplus

// *****************************************************************************

// INCLUDED HEADER FILES

#include <maya/MFnDagNode.h>
#include <maya/MObject.h>
#include <maya/MVector.h>
#include <maya/MPoint.h>

// *****************************************************************************

// DECLARATIONS

class MPointArray;
class MDoubleArray;
class MIntArray;

// *****************************************************************************

// CLASS DECLARATION (MItMeshPolygon)

/// Polygon iterator
/**
  Iterate over polygonal surfaces
*/
#ifdef _WIN32
#pragma warning(disable: 4522)
#endif // _WIN32

class OPENMAYA_EXPORT MItMeshPolygon
{
public:
	///
    MItMeshPolygon( MObject & polyObject, MStatus * ReturnStatus = NULL );
    ///
    MItMeshPolygon( const MDagPath &polyObject,
					MObject & component = MObject::kNullObj,
					MStatus * ReturnStatus = NULL );
	///
	virtual ~MItMeshPolygon();
    ///
    bool        isDone( MStatus * ReturnStatus = NULL );
    ///
    MStatus     next();
    ///
    MStatus     reset();
    ///
    MStatus     reset( MObject & polyObject );
    ///
    MStatus     reset( const MDagPath &polyObject,
						MObject & component = MObject::kNullObj );
    ///
    long        count( MStatus * ReturnStatus = NULL );
	///
	long        polygonVertexCount( MStatus * ReturnStatus = NULL );
    ///
    MPoint      center( MSpace::Space space = MSpace::kObject,
						MStatus * ReturnStatus = NULL );
    ///
    MPoint      point( int index, MSpace::Space space = MSpace::kObject,
						MStatus * ReturnStatus = NULL );
    ///
    MStatus     setPoint( const MPoint & point, unsigned int index,
						MSpace::Space space = MSpace::kObject );
    ///
    int         index( MStatus * ReturnStatus = NULL );
    ///
    int         vertexIndex( int index, MStatus * ReturnStatus = NULL );
    ///
    int         normalIndex( int vertex, MStatus * ReturnStatus = NULL );

    ///
    MStatus     getUVIndex( int vertex, int & index );
    ///
    MStatus     getUVIndex( int vertex, int & index, float & u, float & v );

	///
	MObject		polygon( MStatus * ReturnStatus = NULL );
    ///
    MStatus     getNormal( MVector & normal,
							MSpace::Space space = MSpace::kObject );
    ///
    MStatus     getNormal( unsigned int index, MVector & normal,
							MSpace::Space space = MSpace::kObject );
    ///
    MStatus     updateSurface();

protected:
// No protected members

private:

    static const char*  className();
    void     *       f_it;
    MPtrBase *       f_shape;
    void 	 *       f_path;
    void 	 *       f_geom;
	void     *       fElements;
	long             fCurrentElement;
	long             fMaxElements;
};

#ifdef _WIN32
#pragma warning(default: 4522)
#endif // _WIN32

// *****************************************************************************
#endif /* __cplusplus */
#endif /* _MItMeshPolygon */
