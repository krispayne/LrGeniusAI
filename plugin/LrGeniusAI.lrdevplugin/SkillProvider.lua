--- SkillProvider.lua
-- Skill discovery, parsing, and caching mechanism
-- Manages skills from cross-platform path based on OS

local SkillProvider = {}

-- Cross-platform skills directory path
-- macOS: ~/ .agents/skills/
-- Windows: ~/AppData/Local/LrGeniusAI/.agents/skills/
local SKILLS_DIR = MAC_ENV and LrPathUtils.getStandardFilePath('home') .. "/.agents/skills" or LrPathUtils.getStandardFilePath('home') .. "\\AppData\\Local\\LrGeniusAI\\.agents\\skills"
local cached_skills = nil
local log = LrLog.new("SkillProvider")

--- Parse YAML frontmatter using simple regex
-- @param content string: Full file content
-- @return table: Frontmatter key-value pairs or nil
function SkillProvider.parseFrontmatter(content)
	-- Match content between --- delimiters
	local start = content:match("^%-(.-)%-")
	if not start then
		return nil
	end
	
	local result = {}
	
	-- Parse each key: value pair
	for key, value in start:gmatch("([%w_]+):%s*(.+)") do
		-- Handle array values (comma-separated)
		if value:match(",") then
			local arr = {}
			for v in value:gmatch("[^,]+") do
				table.insert(arr, v:match("^%s*(.-)%s*$"))
			end
			result[key] = arr
		else
			-- Trim whitespace
			result[key] = value:match("^%s*(.-)%s*$")
		end
	end

	-- Handle nested metadata object
	local metadataMatch = content:match("^%-(.-)%-\n\nmetadata:%s*$")
	if metadataMatch then
		local metadataLines = {}
		for line in content:gmatch("metadata:%s*$\n([^\n]+)") do
			local k, v = line:match("([%w_]+):%s*(.+)")
			if k and v then
				metadataLines[k] = v:match("^%s*(.-)%s*$")
			end
		end
		if next(metadataLines) then
			result.metadata = metadataLines
		end
	end

	return result
end

--- Discover all skill files in directory
-- @return table: List of skill tables
function SkillProvider.discoverSkills()
	local dir = LrPathUtils.expandPath(SKILLS_DIR)
	
	-- Check if directory exists
	local dirExists = LrFileUtils.isDirectory(dir)
	if not dirExists then
		log:info("Skills directory not found: " .. SKILLS_DIR)
		cached_skills = {}
		return {}
	end
	
	local files, error = LrFileUtils.listFiles(dir)
	
	if not files then
		log:error("SkillProvider: Failed to list skills directory: " .. tostring(error))
		cached_skills = {error = error or "Unknown error"}
		return {error = error or "Unknown error"}
	end
	
	local skills = {}
	
	for _, filename in ipairs(files) do
		-- Only process .md files
		if filename:match("%.md$") then
			local filepath = dir .. "/" .. filename
			
			local success, content = pcall(function()
				local f = io.open(filepath, "r")
				if not f then return nil end
				local content = f:read("*all")
				f:close()
				return content
			end)
			
			if success and content then
				local frontmatter = SkillProvider.parseFrontmatter(content)
				
				if frontmatter and frontmatter.name then
					-- Validate name format (lowercase, numbers, hyphens only)
					local nameValid = frontmatter.name:match("^[a-z0-9][a-z0-9-]*[a-z0-9]$") or 
									  frontmatter.name:match("^[a-z0-9]$")
					
					if nameValid then
						table.insert(skills, {
							name = frontmatter.name,
							keywords = frontmatter.keywords or {},
							description = frontmatter.description or "",
							scope = frontmatter.scope or "metadata",
							priority = tonumber(frontmatter.priority) or 0,
							filepath = filepath,
							content = content
						 })
					else
						log:warn("Invalid skill name format: " .. tostring(frontmatter.name) .. " in " .. filename)
					end
				end
			else
				log:warn("Failed to read skill file: " .. filename)
			end
		end
	end
	
	-- Sort by priority (descending)
	table.sort(skills, function(a, b)
		return (a.priority or 0) > (b.priority or 0)
	end)
	
	cached_skills = skills
	return skills
end

--- Filter skills by scope
-- @param scope string: "metadata", "all", or nil
-- @return table: Filtered skill list
function SkillProvider.filterByScope(scope)
	if not cached_skills then
		SkillProvider.discoverSkills()
	end
	
	-- Handle error case
	if cached_skills.error then
		return {}
	end
	
	local filtered = {}
	for _, skill in ipairs(cached_skills) do
		if scope == "all" or skill.scope == "metadata" or skill.scope == "all" then
			table.insert(filtered, skill)
		end
	end
	
	return filtered
