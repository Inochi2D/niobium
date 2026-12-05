/**
    Niobium Command Queues
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.queue;
import niobium.surface;
import niobium.device;
import niobium.cmd;

/**
    Information needed to create a command queue.
*/
struct NioCommandQueueDescriptor {
    
    /**
        The maximum amount of command buffers that can be "alive"
        at a time.
    */
    uint maxCommandBuffers = 64;
}

/**
    Represents an individual queue for command submission on the device.
*/
interface NioCommandQueue : NioDeviceObject {
public:
@nogc:

    /**
        The maximum amount of active command buffers you can
        have.
    */
    @property uint maxCommandBuffers();

    /**
        Fetches a command buffer from the queue, the amount of
        command buffers is limited by the command buffer count
        provided during queue initialization.

        If there's no available command buffers in the queue this
        function will block until a command buffer becomes available.

        See_Also:
            $(D maxCommandBuffers)
    */
    NioCommandBuffer fetch();

    /**
        Reserves space in the command queue for the given
        buffer.
        
        Params:
            buffer = The buffer to enqueue.
    */
    void enqueue(NioCommandBuffer buffer);

    /**
        Reserves space in the command queue for the given
        buffer.

        Params:
            buffers = The buffers to enqueue.
    */
    void enqueue(NioCommandBuffer[] buffers);

    /**
        Commits a single command buffer onto the queue.
        
        Params:
            buffer = The buffer to commit.
    */
    void commit(NioCommandBuffer buffer);

    /**
        Commits a slice of command buffers into the queue.

        Params:
            buffers = The buffers to commit.
    */
    void commit(NioCommandBuffer[] buffers);
}