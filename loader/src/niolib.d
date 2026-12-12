/**
    Niobium Shader Compiler Interface
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niolib;
import niobium.result;
import niobium.compiler;
import niobium : RefCounted;
import nulib.io.stream;
import nulib.io.stream.rw;
import nulib;
import numem;

enum NIOLIB_MAGIC = "NIOLIB\0\0";

/**
    Verifies that the given data is a valid niolib stream.

    Params:
        data = The data.

    Returns:
        $(D true) if verification succeeded,
        $(D false) otherwise. 
*/
pragma(mangle, "nio_niolib_verify")
export extern(C) 
bool nio_niolib_verify(ubyte[] data) @nogc nothrow {
    return data[0] == NIOLIB_MAGIC[0] &&
           data[1] == NIOLIB_MAGIC[1] &&
           data[2] == NIOLIB_MAGIC[2] &&
           data[3] == NIOLIB_MAGIC[3] &&
           data[4] == NIOLIB_MAGIC[4] &&
           data[5] == NIOLIB_MAGIC[5] &&
           data[6] == NIOLIB_MAGIC[6] &&
           data[7] == NIOLIB_MAGIC[7];
}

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
export extern(C) 
NioResult nio_niolib_construct(NioCompiledFunctionEntry[] entries, out NioCompiledLibrary library) @nogc nothrow {
    library = nogc_trynew!CompiledLibrary(entries);
    return NIO_SUCCESS;
}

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
export extern(C) 
NioResult nio_niolib_write(NioCompiledLibrary library, out ubyte[] buffer) @nogc {

    // Add header size + sub-header size.
    size_t totalBytecodeLength = 
        NIOLIB_MAGIC.length +
        (library.count * NioCompiledFunctionEntry.HEADER_SIZE);

    // Add size of each bytecode blob.
    NioCompiledFunction fn;
    foreach(i; 0..library.count) {
        if (SUCCEEDED(library.getFunction(i, fn))) {
            totalBytecodeLength += fn.words.length * uint.sizeof;
        }
    }

    // We store each stage as a header followed by
    // the SPIR-V bytecode.
    MemoryStream ms = nogc_trynew!MemoryStream(totalBytecodeLength);
    StreamWriter writer = nogc_trynew!StreamWriter(ms);


    // Write magic bytes.
    writer.writeUTF8(NIOLIB_MAGIC);
    foreach(i; 0..library.count) {
        if (SUCCEEDED(library.getFunction(i, fn))) {

            ubyte[64] entrypoint;
            entrypoint[0..$] = 0; // Null terminate.
            entrypoint[0..nu_min(fn.entrypoint.length, 64)] = 
                (cast(ubyte[])fn.entrypoint)[0..nu_min(fn.entrypoint.length, 64)];


            cast(void)writer.stream.write(entrypoint);
            writer.writeLE!ubyte(cast(ubyte)fn.stage);
            writer.writeLE!ubyte(0);    // Padding
            writer.writeLE!ubyte(0);    // Padding
            writer.writeLE!ubyte(0);    // Padding
            writer.writeLE(cast(uint)fn.words.length);
            foreach(word; fn.words)
                writer.writeLE(word);
        }
    }

    buffer = ms.take();
    nogc_trydelete(writer);
    nogc_trydelete(ms);
    return NIO_SUCCESS;
}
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
export extern(C) 
NioResult nio_niolib_read(ubyte[] buffer, out NioCompiledLibrary library) @nogc {
    if (!nio_niolib_verify(buffer))
        return NIO_ERROR_INVALID_ARGUMENT;

    size_t reqMinSize = NioCompiledFunctionEntry.HEADER_SIZE;

    vector!NioCompiledFunctionEntry entries;
    MemoryStream ms = nogc_trynew!MemoryStream(buffer.nu_dup());
    StreamReader reader = nogc_trynew!StreamReader(ms);

    // We've already verified the magic bytes, skip 'em.
    reader.stream.seek(8, SeekOrigin.start);

    // Read while there's still enough entries left that could be valid.
    while(reader.stream.tell + reqMinSize < reader.stream.length) {
        NioCompiledFunctionEntry entry;

        // Read entrypoint name.
        reader.stream.read(cast(ubyte[])entry.entrypoint[]);
        entry.stage = reader.readU8();
        reader.stream.seek(3, SeekOrigin.relative); // Skip padding bytes

        // Read all bytecode in LE format.
        entry.words = nu_malloca!uint(reader.readU32LE());
        foreach(i; 0..entry.words.length)
            entry.words[i] = reader.readU32LE();

        entries ~= entry;
    }

    library = nogc_new!CompiledLibrary(entries.take());
    nogc_trydelete(ms);
    nogc_trydelete(reader);
    return NIO_SUCCESS;
}

/**
    The implementation of CompiledLibrary provided by the loader.
*/
class CompiledLibrary : NuRefCounted, NioCompiledLibrary {
private:
@nogc:
    NioCompiledFunctionEntry[] entries_;

public:
    
    /**
        Amount of functions stored in the library.
    */
    @property uint count() => cast(uint)entries_.length;

    /// Destructor.
    ~this() {
        if (entries_) {
            foreach(ref entry; entries_) {
                nu_cleara(entry.words);
            }
            nu_cleara(entries_);
        }
    }

    /**
        Constructs a new library.
    */
    this(NioCompiledFunctionEntry[] entries) {
        this.entries_ = entries;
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
        Gets the compiled function by its entrypoint.

        Params:
            entrypoint =    The entrypoint.
            fn =            The variable to store the function info in.

        Returns:
            $(D NIO_SUCCESS) on success,
            $(D NIO_ERROR_INVALID_ARGUMENT) otherwise.
    */
    NioResult getFunction(string entrypoint, ref NioCompiledFunction fn) {
        foreach(entry; entries_) {
            if (entry.entrypoint.toString() == entrypoint) {
                fn = NioCompiledFunction(
                    entrypoint: entry.entrypoint.toString(), 
                    stage: cast(NioShaderStage)entry.stage, 
                    words: entry.words
                );
                return NIO_SUCCESS;
            }
        }
        return NIO_ERROR_INVALID_ARGUMENT;
    }

    /**
        Gets the compiled function by its index.

        Params:
            index = Index of the function.
            fn =    The variable to store the function info in.

        Returns:
            $(D NIO_SUCCESS) on success,
            $(D NIO_ERROR_INVALID_ARGUMENT) otherwise.
    */
    NioResult getFunction(int index, ref NioCompiledFunction fn) {
        if (index >= entries_.length)
            return NIO_ERROR_INVALID_ARGUMENT;

        fn = NioCompiledFunction(
            entrypoint: entries_[index].entrypoint.toString(), 
            stage: cast(NioShaderStage)entries_[index].stage, 
            words: entries_[index].words
        );
        return NIO_SUCCESS;
    }
}

/**
    Gets the name as a string from an entrypoint.

    Params:
        entrypoint = The entrypoint buffer.

    Returns:
        The entrypoint from the buffer.
*/
string toString(ref char[64] entrypoint) @nogc nothrow {
    size_t i = 0;
    while(i < 64) {
        if (entrypoint[i] == '\0')
            break;
        i++;
    }
    return cast(string)entrypoint[0..i];
}