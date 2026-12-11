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
    The different kinds of shader stages that a shader
    can apply to.
*/
enum NioShaderStage : uint {

    /**
        No stages.
    */
    none =              0x00000000U,
    
    /**
        Vertex shader stage
    */
    vertex =            0x00000001U,
    
    /**
        Fragment shader stage
    */
    fragment =          0x00000002U,

    /**
        Mesh task shader stage
    */
    task =              0x00000004U,

    /**
        Mesh shader stage
    */
    mesh =              0x00000008U,
    
    /**
        Compute kernel shader stage
    */
    kernel =            0x00000010U,
}

/**
    Interface for a sink a shader compiler may write to.
*/
interface ICompilerSink {
public:
@nogc:

    /**
        Writes text to the compiler sink.
    */
    void write(string value);
}

/**
    A factory instance for creating a new compiler.
*/
interface NioCompilerFactory {
public:
@nogc:

    /**
        Name of the compiler.
    */
    @property string name();

    /**
        Languages supported by the compiler.
    */
    @property immutable(string)[] supportedLanguages();

    /**
        Whether the compiler has a preprocessor.
    */
    @property bool supportsConstants();

    /**
        Creates a new compiler instance.
    */
    NioCompiler createCompiler();
}

/**
    A shader compiler instance.
*/
interface NioCompiler {
public:
@nogc:

    /**
        Gets the shader compilers registered.

        Returns:
            An array owned by niobium containing all
            of the shader compilers loaded by the API.
    */
    pragma(mangle, "nio_get_compilers")
    extern(C) extern final static @property NioCompilerFactory[] compilers();

    /**
        Name of the compiler.
    */
    @property string name() nothrow pure;

    /**
        Languages supported by the compiler.
    */
    @property immutable(string)[] supportedLanguages() nothrow pure;

    /**
        Whether the compiler has a preprocessor.
    */
    @property bool hasPreprocessor() nothrow pure;

    /**
        Resets the state of the compiler.
    */
    void reset();

    /**
        Sets the active sink for the compiler.

        Params:
            sink = The sink to set.
    */
    void setSink(ICompilerSink sink);

    /**
        Sets a constant in the current compilation context.

        Params:
            key =   The key of the constant.
            value = The value of the constant.
    */
    void setConstant(string key, string value);

    /**
        Creates a new shader.

        Params:
            source = The source code of the shader.

        Returns:
            A new shader with the given source code.
    */
    NioShader createShader(string source, NioShaderStage stage);

    /**
        Preprocesses and parses the given shader.

        Params:
            shader = The shader to preprocess and parse.

        Returns:
            $(D NIO_SUCCESS) on success,
            a negative error code otherwise.
    */
    NioResult parse(NioShader shader);

    /**
        Creates a new compilation unit.

        Returns:
            A new $(D NioCompilationUnit) instance.
    */
    NioCompilationUnit createCompilationUnit();

    /**
        Links the shaders within the given compilation unit into
        a library that may be instantiated by a device.

        Params:
            shaders =   The shaders to link together.
            library =   The resulting library
    */
    NioResult compileAndLink(NioCompilationUnit unit, out NioCompiledLibrary library);
}

/**
    A shader in the process of being compiled.
*/
interface NioShader : RefCounted {
public:
@nogc:

    /**
        The curent source code stored in the shader instance.
    */
    @property string source();
    
    /**
        The shader stage associated with the shader.
    */
    @property NioShaderStage stage();

    /**
        The name of the entrypoint for the shader.
    */
    @property string entrypoint();
    @property void entrypoint(string value);

    /**
        Whether to invert the Y axis.
    */
    @property bool invertY();
    @property void invertY(bool value);
        
    /**
        Whether the shader is usable (can be linked)
    */
    @property bool isUsable();

    /**
        Sets the preamble source code for the shader.

        Params:
            value = The preamble to set.
    */
    void setPreamble(string value);
}

/**
    A compilation unit
*/
interface NioCompilationUnit : RefCounted {
public:
@nogc:

