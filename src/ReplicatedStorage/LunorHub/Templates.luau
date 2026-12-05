local Templates = {
	{
		Id = "basic-script",
		Name = "Basic Script",
		Description = "A clean server-side Luau starting point.",
		Category = "Script",
		FileName = "Main.server.lua",
		Code = "-- Lunor Hub | Basic Script\n\nlocal Players = game:GetService(\"Players\")\n\nPlayers.PlayerAdded:Connect(function(player)\n\tprint(string.format(\"Welcome, %s!\", player.Name))\nend)\n",
	},
	{
		Id = "local-script",
		Name = "LocalScript",
		Description = "A client script with safe service references.",
		Category = "Client",
		FileName = "Main.client.lua",
		Code = "-- Lunor Hub | LocalScript\n\nlocal Players = game:GetService(\"Players\")\nlocal player = Players.LocalPlayer\n\nprint(\"Client ready for\", player.Name)\n",
	},
	{
		Id = "module-script",
		Name = "ModuleScript",
		Description = "A reusable module with a small public API.",
		Category = "Module",
		FileName = "Module.luau",
		Code = "local Module = {}\n\nfunction Module.Init()\n\t-- Add reusable behavior here.\nend\n\nreturn Module\n",
	},
	{
		Id = "ui-system",
		Name = "UI System",
		Description = "A small, reusable Roblox UI controller.",
		Category = "UI",
		FileName = "UIController.luau",
		Code = "local UIController = {}\n\nfunction UIController.Create(parent)\n\tlocal screen = Instance.new(\"ScreenGui\")\n\tscreen.Name = \"AppUI\"\n\tscreen.ResetOnSpawn = false\n\tscreen.Parent = parent\n\treturn screen\nend\n\nreturn UIController\n",
	},
	{
		Id = "configuration",
		Name = "Configuration",
		Description = "A typed configuration table with defaults.",
		Category = "Config",
		FileName = "Config.luau",
		Code = "-- Keep configuration values together and validate them at startup.\nlocal Config = {\n\tDebug = false,\n\tMaxPlayers = 24,\n\tSaveInterval = 60,\n}\n\nreturn table.freeze(Config)\n",
	},
	{
		Id = "utility-module",
		Name = "Utility Module",
		Description = "Useful small helpers, ready to extend.",
		Category = "Utility",
		FileName = "Utilities.luau",
		Code = "local Utilities = {}\n\nfunction Utilities.Clamp(value, minimum, maximum)\n\treturn math.max(minimum, math.min(maximum, value))\nend\n\nfunction Utilities.IsFiniteNumber(value)\n\treturn typeof(value) == \"number\" and value == value and math.abs(value) < math.huge\nend\n\nreturn Utilities\n",
	},
}

function Templates.GetAll()
	return table.clone(Templates)
end

function Templates.Find(id)
	for _, template in ipairs(Templates) do
		if template.Id == id then
			return template
		end
	end
	return nil
end

return Templates
