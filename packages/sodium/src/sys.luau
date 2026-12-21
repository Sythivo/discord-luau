--[=[
	@class Sodium.Sys

	Raw FFI bindings for libsodium.
	Loads the shared library and exposes the complete C API as a typed Luau interface.
	Prefer the higher-level modules in `Sodium` over calling `lib` directly.
]=]

--[=[
	@prop lib Lib
	@within Sodium.Sys

	The loaded libsodium FFI library handle. All libsodium functions are called through this.
]=]

--[=[
	@prop aes256gcm { KEY_BYTES: number, NONCE_BYTES: number, TAG_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop chacha20poly1305 { KEY_BYTES: number, NONCE_BYTES: number, TAG_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop xchacha20poly1305 { KEY_BYTES: number, NONCE_BYTES: number, TAG_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop secretbox { KEY_BYTES: number, NONCE_BYTES: number, MAC_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop box { PUBLIC_KEY_BYTES: number, SECRET_KEY_BYTES: number, NONCE_BYTES: number, MAC_BYTES: number, BEFORENM_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop sign { PUBLIC_KEY_BYTES: number, SECRET_KEY_BYTES: number, BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop generichash { BYTES: number, BYTES_MIN: number, BYTES_MAX: number, KEY_BYTES: number, KEY_BYTES_MIN: number, KEY_BYTES_MAX: number }
	@within Sodium.Sys
]=]

--[=[
	@prop hash { SHA256_BYTES: number, SHA512_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop auth { BYTES: number, KEY_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop kdf { BYTES_MIN: number, BYTES_MAX: number, CONTEXT_BYTES: number, KEY_BYTES: number }
	@within Sodium.Sys
]=]

--[=[
	@prop pwhash { BYTES_MIN: number, BYTES_MAX: number, SALT_BYTES: number, STR_BYTES: number, ALG_ARGON2ID13: number, OPSLIMIT_INTERACTIVE: number, MEMLIMIT_INTERACTIVE: number, OPSLIMIT_MODERATE: number, MEMLIMIT_MODERATE: number, OPSLIMIT_SENSITIVE: number, MEMLIMIT_SENSITIVE: number }
	@within Sodium.Sys
]=]

--[=[
	@prop base64 { VARIANT_ORIGINAL: number, VARIANT_ORIGINAL_NO_PADDING: number, VARIANT_URLSAFE: number, VARIANT_URLSAFE_NO_PADDING: number }
	@within Sodium.Sys
]=]

local binary = require("@binary")
local stdPolyfills = require("@std_polyfills")

local CHECKSUMS: { [string]: string } = {
	["linux-arm64"] = "sha256:dccbbedba8d50c4dca0061d4255e3cc6ff11e3def564b3b4ac0efac3da22b915",
	["linux-x64"] = "sha256:13373e2914d27a8796568de878e62242f1076dc9c05ee6c6e31c71df829c10e2",
	["macos-arm64"] = "sha256:dece6f34d1a9b23d520e67e458e37f17b47153b17a497633b3a7c84f1657cd0c",
	["macos-x64"] = "sha256:68e207a98e00c7c2280abaf1c4eb6cd5d9387cd1cb3f701ff122b1d9be38ff15",
	["windows-x64"] = "sha256:f1485ce247ce946e2c17ee2c56811c22838703309c7944a03867bbc45ce91cf9",
	["windows-x86"] = "sha256:ada13ecb6fe5bd7bc5b9e7d256639c40bcb00794c58b8bb21abea0b090601ada",
}

local Sys = {
	lib = (nil :: any) :: Lib,

	aes256gcm = {
		KEY_BYTES = 32,
		NONCE_BYTES = 12,
		TAG_BYTES = 16,
	},

	chacha20poly1305 = {
		KEY_BYTES = 32,
		NONCE_BYTES = 12,
		TAG_BYTES = 16,
	},

	xchacha20poly1305 = {
		KEY_BYTES = 32,
		NONCE_BYTES = 24,
		TAG_BYTES = 16,
	},

	secretbox = {
		KEY_BYTES = 32,
		NONCE_BYTES = 24,
		MAC_BYTES = 16,
	},

	box = {
		PUBLIC_KEY_BYTES = 32,
		SECRET_KEY_BYTES = 32,
		NONCE_BYTES = 24,
		MAC_BYTES = 16,
		BEFORENM_BYTES = 32,
	},

	sign = {
		PUBLIC_KEY_BYTES = 32,
		SECRET_KEY_BYTES = 64,
		BYTES = 64,
	},

	generichash = {
		BYTES = 32,
		BYTES_MIN = 16,
		BYTES_MAX = 64,
		KEY_BYTES = 32,
		KEY_BYTES_MIN = 16,
		KEY_BYTES_MAX = 64,
	},

	hash = {
		SHA256_BYTES = 32,
		SHA512_BYTES = 64,
	},

	auth = {
		BYTES = 32,
		KEY_BYTES = 32,
	},

	kdf = {
		BYTES_MIN = 16,
		BYTES_MAX = 64,
		CONTEXT_BYTES = 8,
		KEY_BYTES = 32,
	},

	pwhash = {
		BYTES_MIN = 16,
		BYTES_MAX = 4294967295,
		SALT_BYTES = 16,
		STR_BYTES = 128,
		ALG_ARGON2ID13 = 2,
		OPSLIMIT_INTERACTIVE = 2,
		MEMLIMIT_INTERACTIVE = 67108864,
		OPSLIMIT_MODERATE = 3,
		MEMLIMIT_MODERATE = 268435456,
		OPSLIMIT_SENSITIVE = 4,
		MEMLIMIT_SENSITIVE = 1073741824,
	},

	base64 = {
		VARIANT_ORIGINAL = 1,
		VARIANT_ORIGINAL_NO_PADDING = 3,
		VARIANT_URLSAFE = 5,
		VARIANT_URLSAFE_NO_PADDING = 7,
	},
}

local function makeStub(name: string): any
	return setmetatable({} :: any, {
		__index = function(_, key)
			return makeStub(`{name}.{key}`)
		end,
		__call = function()
			error(`Sodium requires FFI which is not available on this runtime (accessed: {name})`)
		end,
	})
end

local function resolvePackagedBinary(): string?
	if stdPolyfills.runtime.getRuntime() ~= "Zune" then
		return nil
	end

	if zune.compiled then
		local directory = zune.fs.path.dirname(zune.process.getExePath()) or "."
		local candidate = zune.fs.path.resolve(directory, `{zune.c.prefix}sodium.{zune.c.suffix}`)

		if stdPolyfills.fileSystem.isFile(candidate) then
			return candidate
		end
	end

	local ok, relativePath = pcall(function()
		return require("./.bin")
	end)

	if ok and type(relativePath) == "string" then
		local script = require("@zune/script")
		local candidate = script.relative(relativePath)

		if stdPolyfills.fileSystem.isFile(candidate) then
			return candidate
		end
	end

	return nil
end

local function loadLibrary(): Lib
	local types = stdPolyfills.ffi.getTypes()
	local void = types.void
	local u32 = types.u32
	local u64 = types.u64
	local i32 = types.i32
	local pointer = types.pointer
	local cSizeT = u64
	local libraryPath = resolvePackagedBinary()

	if not libraryPath then
		local platform = stdPolyfills.process.getPlatform()
		local rawArchitecture = stdPolyfills.process.getArch()
		local architecture = if rawArchitecture == "aarch64"
			then "arm64"
			elseif rawArchitecture == "x86" then "x86"
			else "x64"
		local result = binary.load({
			id = "libsodium",
			version = "0.0.6",
			url = "https://raw.githubusercontent.com/DiscordLuau/discord-luau/refs/tags/sodium-{version}/packages/sodium/binaries/{os}-{arch}/libsodium{ext}",
			checksum = CHECKSUMS[`{platform}-{architecture}`]
				or error(`Unsupported platform '{platform}-{architecture}' for libsodium`),
		})

		libraryPath = result.path
	end

	local lib = (
		stdPolyfills.ffi.dlopen(libraryPath :: string, {
			crypto_aead_aes256gcm_is_available = { returns = i32, args = {} },
			crypto_aead_aes256gcm_keygen = { returns = void, args = { pointer } },
			crypto_aead_aes256gcm_encrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_aes256gcm_decrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer },
			},
			crypto_aead_aes256gcm_encrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_aes256gcm_decrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer, cSizeT, pointer, pointer },
			},

			crypto_aead_chacha20poly1305_ietf_keygen = { returns = void, args = { pointer } },
			crypto_aead_chacha20poly1305_ietf_encrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_chacha20poly1305_ietf_decrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer },
			},
			crypto_aead_chacha20poly1305_ietf_encrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_chacha20poly1305_ietf_decrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer, cSizeT, pointer, pointer },
			},

			crypto_aead_xchacha20poly1305_ietf_keygen = { returns = void, args = { pointer } },
			crypto_aead_xchacha20poly1305_ietf_encrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_xchacha20poly1305_ietf_decrypt = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer },
			},
			crypto_aead_xchacha20poly1305_ietf_encrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_aead_xchacha20poly1305_ietf_decrypt_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer, cSizeT, pointer, pointer },
			},

			crypto_secretbox_keygen = { returns = void, args = { pointer } },
			crypto_secretbox_easy = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer } },
			crypto_secretbox_open_easy = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer } },
			crypto_secretbox_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer },
			},
			crypto_secretbox_open_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer },
			},

			crypto_box_keypair = { returns = i32, args = { pointer, pointer } },
			crypto_box_beforenm = { returns = i32, args = { pointer, pointer, pointer } },
			crypto_box_easy = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer, pointer } },
			crypto_box_open_easy = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer, pointer } },
			crypto_box_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_box_open_detached = {
				returns = i32,
				args = { pointer, pointer, pointer, cSizeT, pointer, pointer, pointer },
			},
			crypto_box_easy_afternm = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer } },
			crypto_box_open_easy_afternm = { returns = i32, args = { pointer, pointer, cSizeT, pointer, pointer } },

			crypto_sign_keypair = { returns = i32, args = { pointer, pointer } },
			crypto_sign_ed25519_sk_to_pk = { returns = i32, args = { pointer, pointer } },
			crypto_sign_detached = { returns = i32, args = { pointer, pointer, pointer, cSizeT, pointer } },
			crypto_sign_verify_detached = { returns = i32, args = { pointer, pointer, cSizeT, pointer } },

			crypto_generichash_statebytes = { returns = cSizeT, args = {} },
			crypto_generichash = { returns = i32, args = { pointer, cSizeT, pointer, cSizeT, pointer, cSizeT } },
			crypto_generichash_init = { returns = i32, args = { pointer, pointer, cSizeT, cSizeT } },
			crypto_generichash_update = { returns = i32, args = { pointer, pointer, cSizeT } },
			crypto_generichash_final = { returns = i32, args = { pointer, pointer, cSizeT } },

			crypto_hash_sha256 = { returns = i32, args = { pointer, pointer, cSizeT } },
			crypto_hash_sha512 = { returns = i32, args = { pointer, pointer, cSizeT } },

			crypto_auth_keygen = { returns = void, args = { pointer } },
			crypto_auth = { returns = i32, args = { pointer, pointer, cSizeT, pointer } },
			crypto_auth_verify = { returns = i32, args = { pointer, pointer, cSizeT, pointer } },

			crypto_kdf_keygen = { returns = void, args = { pointer } },
			crypto_kdf_derive_from_key = { returns = i32, args = { pointer, cSizeT, u64, pointer, pointer } },

			crypto_pwhash = { returns = i32, args = { pointer, u64, pointer, u64, pointer, u64, cSizeT, i32 } },
			crypto_pwhash_str = { returns = i32, args = { pointer, pointer, u64, u64, cSizeT } },
			crypto_pwhash_str_verify = { returns = i32, args = { pointer, pointer, u64 } },
			crypto_pwhash_str_needs_rehash = { returns = i32, args = { pointer, u64, cSizeT } },

			randombytes_buf = { returns = void, args = { pointer, cSizeT } },
			randombytes_uniform = { returns = u32, args = { u32 } },

			sodium_init = { returns = i32, args = {} },
			sodium_memcmp = { returns = i32, args = { pointer, pointer, cSizeT } },
			sodium_memzero = { returns = void, args = { pointer, cSizeT } },
			sodium_bin2hex = { returns = pointer, args = { pointer, cSizeT, pointer, cSizeT } },
			sodium_hex2bin = { returns = i32, args = { pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer } },
			sodium_base64_encoded_len = { returns = cSizeT, args = { cSizeT, i32 } },
			sodium_bin2base64 = { returns = pointer, args = { pointer, cSizeT, pointer, cSizeT, i32 } },
			sodium_base642bin = {
				returns = i32,
				args = { pointer, cSizeT, pointer, cSizeT, pointer, pointer, pointer, i32 },
			},
		}) :: any
	) :: Lib

	assert(lib.sodium_init() >= 0, "libsodium initialization failed")

	return lib
