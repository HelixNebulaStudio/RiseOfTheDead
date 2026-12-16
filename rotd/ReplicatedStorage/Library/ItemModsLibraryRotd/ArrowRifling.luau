local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modItemModifierClass = shared.require(game.ReplicatedStorage.Library.ItemModifierClassRotd);

local modifierPackage = {
	Name = "Arrow Rifling";
	
	Tags = {};
	Binds = {};
};
--==

local MIN_DISTANCE = 100;

function modifierPackage.Update(modifier: ItemModifierInstance)
	if modifier.EquipmentClass == nil then return end;
	modItemModifierClass.AddTierDamage(modifier);

	local layerInfo = modItemModifierClass.Library.calculateLayer(modifier, "D");
	local value, tweakVal = layerInfo.Value, layerInfo.TweakValue;
	if tweakVal then
		value = value + tweakVal;
	end

	modifier.Properties.DamagePerUnit = value;
end

if RunService:IsServer() then

	function modifierPackage.Binds.WeaponShotDamageDataNew(modifier: ItemModifierInstance, damageData: DamageData)
		if modifier.EquipmentClass == nil then return end;
		if damageData.ToolHandler == nil or modifier.EquipmentClass ~= damageData.ToolHandler.EquipmentClass then
			return;
		end

		local projectile = damageData.Projectile;
		if projectile == nil then return end;

		local targetPart = damageData.TargetPart;
		if targetPart == nil then return end;

		local originCFrame = projectile.OriginCFrame;
		if originCFrame == nil then return end;

		local distance = (targetPart.Position - originCFrame.Position).Magnitude;
		if distance < MIN_DISTANCE then return end;

		local modifierDmgLvl = modifier.Properties.DamagePerUnit or 0;
		if modifierDmgLvl <= 0 then return end;

		local configurations = modifier.EquipmentClass.Configurations;
		local preModDamage = configurations.PreModDamage or configurations.Damage or 0;

		local additionalDmg = (distance / 100) * (preModDamage * modifierDmgLvl);

		damageData.Damage = damageData.Damage + additionalDmg;
	end

end

return modifierPackage;
