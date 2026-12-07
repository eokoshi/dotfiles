local MIME = "image/tiff"

local M = {}

function M:fetch(job)
	return ya.co(function()
		local updates = {}
		for _, file in ipairs(job.files) do
			if file.cha.is_dummy then
				coroutine.yield(file, { retry = true })
			elseif coroutine.yield(file, { mime = MIME }) then
				updates[file.url] = MIME
			end
		end

		if next(updates) then
			ya.emit("update_mimes", { updates = updates })
		end
	end)
end

return M
