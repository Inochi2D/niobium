/**
    Niobium GLSL Shader Compiler
    
    Copyright:
        Copyright © 2026, Kitsunebi Games
        Copyright © 2026, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module glsl.compiler;
import glsl.glslang;
import niobium.compiler;
import niobium.shader;
import niobium.result;
import niobium : RefCounted;
import nulib.io.stream;
import nulib.io.stream.rw;
import nulib;
import numem;

immutable immutable(string)[] glslCompilerLanguages = ["glsl"];

/**
    A factory instance for a GLSL compiler.
*/
class NioGLSLCompilerFactory : NuObject, NioCompilerFactory {
public:
@nogc:

    /**
        Name of the compiler.
    */
    @property string name() => "glslang";

    /**
        Languages supported by the compiler.
    */
    @property immutable(string)[] supportedLanguages() => glslCompilerLanguages;

    /**
        Whether the compiler has a preprocessor.
    */
    @property bool supportsConstants() => true;

    /**
        Creates a new compiler instance.
    */
    NioCompiler createCompiler() => nogc_new!NioGLSLCompiler();
}

/**
	An instance of GLSLang.
*/
class NioGLSLCompiler : NuObject, NioCompiler {
private:
@nogc:
    ICompilerSink sink;

public:

    /**
        Name of the compiler.
    */
    @property string name() nothrow pure => "glslang";

    /**
        Shader languages supported by the compiler.
    */
    @property immutable(string)[] supportedLanguages() => glslCompilerLanguages;

    /**
        Whether the compiler has a preprocessor.
    */
    @property bool hasPreprocessor() nothrow pure => true;

    this() {
        // TODO: Create glslang instance.
    }

    /**
        Resets the state of the compiler.
    */
    void reset() {

    }

    /**
        Sets the active sink for the compiler.

        Params:
            sink = The sink to set.
    */
    void setSink(ICompilerSink sink) {
        this.sink = sink;
    }

    /**
        Sets a constant in the current compilation context.

        Params:
            key =   The key of the constant.
            value = The value of the constant.
    */
    void setConstant(string key, string value) {

    }

    /**
        Creates a new shader.

        Params:
            source = The source code of the shader.

        Returns:
            A new shader with the given source code.
    */
    NioShader createShader(string source, NioShaderStage stage) {
        return nogc_new!GLSLShader(source, stage);
    }

    /**
        Preprocesses and parses the given shader.

        Params:
            shader = The shader to preprocess and parse.

        Returns:
            $(D NIO_SUCCESS) on success,
            a negative error code otherwise.
    */
    NioResult parse(NioShader shader) {
        return cast(GLSLShader)shader ? 
            (cast(GLSLShader)shader).parse(sink) : 
            NIO_ERROR_INVALID_ARGUMENT;
    }

    /**
        Creates a new compilation unit.

        Returns:
            A new $(D NioCompilationUnit) instance.
    */
    NioCompilationUnit createCompilationUnit() {
        return nogc_new!GLSLCompilationUnit();
    }

    /**
        Links the shaders within the given compilation unit into
        a library that may be instantiated by a device.

        Params:
            shaders =   The shaders to link together.
            library =   The resulting library

        Returns:
            $(D NIO_SUCCESS) on success,
            a negative error code otherwise.
    */
    NioResult compileAndLink(NioCompilationUnit unit, out NioCompiledLibrary library) {
        return cast(GLSLCompilationUnit)unit ? 
            (cast(GLSLCompilationUnit)unit).compileAndLink(sink, library) : 
            NIO_ERROR_INVALID_ARGUMENT;
    }
}

/**
    A GLSL Shader
*/
class GLSLShader : NuRefCounted, NioShader {
private:
@nogc:
    NioShaderStage stage_;
    glslang_shader_t* handle_;
    glslang_input_s input_;

    bool preprocessed_;
    nstring source_;

    nstring preamble_;
    nstring entrypoint_;
    bool invertY_;

public:

