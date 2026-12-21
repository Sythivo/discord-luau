--[=[
	@class DiscordStub.Loopback

	The shared localhost server plumbing: bind on `127.0.0.1` with an ephemeral port, JSON responses, and the
	default 404.
]=]
local stdPolyfills = require("@std_polyfills")
local httpRequest = require("@zune/net/http/request")
local httpServer = require("@zune/net/http/server")
local httpWebsocket = require("@zune/net/http/websocket")

local Loopback = {}

--[=[
	@within DiscordStub.Loopback

	Starts a Zune HTTP server on `127.0.0.1` with an ephemeral port.
]=]
function Loopback.serve(settings: any): Server
	settings.port = 0
	settings.address = "127.0.0.1"

	return httpServer.serve(settings)
end

--[=[
	@within DiscordStub.Loopback

	The path of a websocket upgrade request with one trailing `/` removed: `/resume/` becomes `/resume`, `/` stays.
]=]
function Loopback.upgradePath(request: Request): string
	local path = string.match(request.path, "^([^?]*)") or request.path

	if #path > 1 and string.sub(path, -1) == "/" then
		return string.sub(path, 1, -2)
	end

	return path
end

--[=[
	@within DiscordStub.Loopback

	Builds a JSON response with `statusCode` and `value`.
]=]
function Loopback.jsonResponse(statusCode: number, value: any): Response
	return {
		status = statusCode,
		headers = { ["content-type"] = "application/json" },
		body = stdPolyfills.serde.encode("json", value),
	}
end

--[=[
	@within DiscordStub.Loopback

	The JSON 404 every default route falls through to.
]=]
function Loopback.notFoundResponse(): Response
	return Loopback.jsonResponse(404, { message = "404: Not Found", code = 0 })
end

export type Server = httpServer.Server
export type Request = httpRequest.Request
export type Response = httpServer.Response
export type Socket = httpWebsocket.Socket

return Loopback
