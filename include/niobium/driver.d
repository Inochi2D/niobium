/**
    Niobium Driver Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.driver;
import niobium.device;
import niobium.compiler;
import niobium.result;

/**
	A niobium driver.
*/
interface NioDriver {
public:
@nogc:

    /**
        Gets the drivers registered.

        Returns:
            An array owned by niobium containing all
            of the drivers loaded by the API.
    */
    pragma(mangle, "nio_get_drivers")
    extern(C) extern final static @property NioDriver[] drivers();

	/**
		Name of the driver.
	*/
	@property string name() nothrow pure;

	/**
		Gets the devices associated with the given driver.
	*/
	NioDevice[] getDevices() nothrow pure;

	/**
		Gets shader compilers associated with the given driver.
	*/
	NioCompilerFactory[] getCompilers() nothrow pure;
}

/**
	The entrypoint for a driver.
*/
alias __nio_driver_entrypoint = extern(C) NioResult function(ref NioDriver) @nogc nothrow;

/**
    Equivalent to D runtime's AliasSeq.
*/
alias AliasSeq(AliasList...) = AliasList;