local pkg = require("@zune/package")

return {
	name = "api_types",
	version = "0.0.4",
	paths = { "bundled.luau", "README.md" },
	build = function(b: pkg.Build)
		local util = b.dependency({ path = "../utilities" })
		local bit = b.dependency({ path = "../bit" })
		local int64 = b.dependency({
			url = "git+https://github.com/Dekkonot/int64-luau#5c604a2977cea76f796eb2fcfbe583ee6d559f0f",
			hash = "c7dRNu54PbM_cmj1I7Th-anHc82dKBfLTj2MKnppS1o=",
			paths = { "init.luau", "LICENSE" },
			artifact = true,
		})

		b.export("lib", b.self():path("bundled"))

		b.bind({
			luau = {
				aliases = {
					util = util:get("lib"),
					bit = bit:get("lib"),
					int64 = int64,
				},
			},
		})
	end,
}
