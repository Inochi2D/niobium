module common;
import std.process;
import std.format;
import std.path;
import std.file;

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
	string dc = environment.get("DC", "nmc");
	string build = environment.get("DUB_BUILD_TYPE", "debug");

	if (src.exists()) {
		auto r = executeShell("dub build --compiler=%s --build=%s --dest=%s".format(dc, build, dst), 
			null, 
			Config.none, 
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
	string dc = environment.get("DC", "nmc");
	string build = environment.get("DUB_BUILD_TYPE", "debug");

	if (src.exists()) {
		auto r = executeShell("redub build --compiler=%s --build=%s --dest=%s".format(dc, build, dst), 
			null, 
			Config.none, 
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