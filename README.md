<div align="center" id="toc">
<p>
	<img align="right" src="https://raw.githubusercontent.com/DiscordLuau/docs/master/src/assets/vector.svg" width="256" alt="discord-luau"/>
</p>
<div align="left">
<ul style="list-style: none;">
    <summary>
      <h1>DiscordLuau</h1>
    </summary>
  </ul>
</div>
</div>

<a href="https://discord.gg/N8j4zrUGng"><img alt="Discord" src="https://img.shields.io/discord/1273035219561091193?style=plastic&logo=discord&color=%235865F2"></a>
<a href="https://discord-luau-docs.deno.dev"><img alt="GitHub Actions Workflow Status" src="https://img.shields.io/github/actions/workflow/status/DiscordLuau/discord-luau/update-documentation.yml?style=plastic&logo=githubactions&label=docs&labelColor=%232a3036"></a>

DiscordLuau is a Discord bot library written in Luau, designed for use with [Zune](https://zune.sh).

## Getting Started

Everything you need - installation, your first bot, guides for messages, embeds, attachments, and the full API reference - is in the documentation:

**[discordluau-docs.devcomp.workers.dev](https://discordluau-docs.devcomp.workers.dev/)**

Start with the [Installation](https://discordluau-docs.devcomp.workers.dev/getting-started/installation/) page, then follow the [Creating a Bot](https://discordluau-docs.devcomp.workers.dev/guides/creating-a-bot/) guide.

### Using with `zune package`

Add `discord-luau` as a pinned git dependency in your project's `package.luau`:

```luau
local pkg = require("@zune/package")

return {
	name = "my_bot_app",
	version = "0.1.0",
	build = function(b: pkg.Build)
		local discord = b.dependency({
			url = "git+https://github.com/Sythivo/discord-luau#<commit>",
		})

		b.bind({
			luau = {
				aliases = {
					zune = b.std(),
					discord_luau = discord:get("discord_luau"),
					builders = discord:get("builders"),
					classes = discord:get("classes"),
					api_types = discord:get("api_types"),
				},
			},
		})
	end,
}
```

Then install dependencies:

```sh
zune package install
```

In use with aliases in your project:

```luau
local discord = require("@discord_luau")
local builders = require("@builders")

local bot = discord.bot.new({
	token = "YOUR_TOKEN",
	intents = 0,
})

local embed = builders.embed.embed.new():setTitle("Hello"):build()
```

### Special Thanks
A sub-section just to credit people who have committed to the Discord Luau project and cannot be represented through the GitHub contributors section.

#### Icon & Design
- [Dekkonot](https://github.com/Dekkonot) - Tilt concept
- [BlizzarBlitz](https://github.com/BizzarBlitz) - Figma troubleshooting & ideas
- [kalrnlo](https://github.com/kalrnlo) - Red ping dot
- [CompeyDev](https://github.com/CompeyDev) - Design prototype
