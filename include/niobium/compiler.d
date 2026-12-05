/**
    Niobium Shader Compiler Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.compiler;
import niobium;

/**
    A shader compiler instance.
*/
interface NioCompiler : RefCounted {
public:
@nogc:

    /**
        The device this compiler belongs to.
    */
    @property NioDevice device();

    /**
        The label assigned to the compiler.
    */
    @property string label();

    /**
        Shader languages supported by the compiler.
    */
    @property string[] supportedLanguages();

}