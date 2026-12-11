module common;
import std.process;
import std.format;
import std.path;
import std.file;
import std.stdio : writeln;
import std.algorithm.searching;

struct BuildResult {
	int code;
	string message;
}

/**
	Builds a dub project.

	Params:
		src = The source path of the dub project.
		dst = The destination directory.
*/
BuildResult dub_build(string src, string dst) {
	string dc = savedEnvironment.get("DC", "nmc");
	string build = savedEnvironment.get("DUB_BUILD_TYPE", "debug");

	if (src.exists()) {
		auto r = executeShell("dub build --compiler=%s --build=%s --dest=%s".format(dc, build, dst), 
			environment.toAA(), 
			Config.newEnv, 
			ulong.max, 
			src
		);
		return BuildResult(r.status, r.output);
	}
	return BuildResult(-1, "%s does not exist!".format(src));
}

/**
	Builds a redub project.

	Params:
		src = The source path of the dub project.
		dst = The destination directory.
*/
BuildResult redub_build(string src, string dst) {
	string dc = savedEnvironment.get("DC", "nmc");
	string build = savedEnvironment.get("DUB_BUILD_TYPE", "debug");
	
	if (src.exists()) {
		auto r = executeShell("redub build --compiler=%s --build=%s --dest=%s --root=%s".format(dc, build, dst, src),
			environment.toAA(), 
			Config.newEnv, 
			ulong.max, 
			src
		);
		return BuildResult(r.status, r.output);
	}
	return BuildResult(-1, "%s does not exist!".format(src));
}

/**
	Converts the given name to a shared library name.

	Params:
		name = The name of the library.

	Returns:
		The library's binary name.
*/
string sharedLibrary(string name) {
	version(Windows) {
		return "%s.dll".format(name);
	} version(Apple) {
		return "lib%s.dylib".format(name);
	} else {
		return "lib%s.so".format(name);
	}
}

// Saved environment variables.
private __gshared string[string] savedEnvironment;

/**
	Saves the environment variables in the scope.
*/
void save_environment() {
	savedEnvironment = environment.toAA();
}

/**
	Restores the environment variables that were prior saved.
*/
void restore_environment() {
	foreach(key, value; savedEnvironment)
		environment[key] = value;
}

/**
	Clears the D environment from the current environment.
*/
void clear_d_environment() {
	foreach(key, _; environment.toAA()) {
		switch(key) {
			default:
				if (key.startsWith("DUB"))
					environment.remove(key);
				break;

			// DUB adds these from the package being built, but we're running a new
			// build, so we need to clear them.
			case "LIBS":
			case "SOURCE_FILES":
			case "IMPORT_PATHS":
			case "C_IMPORT_PATHS":
			case "DC":
			case "DC_BASE":
			case "D_FRONTEND_VER":
			case "DFLAGS":
				environment.remove(key);
				break;
		}
	}
}