    /**
        The internal shader handle.
    */
    final @property glslang_shader_t* handle() => handle_;

    /**
        The internal shader input handle.
    */
    final @property glslang_input_s* input() => &input_;
        
    /**
        Whether the shader is valid (can be linked)
    */
    @property bool isUsable() => !entrypoint_.empty && preprocessed_;

    /**
        The curent source code stored in the shader instance.
    */
    @property string source() => source_[];
    
    /**
        The shader stage associated with the shader.
    */
    @property NioShaderStage stage() => stage_;

    /**
        The name of the entrypoint for the shader.
    */
    @property string entrypoint() => entrypoint_[];
    @property void entrypoint(string value) {
        this.entrypoint_ = value;
        glslang_shader_set_source_entry_point(handle_, entrypoint_.ptr);
        glslang_shader_set_entry_point(handle_, entrypoint_.ptr);
    }

    /**
        Whether to invert the Y axis.
    */
    @property bool invertY() => invertY_;
    @property void invertY(bool value) {
        this.invertY_ = value;
        glslang_shader_set_invert_y(handle_, value);
    }

    /// Destructor
    ~this() {
        glslang_shader_delete(handle_);
    }

    /**
        Constructs a new GLSL shader source object.
    */
    this(string source, NioShaderStage stage) {
        this.source_ = source;
        this.stage_ = stage;
        this.input_ = glslang_input_s(
            language: GLSLANG_SOURCE_GLSL,
            stage: stage.toGLSLangShaderStage(),
            client: GLSLANG_CLIENT_VULKAN,
            client_version: GLSLANG_TARGET_VULKAN_1_4,
            target_language: GLSLANG_TARGET_SPV,
            target_language_version: GLSLANG_TARGET_SPV_1_4,
            code: source_.ptr,
            default_profile: GLSLANG_CORE_PROFILE,
        );
        this.handle_ = glslang_shader_create(&input_);
    }

    /**
        Retains a reference to a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.
    */
    RefCounted retain() => cast(RefCounted)NuRefCounted.retain();

    /**
        Releases a reference from a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.

        Returns:
            The class instance release was called on, $(D null) if
            the class was freed.
    */
    RefCounted release() => cast(RefCounted)NuRefCounted.release();

    /**
        Sets the preamble source code for the shader.

        Params:
            value = The preamble to set.
    */
    void setPreamble(string value) {
        this.preamble_ = value;
        glslang_shader_set_preamble(handle_, preamble_.ptr);
    }

    /**
        Preprocesses and parses the given shader.

        Params:
            sink = The sink to write to.

        Returns:
            $(D NIO_SUCCESS) on success,
            a negative error code otherwise.
    */
    NioResult parse(ICompilerSink sink) {
        if (!glslang_shader_preprocess(handle_, &input_)) {
            if (sink)
                sink.write(cast(string)glslang_shader_get_info_log(handle_).fromStringz);

            return NIO_ERROR_SHADER_PREPROCESS_FAILED;
        }

        this.preprocessed_ = true;
        if (!glslang_shader_parse(handle_, &input_)) {
            if (sink)
                sink.write(cast(string)glslang_shader_get_info_log(handle_).fromStringz);

            return NIO_ERROR_SHADER_PARSE_FAILED;
        }
        return NIO_SUCCESS;
    }
}


/**
    A GLSL Shader
*/
class GLSLCompilationUnit : NuRefCounted, NioCompilationUnit {
private:
@nogc:
    weak_vector!GLSLShader shaders_;

    bool isTaken(NioShader inShader) {
        foreach(shader; shaders_) {
            if (shader.entrypoint == inShader.entrypoint) {
                return true;
            }
        }
        return false;
    }

public:

    /// Destructor
    ~this() {
        this.clear();
    }

    /**
        Constructs a new GLSL program
    */
    this() { }

    /**
        Retains a reference to a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.
    */
    RefCounted retain() => cast(RefCounted)NuRefCounted.retain();

