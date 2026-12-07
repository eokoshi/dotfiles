local WIDTH = 400
-- Extensions whose mime we answer ourselves (all TIFF-based scanner formats).
local EXTS = { "svs", "ndpi", "tiff" }

-- /tmp + mtime hash: survives restarts, refreshes when the slide changes.
local function path(job)
	local stamp = ya.hash(string.format("%s//%d", tostring(job.file.path), math.floor(job.file.cha.mtime or 0)))
	return string.format("/tmp/yazi-wsi-%s.png", stamp)
end

local function convert(job, out)
	local output, err = Command("vips"):arg({ "thumbnail", tostring(job.file.path), out, tostring(WIDTH) }):output()
	if not output then
		return Err("Failed to start `vips`: %s", err)
	elseif not output.status.success then
		return Err("vips thumbnail failed: %s", output.stderr)
	end
end

local M = {}

-- Answer the mime for slide formats ourselves, in front of the builtin
-- `mime.local` fetcher, so yazi never spawns `file` for them (tens of seconds
-- per directory over the NAS).
function M:setup()
	for _, ext in ipairs(EXTS) do
		rt.plugin.fetchers:insert(1, { url = "*." .. ext, run = "wsi-preview.mime", prio = "high", group = "mime" })
	end
end

function M:peek(job)
	local out = path(job)
	if not fs.cha(Url(out)) then
		Command("find"):arg({ "/tmp", "-maxdepth", "1", "-name", "yazi-wsi-*.png", "-mtime", "+7", "-delete" }):spawn()
		local err = convert(job, out)
		if err then return ya.preview_widget(job, err) end
	end

	local _, err = ya.image_show(Url(out), job.area)
	ya.preview_widget(job, err)
end

function M:seek() end

return M
