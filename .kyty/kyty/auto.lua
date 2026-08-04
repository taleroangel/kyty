-- Cargo.toml exists
if not kyty.fs.is_file("Cargo.toml") then
	return false
end

-- Read Cargo.toml
local str, _ = kyty.fs.read_to_string("Cargo.toml")
if not str then
	return false
end

-- Contains `name = "kyty"`
return (string.find(str, 'name = "kyty"') ~= nil)