    /**
        Releases a reference from a valid object.

        Notes:
            The object validity is determined by the refcount.
            Uninitialized refcounted classes will be invalid.
            As such, releasing an invalid object will not
            invoke the destructor of said object.

        Returns:
            The class instance release was called on, $(D null) if
            the class was freed.
    */
    RefCounted release() => cast(RefCounted)NuRefCounted.release();
    

    /**
        Clears the shader program.
    */
    final void clear() {
        this.shaders_.clear();
    }

    /**
        Adds a shader to the program.

        Params:
            shader = The shader to add.
    */
    NioResult addShader(NioShader shader) {
        if (auto glslShader = cast(GLSLShader)shader) {
            if (!glslShader.isUsable)
                return NIO_ERROR_PROGRAM_INVALID_SHADER;

            if (!isTaken(glslShader)) {
                this.shaders_ ~= glslShader;
                return NIO_SUCCESS;
            }
        }
        return NIO_ERROR_PROGRAM_ENTRYPOINT_TAKEN;
    }

    /**
        Compiles and links all of the shaders added to the unit.

        Params:
            sink =      The message sink.
            library =   The destination library.
    */
    NioResult compileAndLink(ICompilerSink sink, out NioCompiledLibrary library) {
        vector!NioCompiledFunctionEntry entries;

        // Validate all the shaders that were added.
        foreach(shader; shaders_) {
            if (!shader.isUsable)
                return NIO_ERROR_PROGRAM_INVALID_SHADER;
        }

        // Link each attached shader as a new program.
        foreach(shader; shaders_) {
            glslang_program_t* program = glslang_program_create();

            glslang_program_add_shader(program, shader.handle);

            // Try linking the shaders.
            if (!glslang_program_link(program, GLSLANG_MSG_DEFAULT_BIT)) {
                if (sink)
                    sink.write(cast(string)glslang_program_get_info_log(program).fromStringz);
                glslang_program_delete(program);

                entries.destroyEntries();
                return NIO_ERROR_PROGRAM_COMPILE_FAILED;
            }

            // Generate SPIR-V
            glslang_program_SPIRV_generate(program, shader.stage.toGLSLangShaderStage);

            // Add new entry.
            NioCompiledFunctionEntry entry;
            entry.entrypoint[0..nu_min(shader.entrypoint.length, 64)] = 
                shader.entrypoint[0..nu_min(shader.entrypoint.length, 64)];
            entry.stage = cast(ubyte)shader.stage;
            entry.words = nu_malloca!uint(glslang_program_SPIRV_get_size(program));
            glslang_program_SPIRV_get(program, entry.words.ptr);
            entries ~= entry;

            glslang_program_delete(program);
        }

        return nio_niolib_construct(entries.take(), library);
    }
}

/**
    Converts a niobium shader stage to a glslang shader stage.
*/
glslang_stage_t toGLSLangShaderStage(NioShaderStage stage) @nogc nothrow pure {
    final switch(stage) with(NioShaderStage) {
        case none:      return GLSLANG_STAGE_COUNT;
        case vertex:    return GLSLANG_STAGE_VERTEX;
        case fragment:  return GLSLANG_STAGE_FRAGMENT;
        case task:      return GLSLANG_STAGE_TASK;
        case mesh:      return GLSLANG_STAGE_MESH;
        case kernel:    return GLSLANG_STAGE_COMPUTE;
    }
}

int toStageIndex(NioShaderStage stage) @nogc nothrow pure {
    final switch(stage) with(NioShaderStage) {
        case none:      return -1;
        case vertex:    return 0;
        case fragment:  return 1;
        case task:      return 2;
        case mesh:      return 3;
        case kernel:    return 4;
    }
}

void destroyEntries(ref vector!NioCompiledFunctionEntry entries) @nogc {
    foreach(ref entry; entries) {
        if (entry.words)
            nu_cleara(entry.words);
    }
    entries.clear();
}