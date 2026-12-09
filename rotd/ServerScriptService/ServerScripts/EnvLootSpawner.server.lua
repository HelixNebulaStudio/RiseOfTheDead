local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
shared.waitForIgnition();
--==
local CollectionService = game:GetService("CollectionService");

local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);

local modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDrops);
local modServerManager = shared.require(game.ServerScriptService.ServerLibrary.ServerManager);

--== Script;

while true do
	task.wait(math.random(60, 300));

	if modServerManager.PrivateServerOwnerId or modServerManager.AccessCode then
		task.wait(10);
		continue;
	end

	local spawnAtts = CollectionService:GetTagged("LootSpawn");

	local lootSpawnPart = workspace:FindFirstChild("LootSpawns");
	if lootSpawnPart then
		for _, att in pairs(lootSpawnPart:GetChildren()) do
			if not att:IsA("Attachment") then continue end;
			table.insert(spawnAtts, att);
		end
	end

	if #spawnAtts <= 0 then continue end;

	local pickedSpawnAtt = spawnAtts[math.random(1, #spawnAtts)];
	if pickedSpawnAtt == nil or not pickedSpawnAtt:IsA("Attachment") then continue end;
	
	local dropTable = modRewardsLibrary:Find("loot"..pickedSpawnAtt.Name);
	if dropTable == nil then continue end;
	
	local spawnCf = pickedSpawnAtt.WorldCFrame;
	local itemDrop = modItemDrops.ChooseDrop(dropTable);
	if itemDrop then
		local dropPrefab, interactable = modItemDrops.spawn{
			ItemId = itemDrop.ItemId;
			Quantity = itemDrop.Quantity;
			SpawnCFrame = spawnCf;
			DespawnDuration = 300;
			SharedDrop = true;
		};
	end

end