end

if stdPolyfills.runtime.capabilities().ffi then
	Sys.lib = loadLibrary()
else
	Sys.lib = makeStub("Sodium.Sys.lib")
end

export type Lib = {
	sodium_init: () -> number,

	crypto_aead_aes256gcm_is_available: () -> number,

	crypto_aead_aes256gcm_keygen: (k: CPointer) -> (),

	crypto_aead_aes256gcm_encrypt: (
		c: CPointer,
		cipherLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_aes256gcm_decrypt: (
		m: CPointer,
		messageLengthPointer: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_aes256gcm_encrypt_detached: (
		c: CPointer,
		mac: CPointer,
		macLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_aes256gcm_decrypt_detached: (
		m: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		mac: CPointer,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,

	crypto_aead_chacha20poly1305_ietf_keygen: (k: CPointer) -> (),

	crypto_aead_chacha20poly1305_ietf_encrypt: (
		c: CPointer,
		cipherLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_chacha20poly1305_ietf_decrypt: (
		m: CPointer,
		messageLengthPointer: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_chacha20poly1305_ietf_encrypt_detached: (
		c: CPointer,
		mac: CPointer,
		macLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_chacha20poly1305_ietf_decrypt_detached: (
		m: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		mac: CPointer,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,

	crypto_aead_xchacha20poly1305_ietf_keygen: (k: CPointer) -> (),

	crypto_aead_xchacha20poly1305_ietf_encrypt: (
		c: CPointer,
		cipherLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_xchacha20poly1305_ietf_decrypt: (
		m: CPointer,
		messageLengthPointer: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_xchacha20poly1305_ietf_encrypt_detached: (
		c: CPointer,
		mac: CPointer,
		macLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		ad: CPointer,
		adlen: number,
		nsec: CPointer,
		npub: CPointer,
		k: CPointer
	) -> number,
	crypto_aead_xchacha20poly1305_ietf_decrypt_detached: (
		m: CPointer,
		nsec: CPointer,
		c: CPointer,
		clen: number,
		mac: CPointer,
		ad: CPointer,
		adlen: number,
		npub: CPointer,
		k: CPointer
	) -> number,

	crypto_secretbox_keygen: (k: CPointer) -> (),

	crypto_secretbox_easy: (c: CPointer, m: CPointer, mlen: number, n: CPointer, k: CPointer) -> number,
	crypto_secretbox_open_easy: (m: CPointer, c: CPointer, clen: number, n: CPointer, k: CPointer) -> number,
	crypto_secretbox_detached: (
		c: CPointer,
		mac: CPointer,
		m: CPointer,
		mlen: number,
		n: CPointer,
		k: CPointer
	) -> number,
	crypto_secretbox_open_detached: (
		m: CPointer,
		c: CPointer,
		mac: CPointer,
		mlen: number,
		n: CPointer,
		k: CPointer
	) -> number,

	crypto_box_keypair: (pk: CPointer, sk: CPointer) -> number,
	crypto_box_beforenm: (k: CPointer, pk: CPointer, sk: CPointer) -> number,

	crypto_box_easy: (
		c: CPointer,
		m: CPointer,
		mlen: number,
		n: CPointer,
		pk: CPointer,
		sk: CPointer
	) -> number,
	crypto_box_open_easy: (
		m: CPointer,
		c: CPointer,
		clen: number,
		n: CPointer,
		pk: CPointer,
		sk: CPointer
	) -> number,
	crypto_box_detached: (
		c: CPointer,
		mac: CPointer,
		m: CPointer,
		mlen: number,
		n: CPointer,
		pk: CPointer,
		sk: CPointer
	) -> number,
	crypto_box_open_detached: (
		m: CPointer,
		c: CPointer,
		mac: CPointer,
		mlen: number,
		n: CPointer,
		pk: CPointer,
		sk: CPointer
	) -> number,
	crypto_box_easy_afternm: (c: CPointer, m: CPointer, mlen: number, n: CPointer, k: CPointer) -> number,
	crypto_box_open_easy_afternm: (
		m: CPointer,
		c: CPointer,
		clen: number,
		n: CPointer,
		k: CPointer
	) -> number,

	crypto_sign_keypair: (pk: CPointer, sk: CPointer) -> number,
	crypto_sign_ed25519_sk_to_pk: (pk: CPointer, sk: CPointer) -> number,

	crypto_sign_detached: (
		sig: CPointer,
		signatureLengthPointer: CPointer,
		m: CPointer,
		mlen: number,
		sk: CPointer
	) -> number,
	crypto_sign_verify_detached: (sig: CPointer, m: CPointer, mlen: number, pk: CPointer) -> number,

	crypto_generichash_statebytes: () -> number,

	crypto_generichash: (
		out: CPointer,
		outlen: number,
		in_: CPointer,
		inlen: number,
		key: CPointer,
		keylen: number
	) -> number,
	crypto_generichash_init: (state: CPointer, key: CPointer, keylen: number, outlen: number) -> number,
	crypto_generichash_update: (state: CPointer, in_: CPointer, inlen: number) -> number,
	crypto_generichash_final: (state: CPointer, out: CPointer, outlen: number) -> number,

	crypto_hash_sha256: (out: CPointer, in_: CPointer, inlen: number) -> number,
	crypto_hash_sha512: (out: CPointer, in_: CPointer, inlen: number) -> number,

	crypto_auth_keygen: (k: CPointer) -> (),

	crypto_auth: (out: CPointer, in_: CPointer, inlen: number, k: CPointer) -> number,
	crypto_auth_verify: (h: CPointer, in_: CPointer, inlen: number, k: CPointer) -> number,

	crypto_kdf_keygen: (key: CPointer) -> (),

	crypto_kdf_derive_from_key: (
		subkey: CPointer,
		subkeylen: number,
		subkeyId: number,
		ctx: CPointer,
		key: CPointer
	) -> number,

	crypto_pwhash: (
		out: CPointer,
		outlen: number,
		passwd: CPointer,
		passwdlen: number,
		salt: CPointer,
		opslimit: number,
		memlimit: number,
		alg: number
	) -> number,
	crypto_pwhash_str: (
		out: CPointer,
		passwd: CPointer,
		passwdlen: number,
		opslimit: number,
		memlimit: number
	) -> number,
	crypto_pwhash_str_verify: (str: CPointer, passwd: CPointer, passwdlen: number) -> number,
	crypto_pwhash_str_needs_rehash: (str: CPointer, opslimit: number, memlimit: number) -> number,

	randombytes_buf: (buf: CPointer, size: number) -> (),
	randombytes_uniform: (upperBound: number) -> number,

	sodium_memcmp: (b1: CPointer, b2: CPointer, len: number) -> number,
	sodium_memzero: (pnt: CPointer, len: number) -> (),

	sodium_bin2hex: (hex: CPointer, hexMaxlen: number, bin: CPointer, binLen: number) -> CPointer,
	sodium_hex2bin: (
		bin: CPointer,
		binMaxlen: number,
		hex: CPointer,
		hexLen: number,
		ignore: CPointer,
		binLen: CPointer,
		hexEnd: CPointer
	) -> number,

	sodium_base64_encoded_len: (binLen: number, variant: number) -> number,
	sodium_bin2base64: (
		b64: CPointer,
		b64Maxlen: number,
		bin: CPointer,
		binLen: number,
		variant: number
	) -> CPointer,
	sodium_base642bin: (
		bin: CPointer,
		binMaxlen: number,
		b64: CPointer,
		b64Len: number,
		ignore: CPointer,
		binLen: CPointer,
		b64End: CPointer,
		variant: number
	) -> number,
}

return Sys
