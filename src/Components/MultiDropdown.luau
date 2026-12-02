local Dropdown = require("Components.Dropdown")

local MultiDropdown = {}

function MultiDropdown.new(window, section, config)
	return Dropdown.newMulti(window, section, config)
end

return MultiDropdown
