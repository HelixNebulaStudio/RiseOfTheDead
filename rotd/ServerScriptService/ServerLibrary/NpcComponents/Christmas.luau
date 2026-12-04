local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--== Script;
local Component = {};
Component.ClassName = "NpcComponent";
Component.__index = Component;

function Component.new(npcClass: NpcClass)
	local self = {
		NpcClass = npcClass;
	};
	
	setmetatable(self, Component);
	return self;
end

function Component:Setup(npcClass: NpcClass)
	npcClass = npcClass or self.NpcClass;

	local npcChar = npcClass.Character;
	if npcChar.Name == "Mr. Klaws" then return end;
	if npcChar.Name == "Wraith" then return end;
	if npcChar.Name == "Witherer" then return end;
	if npcChar.Name == "Vein Of Nekron" then return end;

	if math.random(1, 10) ~= 1 then return end;

	local prefabs = game.ServerStorage.Prefabs:FindFirstChild("NpcChristmas");
	if prefabs == nil then
		Debugger:Warn(`Missing NpcChristmas prefab folder.`);
		return;
	end

	local hairPrefabs = {};
	for _, hatName in ipairs({"SantaHat"; "Cartoony Santa"; "santahat"}) do
		local hatPrefab = prefabs:FindFirstChild(hatName);
		if hatPrefab == nil then continue end;
		table.insert(hairPrefabs, hatPrefab);
	end
	if #hairPrefabs <= 0 then
		Debugger:Warn(`NpcChristmas has no santa hat prefabs.`);
		return;
	end

	local hair = hairPrefabs[math.random(1, #hairPrefabs)]:Clone();
	hair.Parent = npcChar;
	
	npcClass.Properties.SantaHat = true;
end

return Component;