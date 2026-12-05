/**
    Niobium Resources
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.resource;
import niobium.device;

/**
    Storage mode for the resource
*/
enum NioStorageMode : uint {
    
    /**
        The resource is shared between CPU and GPU.
    */
    sharedStorage   = 0x01,

    /**
        The resource is stored seperated on the CPU and GPU,
        changes must be synchronized between them.
    */
    managedStorage  = 0x02,

    /**
        The resource is stored on the GPU and can't be
        directly interacted with from the CPU.
    */
    privateStorage  = 0x03
}

/**
    Base class of all high level resources.
*/
interface NioResource : NioDeviceObject {
public:
@nogc:

    /**
        Native backend handle of the resource
    */
    @property void* handle();

    /**
        Storage mode of the resource.
    */
    @property NioStorageMode storageMode();

    /**
        Size of the resource in bytes.
    */
    @property uint size();
}