end

--- Check if a skill's compatibility matches the current environment
-- @param skill table: Skill to check
-- @param targetCompatibility string: Expected compatibility string (e.g., "LrGeniusAI")
-- @return boolean: True if skill is compatible
function SkillProvider.isSkillCompatible(skill, targetCompatibility)
	-- If no target compatibility specified, all skills are compatible
	if not targetCompatibility or targetCompatibility == "" then
		return true
	end

	-- If skill has no compatibility field, it's compatible with everything
	if not skill.compatibility or skill.compatibility == "" then
		return true
	end

	-- Check if target compatibility is mentioned in skill's compatibility field
	-- This allows skills to declare "Designed for LrGeniusAI" or "Requires Python 3.14+"
	return skill.compatibility:lower():find(targetCompatibility:lower(), 1, true) ~= nil
end

--- Filter skills by compatibility
-- @param targetCompatibility string: Expected compatibility string (e.g., "LrGeniusAI")
-- @return table: Filtered skill list containing only compatible skills
function SkillProvider.filterByCompatibility(targetCompatibility)
	if not cached_skills then
		SkillProvider.discoverSkills()
	end
	
	-- Handle error case
	if cached_skills.error then
		return {}
	end
	
	local filtered = {}
	for _, skill in ipairs(cached_skills) do
		if SkillProvider.isSkillCompatible(skill, targetCompatibility) then
			table.insert(filtered, skill)
		end
	end
	
	return filtered
end

--- Get skills filtered by both scope and compatibility
-- @param scope string: "metadata", "all", or nil
-- @param targetCompatibility string: Expected compatibility string
-- @return table: Filtered skill list
function SkillProvider.filterByScopeAndCompatibility(scope, targetCompatibility)
	if not cached_skills then
		SkillProvider.discoverSkills()
	end
	
	-- Handle error case
	if cached_skills.error then
		return {}
	end
	
	local filtered = {}
	for _, skill in ipairs(cached_skills) do
		-- Check scope filter
		local scopeMatch = scope == "all" or skill.scope == "metadata" or skill.scope == "all"
		-- Check compatibility filter
		local compatMatch = SkillProvider.isSkillCompatible(skill, targetCompatibility)
		
		if scopeMatch and compatMatch then
			table.insert(filtered, skill)
		end
	end
	
	return filtered
end

--- Get skill content by name
-- @param name string: Skill name
-- @return table|nil: Skill table or nil
function SkillProvider.getSkillByName(name)
	if not cached_skills then
		SkillProvider.discoverSkills()
	end
	
	-- Handle error case
	if cached_skills.error then
		return nil
	end
	
	for _, skill in ipairs(cached_skills) do
		if skill.name == name then
			return skill
		end
	end
	
	return nil
end

--- Refresh cache (reload from disk)
-- @return table: Refreshed skill list
function SkillProvider.refresh()
	cached_skills = nil
	return SkillProvider.discoverSkills()
end

--- Get cached skills (for UI population)
-- @return table: Cached skill list
function SkillProvider.getCachedSkills()
	if not cached_skills then
		SkillProvider.discoverSkills()
	end
	return cached_skills
end

--- Get all unique compatibility values from discovered skills
-- @return table: List of unique compatibility strings
function SkillProvider.getAvailableCompatibilities()
	if not cached_skills then
		SkillProvider.discoverSkills()
	end

	if cached_skills.error then
		return {}
	end

	local compatibilities = {}
	for _, skill in ipairs(cached_skills) do
		if skill.compatibility and skill.compatibility ~= "" then
			-- Check if already added
			local found = false
			for _, c in ipairs(compatibilities) do
				if c == skill.compatibility then
					found = true
					break
				end
			end
			if not found then
				table.insert(compatibilities, skill.compatibility)
			end
		end
	end

	-- Sort alphabetically
	table.sort(compatibilities)
	
	return compatibilities
end

--- Get skills directory path
-- @return string: Skills directory path
function SkillProvider.getSkillsDirectory()
	return SKILLS_DIR
end

--- Check if skills directory exists
-- @return boolean: True if directory exists
function SkillProvider.directoryExists()
	local dir = LrPathUtils.expandPath(SKILLS_DIR)
	return LrFileUtils.isDirectory(dir)
end

return SkillProvider
