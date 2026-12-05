/**
    Niobium Buffers
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.buffer;
import niobium.resource;
import niobium.device;

/**
    The type of value stored in an index buffer.
*/
enum NioIndexType : uint {

    /**
        Indices are 16-bit unsigned integers.
    */
    u16 = 0x00000000U,

    /**
        Indices are 32-bit unsigned integers.
    */
    u32 = 0x00000001U
}

/**
    Usage flags of a buffer.
*/
enum NioBufferUsage : uint {

    /**
        No usage flags is set.
    */
    none                    = 0x00000000U,

    /**
        Buffer may be used as the source for transfer operations.
    */
    transfer                = 0x00000001,
    
    /**
        Buffer may be used as a uniform block.
    */
    uniformBuffer           = 0x00000002,
    
    /**
        Buffer may be used as a storage buffer.
    */
    storageBuffer           = 0x00000004,
    
    /**
        Buffer may be used as a index buffer.
    */
    indexBuffer             = 0x00000008,
    
    /**
        Buffer may be used as a vertex buffer.
    */
    vertexBuffer            = 0x00000010,
    
    /**
        Buffer may be used as a source for video decoding.
    */
    videoDecode             = 0x01000000,
    
    /**
        Buffer may be used as a source for video encoding.
    */
    videoEncode             = 0x02000000,
}

/**
    Used to construct a $(D NioBuffer) from a device,
    the descriptor is used to describe the buffer.
*/
struct NioBufferDescriptor {

    /**
        How the buffer will be used.
    */
    NioBufferUsage usage;

    /**
        Storage mode of the buffer.
    */
    NioStorageMode storage;

    /**
        Size of the buffer in bytes.
    */
    uint size;
}

/**
    A buffer of data.
*/
interface NioBuffer : NioResource {
public:
@nogc:

    /**
        The usage flags of the buffer.
    */
    @property NioBufferUsage usage();
    
    /**
        Maps the buffer, increasing the internal mapping
        reference count.

        Returns:
            The mapped buffer.
    */
    void[] map();

    
    /**
        Unmaps the buffer, decreasing the internal mapping
        reference count.
    */
    void unmap();

    /**
        Uploads data to the buffer.
        
        Note:
            Depending on the implementation this may be done during 
            the next frame in an internal staging buffer.

        Params:
            data =      The data to upload.
            offset =    Offset into the buffer to upload the data.
    
        Returns:
            The calling buffer, allowing chaining.
    */
    NioBuffer upload(void[] data, size_t offset);

    /**
        Downloads data from a buffer.
        
        Params:
            offset =    Offset into the buffer to download from.
            length =    Length of data to download, in bytes.
        
        Returns:
            A nogc slice of data on success,
            $(D null) otherwise.
    */
    void[] download(size_t offset, size_t length);
}