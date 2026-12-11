/**
    Niobium Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium;

public import niobium.result;
public import niobium.driver;
public import niobium.buffer;
public import niobium.cmd;
public import niobium.compiler;
public import niobium.depthstencil;
public import niobium.device;
public import niobium.heap;
public import niobium.pipeline;
public import niobium.pixelformat;
public import niobium.queue;
public import niobium.resource;
public import niobium.sampler;
public import niobium.shader;
public import niobium.surface;
public import niobium.sync;
public import niobium.texture;
public import niobium.types;
public import niobium.vertexformat;

/**
    Interface for all reference counted types.
*/
interface RefCounted {
public:
@nogc:
    
    /**
        Retains a reference to a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.
    */
    RefCounted retain();

    /**
        Releases a reference from a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.

        Returns:
            The class instance release was called on, $(D null) if
            the class was freed.
    */
    RefCounted release();
}
