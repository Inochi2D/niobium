/**
    Niobium Driver Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.vk.driver;
import niobium.vk.device;
import niobium.driver;
import nulib;
import numem;

class VkDriver : NuObject, NioDriver {
private:
@nogc:
    vector!NioVkDevice devices_;

public:

    /**
        Name of the driver.
    */
    @property string name() nothrow pure => "Vulkan";

    /**
        Gets the devices associated with the given driver.
    */
    NioDevice[] getDevices() nothrow pure => devices_[];

    /**
        Gets shader compilers associated with the given driver.
    */
    NioCompilerFactory[] getCompilers() nothrow pure => null;

}