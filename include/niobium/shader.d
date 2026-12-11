/**
    Niobium Shaders
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.shader;
import niobium.device;
import niobium.types;
import niobium.result;

/**
    A shader library.
*/
interface NioLibrary : NioDeviceObject {
public:
@nogc:

    /**
        Creates a new shader constants object.
    */
    NioShaderConstants createConstants();

    /**
        Creates a new optionally specialized shader function.

        Params:
            name =      The name of the entrypoint for the function.
            consts =    Optionally provided shader constants.

        Returns:
            A new $(D NioShaderFunction) on success,
            $(D null) on failure.
    */
    NioShaderFunction createFunction(string name, NioShaderConstants consts = null);
}

/**
    A value passed to a shader constant.
*/
struct NioShaderValue {
public:
@nogc:
    
    /**
        The type of the value.
    */
    NioDataType type;

    /**
        The data of the value.
    */
    void[64] data;
}

/**
    Shader constants assocated with a shader.
*/
interface NioShaderConstants {
public:
@nogc:
    
    /**
        Sets the given shader constant by its index.

        Params:
            index = The index of the constant.
            value = The new value of the constant.

        Returns:
            $(D NIO_SUCCESS) if the constant was set,
            $(D NIO_ERROR_OUT_OF_RANGE) if the given index does not exist,
            $(D NIO_ERROR_INVALID_ARGUMENT) if the value provided is of
            the wrong type.
    */
    NioResult set(int index, NioShaderValue value);
    
    /**
        Gets the given shader constant by its index.

        Params:
            index = The index of the constant.
            value = The place to store the value.

        Returns:
            $(D NIO_SUCCESS) if the constant was fetched,
            $(D NIO_ERROR_OUT_OF_RANGE) if the given index does not exist.
    */
    NioResult get(int index, ref NioShaderValue value);
}

/**
    A vertex attribute.
*/
struct NioVertexAttribute {

    /**
        Index of the vertex attribute.
    */
    uint index;

    /**
        Type of the vertex attribute.
    */
    NioDataType type;

    /**
        Size of the vertex attribute in bytes.
    */
    uint size;
}

/**
    A shader function.
*/
interface NioShaderFunction : NioDeviceObject {
public:
@nogc:

    /**
        Name of the function
    */
    @property string name();

    /**
        Vertex attributes of the function, if present.
    */
    @property NioVertexAttribute[] attributes();
}