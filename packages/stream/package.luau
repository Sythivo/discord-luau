local pkg = require("@zune/package")

return {
	name = "stream",
	version = "0.0.2",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		b.export("lib", b.self():path("src"))
	end,
}
