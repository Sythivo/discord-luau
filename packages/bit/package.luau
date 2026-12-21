local pkg = require("@zune/package")

return {
	name = "bit",
	version = "0.0.2",
	paths = { "src", "README.md" },
	build = function(b: pkg.Build)
		local int64 = b.dependency({
			url = "git+https://github.com/Dekkonot/int64-luau#5c604a2977cea76f796eb2fcfbe583ee6d559f0f",
			hash = "c7dRNu54PbM_cmj1I7Th-anHc82dKBfLTj2MKnppS1o=",
			paths = { "init.luau", "LICENSE" },
			artifact = true,
		})

		b.export("lib", b.self():path("src"))

		b.bind({
			luau = {
				aliases = {
					int64 = int64,
				},
			},
		})
	end,
}
