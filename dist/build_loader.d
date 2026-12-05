/**
	Utility script that builds the niobium loader.
*/
module build_loader;
import std.stdio;
import std.path;
import common;

int main(string[] args) {
	auto result = dub_build(args[1], args[2]);
	if (result.code != 0)
		writeln(result.message);
	return result.code;
}