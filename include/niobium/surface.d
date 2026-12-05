/**
    Niobium Surface Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.surface;
import niobium.pixelformat;
import niobium.texture;
import niobium.device;
import niobium.queue;
import niobium.types;
import niobium : RefCounted;

/**
    Presentation modes for a surface.
*/
enum NioPresentMode : uint {

    /**
        Frames are presented as soon as they are able, may result
        in screen tearing.
    */
    immediate,
    
    /**
        Frames are presented from a queue during vertial blanking, 
        if frames in flight fill up the queue the application blocks
        until the queue is free again.
    */
    vsync,

    /**
        Frames are presented in a triple buffered queue, with
        waiting images being overwritten if the queue is full.
    */
    mailbox
}

/**
    Represents a surface, whether it be a window, a full screen framebuffer,
    or something else.

    Note:
        You can only change the settings of the surface *after* you've selected
        a device to render to the surface with.
*/
interface NioSurface : RefCounted {
public:
@nogc:

    /**
        The device the surface is attached to.
    */
    @property NioDevice device();
    @property void device(NioDevice);

    /**
        Size of the surface.
    */
    @property NioExtent2D size();
    @property void size(NioExtent2D);

    /**
        Whether to enable transparent composition for the surface.
        
        Note:
            This only applies to platforms where the app controls
            composition mode, some platforms may let you request
            transparent composition elsewhere.
    */
    @property bool transparent();
    @property void transparent(bool);

    /**
        Format of the surface.
    */
    @property NioPixelFormat format();
    @property void format(NioPixelFormat);

    /**
        The amount of frames that can be in-flight.
    */
    @property uint framesInFlight();
    @property void framesInFlight(uint);

    /**
        Presentation mode for the surface
    */
    @property NioPresentMode presentMode();
    @property void presentMode(NioPresentMode);

    /**
        Whether the surface is ready for use.
    */
    @property bool isReady();
    
    /**
        Gets whether the surface supports the given pixel
        format.

        Params:
            format = The pixel format to query.
        
        Returns:
            $(D true) if the surface supports the given format,
            $(D false) otherwise.
    */
    bool supports(NioPixelFormat format);

    /**
        Acquires the next drawable from the surface.

        Returns:
            $(D NioDrawable) representing the next available
            drawable surface, or $(D null).
    */
    NioDrawable next();
}

/**
    A lightweight strongly typed object referring to textures
    obtained from a surface's internal swapchain.
*/
interface NioDrawable : RefCounted {
public:
@nogc:

    /**
        The queue which has claimed this drawable by using it.

        Note:
            This can only be set once, and should be set by
            the Niobium implementation for you. It is invalid
            to submit a present to a queue that hasn't claimed
            the drawable.
    */
    @property NioCommandQueue queue();
    @property void queue(NioCommandQueue value);

    /**
        The surface that this drawable belongs to.
    */
    @property NioSurface surface();

    /**
        The texture view of this drawable.
    */
    @property NioTexture texture();
}