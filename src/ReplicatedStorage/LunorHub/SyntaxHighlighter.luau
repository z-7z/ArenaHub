local SyntaxHighlighter = {}

local COLORS = {
	keyword = "#C792EA",
	builtin = "#82AAFF",
	string = "#C3E88D",
	number = "#F78C6C",
	comment = "#687078",
	operator = "#89DDFF",
}

local function makeSet(words)
	local set = {}
	for _, word in ipairs(string.split(words, " ")) do
		set[word] = true
	end
	return set
end

local KEYWORDS = makeSet("and break do else elseif end false for function if in local nil not or repeat return then true until while continue export type")
local BUILTINS = makeSet("game workspace script task Instance Vector2 Vector3 CFrame Color3 UDim2 Enum math string table pairs ipairs typeof require print warn assert error pcall xpcall select unpack setmetatable getmetatable")

local function escape(value)
	return (value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function span(value, kind)
	return '<font color="' .. COLORS[kind] .. '">' .. escape(value) .. "</font>"
end

local function highlightLine(line, inBlockComment)
	local chunks = {}
	local index = 1
	while index <= #line do
		if inBlockComment then
			local finish = line:find("]]", index, true)
			if not finish then
				table.insert(chunks, span(line:sub(index), "comment"))
				return table.concat(chunks), true
			end
			table.insert(chunks, span(line:sub(index, finish + 1), "comment"))
			index = finish + 2
			inBlockComment = false
		elseif line:sub(index, index + 3) == "--[[" then
			local finish = line:find("]]", index + 4, true)
			if not finish then
				table.insert(chunks, span(line:sub(index), "comment"))
				return table.concat(chunks), true
			end
			table.insert(chunks, span(line:sub(index, finish + 1), "comment"))
			index = finish + 2
		elseif line:sub(index, index + 1) == "--" then
			table.insert(chunks, span(line:sub(index), "comment"))
			break
		else
			local char = line:sub(index, index)
			if char == "'" or char == '"' or char == "`" then
				local start = index
				index += 1
				while index <= #line do
					local current = line:sub(index, index)
					if current == "\\" then
					index += 2
				elseif current == char then
					index += 1
					break
				else
					index += 1
				end
			end
				table.insert(chunks, span(line:sub(start, math.min(index - 1, #line)), "string"))
			elseif char:match("%d") then
				local token = line:sub(index):match("^%d[%w_%.]*") or char
				table.insert(chunks, span(token, "number"))
				index += #token
			elseif char:match("[%a_]") then
				local token = line:sub(index):match("^[%a_][%w_]*") or char
				local kind = KEYWORDS[token] and "keyword" or (BUILTINS[token] and "builtin" or nil)
				table.insert(chunks, kind and span(token, kind) or escape(token))
				index += #token
			elseif char:match("[%+%-%*/%%%^#=<>~]") then
				table.insert(chunks, span(char, "operator"))
				index += 1
			else
				table.insert(chunks, escape(char))
				index += 1
			end
		end
	end
	return table.concat(chunks), inBlockComment
end

function SyntaxHighlighter.Highlight(source)
	local lines = string.split(tostring(source or ""), "\n")
	local output = table.create(#lines)
	local inBlockComment = false
	for index, line in ipairs(lines) do
		output[index], inBlockComment = highlightLine(line, inBlockComment)
	end
	return table.concat(output, "\n")
end

return SyntaxHighlighter
