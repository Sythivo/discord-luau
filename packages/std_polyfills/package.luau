local pkg = require("@zune/package")

return {
	name = "std_polyfills",
	version = "0.0.5",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		b.export("lib", b.self():path("src"))
	end,
}
