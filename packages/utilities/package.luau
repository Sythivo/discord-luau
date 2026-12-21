local pkg = require("@zune/package")

return {
	name = "util",
	version = "0.0.3",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		b.export("lib", b.self():path("src"))
	end,
}
