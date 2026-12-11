/**
    Niobium Refcounting Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.rc;
import niobium : RefCounted;
import numem : NuRefCounted;

/**
	Implements the ref-counting base interface.
*/
class NioVkRefCounted : NuRefCounted, RefCounted {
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
    RefCounted retain() => cast(RefCounted)NuRefCounted.retain();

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
    RefCounted release() => cast(RefCounted)NuRefCounted.release();
}