    /**
        Clears the shader program.
    */
    void clear();

    /**
        Adds a shader to the program.

        Note:
            All shaders must have unique entrypoints set.

        Params:
            shader = The shader to add.

        Returns:
            $(D NIO_SUCCESS) on success,
            $(D NIO_ERROR_PROGRAM_ENTRYPOINT_TAKEN) if the entrypoint is already
            taken.
    */
    NioResult addShader(NioShader shader);
}

/**
    A compiled niobium library in a packed SPIR-V form.
*/
interface NioCompiledLibrary : RefCounted {
public:
@nogc:
    
    /**
        Amount of functions stored in the library.
    */
    @property uint count();

    /**
        Gets the compiled function by its entrypoint.

        Params:
            entrypoint =    The entrypoint.
            fn =            The variable to store the function info in.

        Returns:
            $(D NIO_SUCCESS) on success,
            $(D NIO_ERROR_INVALID_ARGUMENT) otherwise.
    */
    NioResult getFunction(string entrypoint, ref NioCompiledFunction fn);

    /**
        Gets the compiled function by its index.

        Params:
            index = Index of the function.
            fn =    The variable to store the function info in.

        Returns:
            $(D NIO_SUCCESS) on success,
            $(D NIO_ERROR_INVALID_ARGUMENT) otherwise.
    */
    NioResult getFunction(int index, ref NioCompiledFunction fn);
}

/**
    A function within a compiled library.

    The data in this struct is owned by the library and should
    not be freed.
*/
struct NioCompiledFunction {

    /**
        Entrypoint of the function.
    */
    string entrypoint;

    /**
        The shader stage the function belongs to.
    */
    NioShaderStage stage;

    /**
        The bytecode of the stage.
    */
    uint[] words;
}

/**
    The flat layout of a compiled function entry.
*/
struct NioCompiledFunctionEntry {

    /**
        The entrypoint of the function.

        Max 64 characters.
    */
    char[64] entrypoint;

    /**
        The shader stage of the entry.
    */
    ubyte stage;

    /**
        The length of the bytecode in words
    */
    uint[] words;

    /**
        Size of a function entry header.
    */
    enum HEADER_SIZE = 
        64 +    // Entrypoint name 
        4 +     // stage + 4 padding bytes.
        4 +     // Length of bytecode
        0;      // Bytecode starts here.
}

/**
    Verifies that the given data is a valid niolib stream.

    Params:
        data = The data.

    Returns:
        $(D true) if verification succeeded,
        $(D false) otherwise. 
*/
pragma(mangle, "nio_niolib_verify")
extern(C) extern bool nio_niolib_verify(ubyte[] data) @nogc nothrow;

/**
    Constructs a $(D NioCompiledLibrary) from a list of function entries.

    Params:
        entries =   The entries to write to the buffer.
        buffer =    The created buffer.

    Returns:
        $(D NIO_SUCCESS) if writing succeeded,
        negative error code otherwise. 
*/
pragma(mangle, "nio_niolib_construct")
extern(C) extern NioResult nio_niolib_construct(NioCompiledFunctionEntry[] entries, out NioCompiledLibrary library) @nogc nothrow;

/**
    Writes the given library to a newly allocated buffer.

    This buffer should be freed by you after use.

    Params:
        library =   The library to write.
        buffer =    The created buffer.

    Returns:
        $(D NIO_SUCCESS) if writing succeeded,
        negative error code otherwise. 
*/
pragma(mangle, "nio_niolib_write")
extern(C) extern NioResult nio_niolib_write(NioCompiledLibrary library, out ubyte[] buffer) @nogc;

/**
    Verifies and reads the given .niolib library.

    Params:
        buffer =    The buffer to read from.
        library =   The library to read.

    Returns:
        $(D NIO_SUCCESS) if reading succeeded,
        negative error code otherwise. 
*/
pragma(mangle, "nio_niolib_read")
extern(C) extern NioResult nio_niolib_read(ubyte[] buffer, out NioCompiledLibrary library) @nogc;
