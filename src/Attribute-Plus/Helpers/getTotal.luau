return function(tbl): number
	if tbl[1] ~= nil then
		return #tbl
	end

	local c = 0
	for _ in tbl do
		c += 1
	end
	return c :: number
end
