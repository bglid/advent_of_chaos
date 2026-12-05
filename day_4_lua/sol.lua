local function create_set(line, instr_set, pattern_len)
	for index = 1, #line do
		local value = line:sub(index, index)
		if not instr_set[value] and value ~= "?" then
			-- add to set
			instr_set[value] = true
			pattern_len = pattern_len + 1
		end
	end
	return instr_set, pattern_len
end

local function mod_exhaustive_comp(outer_idx, valid, line, instr_pattern)
	-- iterating given the *updated index* ugh over the chars...
	for inner_idx = 1, #line do
		local pos = ((inner_idx - 1) % outer_idx + 1)
		local value = line:sub(inner_idx, inner_idx)
		if value ~= "?" then
			if instr_pattern[pos] == nil then
				instr_pattern[pos] = value
				valid = true
				-- else double check they match
			elseif instr_pattern[pos] ~= value then
				-- need to reset
				valid = false
				break
			end
		end
	end
	return valid
end

local function main()
	if #arg < 1 then
		io.stderr:write("WRONG!\nUsage: lua sol.lua <path>.txt\n")
		os.exit(1)
	end

	local path = arg[1]

	local f = assert((io.open(path, "r")), "error opening file")
	local line = f:read("*a"):gsub("[\r\n]", "")
	local res = 0

	-- can't automatically get length of a set (table) in lua, need second map
	local instr_set = {}
	local pattern_len = 0
	instr_set, pattern_len = create_set(line, instr_set, pattern_len)

	-- this is getting the unique chars
	for index = pattern_len, #line do
		if pattern_len == 0 then
			res = res + 1
			break
		end
		local instr_pattern = {}
		local valid = true
		-- update valid according to comp
		valid = mod_exhaustive_comp(index, valid, line, instr_pattern)

		if valid then
			pattern_len = index
			res = res + pattern_len
			break
		end
	end

	print(string.format("total: %d\n-----", res))
	f:close()
end

main()
