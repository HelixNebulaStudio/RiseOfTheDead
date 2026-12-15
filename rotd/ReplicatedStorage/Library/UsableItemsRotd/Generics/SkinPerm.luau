local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
local modColorsLibrary = shared.require(game.ReplicatedStorage.Library.ColorsLibrary);
local modSkinsLibrary = shared.require(game.ReplicatedStorage.Library.SkinsLibrary);
local modItemUnlockablesLibrary = shared.require(game.ReplicatedStorage.Library.ItemUnlockablesLibrary);
local modItemSkinsLibrary = shared.require(game.ReplicatedStorage.Library.ItemSkinsLibrary);
local modCustomizationData = shared.require(game.ReplicatedStorage.Library.CustomizationData);
local modClientGuis = shared.require(game.ReplicatedStorage.PlayerScripts.ClientGuis);

local UsablePreset = shared.require(game.ReplicatedStorage.Library.UsableItems.UsablePreset).new();

function UsablePreset:ClientUse(storageItem)
	local skinPermWindow = modClientGuis.getWindow("SkinPerm");
	skinPermWindow:Open(storageItem);

	return false; -- skip invoke ServerUse
end

--== MARK: Server
if RunService:IsClient() then return UsablePreset; end;

function UsablePreset.HasSkinPermanent(storageItem, skinId, skinColor)
	local unlockedSkins = storageItem:GetValues("Skins") or {};

	local skinIdColor = `{skinId}{skinColor and "#"..skinColor or ""}`;
	return table.find(unlockedSkins, skinIdColor) ~= nil;
end

function UsablePreset.AddSkinPermanent(storageItem, skinId, skinColor)
	local unlockedSkins = storageItem:GetValues("Skins") or {};

	local skinIdColor = `{skinId}{skinColor and "#"..skinColor or ""}`;
	if table.find(unlockedSkins, skinIdColor) == nil then
		table.insert(unlockedSkins, skinIdColor);
	end

	for a=1, #unlockedSkins do
		unlockedSkins[a] = tostring(unlockedSkins[a]);
	end

	storageItem:SetValues("ActiveSkin", skinIdColor);
	storageItem:SetValues("Skins", unlockedSkins);

	if skinColor ~= nil then
		local serialized = storageItem:GetValues("_Customs");
		if serialized then
			local designPacket = modCustomizationData.Deserialize(serialized);
			local allPlan = designPacket.Plans["[All]"];
			if allPlan then
				allPlan.Color = nil;
				storageItem:SetValues("_Customs", modCustomizationData.Serialize(designPacket.Plans, designPacket.Layers));
			end
		end
	end

	storageItem:Sync({"ActiveSkin"; "Skins"; "_Customs";});
end

function UsablePreset:ServerUse(player, storageItem, packet)
	local profile = shared.modProfile:Get(player);
	
	local skinPermStorageItem, storage = shared.modStorage.FindIdFromStorages(storageItem.ID, player);
	local targetStorageItem, _ = shared.modStorage.FindIdFromStorages(packet.TargetStorageItem.ID, player);
	
	local returnPacket = {};
	
	if targetStorageItem == nil then
		returnPacket.Success = false;
		returnPacket.FailMsg = "Missing Target Item";
		return returnPacket;
		
	end

	local skinPermItemLib = modItemsLibrary:Find(skinPermStorageItem.ItemId);
	if skinPermItemLib.PatPerm ~= true and skinPermItemLib.TargetItemId ~= targetStorageItem.ItemId then
		returnPacket.Success = false;
		returnPacket.FailMsg = "Incompatible item";
		return returnPacket;
	end
	
	local permType = nil;
	local permLib = modItemUnlockablesLibrary:Find(skinPermItemLib.Id);

	if permLib then
		permType = "Clothing";

	elseif modItemSkinsLibrary:GetItemSkinId(targetStorageItem.ItemId, skinPermItemLib.Id) then
		permLib = modItemSkinsLibrary:GetItemSkinId(targetStorageItem.ItemId, skinPermItemLib.Id);
		permType = "Tool";

	elseif modItemSkinsLibrary:Find(skinPermItemLib.Id) then
		permLib = modItemSkinsLibrary:Find(skinPermItemLib.Id);
		permType = "Tool";

	else
		permLib = modSkinsLibrary.GetByName(skinPermItemLib.SkinPerm)
		if permLib then
			permType = "Tool";
		end
	end
	
	if permType == nil then
		returnPacket.Success = false;
		returnPacket.FailMsg = "Skin unavailable";
		return returnPacket;
	end

	local skinColor = skinPermStorageItem:GetValues("Color");
	local skinId = permLib.Id;

	if self.HasSkinPermanent(targetStorageItem, skinId, skinColor) then
		returnPacket.Success = false;
		returnPacket.FailMsg = "Skin is already unlocked on item.";
		return returnPacket;
	end
	self.AddSkinPermanent(targetStorageItem, skinId, skinColor);

	
	task.spawn(function()
		if permType == "Clothing" then
			local activeSave = profile:GetActiveSave();
			activeSave.AppearanceData:Update(activeSave.Clothing);

		elseif permType == "Tool" then

		end
	end)

	returnPacket.Success = true;
	storage:Remove(skinPermStorageItem.ID, 1);
	shared.Notify(player, `{skinPermItemLib.Name}{skinColor and "#"..skinColor or ""} has been applied to your {targetStorageItem.Library.Name}.`, "Reward");
	
	return returnPacket;
end
	

return UsablePreset;