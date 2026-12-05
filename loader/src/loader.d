/**
    Niobium Loader
    
    Copyright:
        Copyright © 2025, Kitsunebi Games
        Copyright © 2025, Inochi2D Project
    
    License:    $(LINK2 http://www.boost.org/LICENSE_1_0.txt, Boost License 1.0)
    Authors:
        Luna Nielsen
*/
module niobium.loader;
import niobium.device : NioDevice;
import iniparser;
import numem;
import numem.core.hooks : nu_malloc, nu_free;

// Initializes niobium.
pragma(crt_constructor)
extern(C) export void _nio_initialize() @nogc nothrow {
	debug { } else iniparser_set_error_callback(&iniparser_stub_cb);
	nio_load_plugins();
}

/**
    Gets the devices in the system

    Returns:
        An array owned by niobium containing all
        of the devices supported by the API.
*/
extern(C) 
export NioDevice[] nio_device_get_system_devices() @nogc {
	return _nio_device_list;
}

extern(C) __gshared NioDevice[] _nio_device_list;


//---------------------------------------------------------------------------//
//                           Implementation Details
//---------------------------------------------------------------------------//

private:

alias entryfn = extern(C) bool function(ref NioDevice[]) @nogc nothrow;

version(X86) 			enum ARCH = "x86";
else version(X86_64)	enum ARCH = "x86_64";
else version(AArch64)	enum ARCH = "arm64";
else version(ARM)		enum ARCH = "arm32";
else version(RISCV32)	enum ARCH = "riscv32";
else version(RISCV64)	enum ARCH = "riscv64";

version(OSX) 				enum OS = "osx";
else version(iOS)			enum OS = "ios";
else version(TVOS)			enum OS = "tvos";
else version(WatchOS)		enum OS = "watchos";
else version(VisionOS)		enum OS = "visionos";
else version(Windows)   	enum OS = "windows";
else version(linux)			enum OS = "linux";
else version(FreeBSD)		enum OS = "freebsd";
else version(OpenBSD)		enum OS = "openbsd";
else version(NetBSD)		enum OS = "netbsd";
else version(Android)		enum OS = "android";
else version(PlayStation4)	enum OS = "playstation4";


enum DRIVER_KEY = OS~"-"~ARCH;

extern(C) int iniparser_stub_cb(const(char)*, ...) @nogc nothrow {
	return 0;
}

// Entrypoint that loads niobium plugins.
void nio_load_plugins() @nogc nothrow {
	auto dict = iniparser_load("niocfg.ini");
	if (dict) {
		int nsecs = iniparser_getnsec(dict);
		foreach(i; 0..nsecs) {
			const(char)* secname = iniparser_getsecname(dict, i);

			// Load driver
			if (auto dpath = get_string(dict, secname, DRIVER_KEY)) {
				if (auto handle = nio_load_plugin(dpath)) {
					(cast(entryfn)handle)(_nio_device_list);
				} else {
					debug cast(void)printf("Failed to load driver %s...\n", dpath.ptr);
				}
			} else {
				debug cast(void)printf("No drivers for %s in %s...\n", DRIVER_KEY.ptr, secname);
			}
		}
		iniparser_freedict(dict);
	}
}

string get_string(dictionary* d, const(char)* sec, string key) @nogc nothrow {
	if (sec) {
		string drvkey = sec_key(sec, key.ptr);
		string result = iniparser_getstring(d, drvkey.ptr, null).toStringz();
		nu_free(cast(void*)drvkey.ptr);
		return result;
	}
	return null;
}

// Helper that creates a section lookup key.
string sec_key(const(char)* secname, const(char)* keyname) @nogc nothrow {

	// Create new string, make sure it's null terminated.
	char* result = cast(char*)nu_malloc(strlen(secname) + strlen(keyname) + 2);
	result[0] = '\0';

	result = strcat(result, cast(char*)secname);
	result = strcat(result, cast(char*)":");
	result = strcat(result, cast(char*)keyname);
	return result.toStringz;
}

// Helper that gets a D string slice of a C string.
string toStringz(const(char)* str) @nogc nothrow {
	return str ? cast(string)str[0..strlen(str)] : null;
}

void* nio_load_plugin(string name) @nogc nothrow {
	if (void* handle = nio_load_library(name.ptr)) {
		if (void* proc = nio_get_proc_address(handle, "__nio_driver_entrypoint")) {
			return proc;
		}

		cast(void)nio_free_library(handle);
	}
	printf("%s\n", dlerror());
	return null;
}

void* nio_load_library(const(char)* name) @nogc nothrow {
	version(Windows) {
		return LoadLibraryA(name);
	} else {
		return dlopen(name, 3);
	}
}

void* nio_get_proc_address(void* handle, string name) @nogc nothrow {
	version(Windows) {
		return GetProcAddress(handle, name.ptr);
	} else {
		return dlsym(handle, name.ptr);
	}
}

bool nio_free_library(void* handle) @nogc nothrow {
	version(Windows) {
		return FreeLibrary(handle);
	} else {
		return dlclose(handle) == 0;
	}
}


// Bindings to OS library loading functions
version(Windows) {
	extern(Windows) extern void* LoadLibraryA(const(char)* path) @nogc nothrow;
	extern(Windows) extern void* GetProcAddress(void* handle, const(char)* name) @nogc nothrow;
	extern(Windows) extern bool FreeLibrary(void* handle) @nogc nothrow;
} else {
	extern(C) extern void* dlopen(const(char)* path, int flags) @nogc nothrow;
	extern(C) extern void* dlsym(void* handle, const(char)* name) @nogc nothrow;
	extern(C) extern int dlclose(void* handle) @nogc nothrow;
}

// Bindings to C library.
extern(C) extern char* strcat(char* dst, char* src) @nogc nothrow;
extern(C) extern size_t strlen(const(char)* str) @nogc nothrow;
extern(C) extern int printf(const(char)* format, ...) @nogc nothrow;
extern(C) extern const(char)* getcwd() @nogc nothrow;
extern(C) extern char* dlerror() @nogc nothrow;