/**
    Niobium Driver Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module glsl.driver;
import glsl.compiler;
import niobium.driver;
import niobium.compiler;
import niobium.device;
import niobium.result;
import nulib;
import numem;

pragma(mangle, "__nio_driver_entrypoint")
extern(C) NioResult __nio_driver_entrypoint(ref NioDriver driver) @nogc nothrow {
    driver = nogc_trynew!GLSLDriver();
    return NIO_SUCCESS;
}

class GLSLDriver : NuObject, NioDriver {
private:
@nogc:
    vector!NioCompilerFactory compilers_;

public:

    /**
        Name of the driver.
    */
    @property string name() nothrow pure => "GLSL Compiler";

    /**
        Gets the devices associated with the given driver.
    */
    NioDevice[] getDevices() nothrow pure => null;

    /**
        Gets shader compilers associated with the given driver.
    */
    NioCompilerFactory[] getCompilers() nothrow pure => compilers_[];

    this() {
        this.compilers_ ~= nogc_new!NioGLSLCompilerFactory();
    }
}