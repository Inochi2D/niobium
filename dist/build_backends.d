/**
	Utility script that builds niobium backends.
*/
module build_loader;
import std.stdio;
import std.path;
import std.file;
import common;

int main(string[] args) {
	foreach(entry; dirEntries(args[1], SpanMode.shallow)) {
		writefln("Building backend %s...", baseName(entry));
		auto result = dub_build(entry, args[2]);

		if (result.code != 0) {
			writeln(result.message);
		}
	}

	return 0;
}