/**
    Niobium Status Codes.
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.result;

/**
    Type of result codes.

    Result codes may be positive, or negative.

    Negative result codes indicate errors, while positive
    codes indicate success.
*/
alias NioResult = int;

/**
    Gets whether a given result was a success result
    code.

    Params:
        result = The result code from an operation.

    Returns:
        $(D true) if the code indicates success,
        $(D false) otherwise.
*/
pragma(inline, true)
bool SUCCEEDED(NioResult result) @nogc nothrow pure => result >= 0;

/**
    Operation succeeded.
*/
enum NioResult NIO_SUCCESS = 1;

/**
    Invalid argument was passed to the function.
*/
enum NioResult NIO_ERROR_INVALID_ARGUMENT = -1;

/**
    An argument was out of range.
*/
enum NioResult NIO_ERROR_OUT_OF_RANGE = -2;

/**
    Shader preprocessing failed.
*/
enum NioResult NIO_ERROR_SHADER_PREPROCESS_FAILED = -0x01000001;

/**
    Shader parsing failed.
*/
enum NioResult NIO_ERROR_SHADER_PARSE_FAILED = -0x01000002;

/**
    Shader program compilation + linking failed.
*/
enum NioResult NIO_ERROR_PROGRAM_COMPILE_FAILED = -0x01000003;

/**
    An invalid shader was passed to the program.
*/
enum NioResult NIO_ERROR_PROGRAM_INVALID_SHADER = -0x01000004;

/**
    The given entrypoint is already taken by another shader.
*/
enum NioResult NIO_ERROR_PROGRAM_ENTRYPOINT_TAKEN = -0x01000005;