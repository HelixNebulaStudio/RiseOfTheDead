local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modItemModifierClass = shared.require(game.ReplicatedStorage.Library.ItemModifierClassRotd);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);

local STATUS_ID = "Radioactive";
local ACTIVATION_DURATION = 5;
local COOLDOWN_DURATION = 30;
local STATUS_DURATION = 3;
local RPM_CHANCE_SCALE = 60;
local MIN_PROC_CHANCE = 0.05;
local MAX_PROC_CHANCE = 1;

local modifierPackage = {
	Name = "Radioactive Splatter";
	
	Tags = {};
	Binds = {};
};
--==

function modifierPackage.Update(modifier: ItemModifierInstance)
	modItemModifierClass.AddTierDamage(modifier);

	
	local rLayerInfo = modItemModifierClass.Library.calculateLayer(modifier, "R");
	local rValue, rTweakVal = rLayerInfo.Value, rLayerInfo.TweakValue;
	if rTweakVal then
		rValue = rValue + rTweakVal;
	end
		
	local sLayerInfo = modItemModifierClass.Library.calculateLayer(modifier, "S");
	local sValue, sTweakVal = sLayerInfo.Value, sLayerInfo.TweakValue;
	if sTweakVal then
		sValue = sValue + sTweakVal;
	end

	modifier.Properties.Reduction = rValue;
	modifier.Properties.Radius = sValue;
end

local function isActive(modifier: ItemModifierInstance): boolean
	local activeUntil = modifier.Properties.ActiveUntil;
	return activeUntil ~= nil and workspace:GetServerTimeNow() < activeUntil;
end

local function getProcChance(rpm: number?): number
	rpm = math.max(rpm or 60, 1);
	return math.clamp(RPM_CHANCE_SCALE / rpm, MIN_PROC_CHANCE, MAX_PROC_CHANCE);
end

if RunService:IsServer() then
	local modProjectile = shared.require(game.ReplicatedStorage.Library.Projectile);

	local function spawnRadioactivePuddle(
		modifier: ItemModifierInstance,
		characterClass: CharacterClass,
		targetCharacterClass: CharacterClass,
		targetPart: BasePart?,
		damage: number
	)
		local targetRootPart = targetCharacterClass.RootPart or targetPart;
		if targetRootPart == nil then return end;

		local originPos = targetRootPart.Position + Vector3.new(0, 2, 0);
		local origin = CFrame.new(originPos);

		local randomDir = Vector3.new(math.random(-100, 100)/100, 0, math.random(-100, 100)/100);
		if randomDir.Magnitude < 0.1 then
			randomDir = Vector3.new(1, 0, 0);
		end
		local velocity = (randomDir.Unit + Vector3.new(0, 0.5, 0)) * math.random(10, 20);

		local toolHandler = modifier.WieldComp and modifier.WieldComp.ToolHandler;
		local projectileInstance: ProjectileInstance = modProjectile.fire("radioactivepuddle", {
			OriginCFrame = origin;
			SpreadDirection = Vector3.new(0, 1, 0);
			CharacterClass = characterClass;
			ToolHandler = toolHandler;
			Properties = {
				Damage = damage;

				Reduction = modifier.Properties.Reduction;
				MaxRadius = modifier.Properties.Radius; 
			};
		});

		modProjectile.serverSimulate(projectileInstance, {
			Velocity = velocity;
		});
	end

	function modifierPackage.Binds.WeaponShotDamageDataNew(modifier: ItemModifierInstance, damageData: DamageData)
		if not isActive(modifier) then return end;
		if damageData._RadModProcessed then return end;
		damageData._RadModProcessed = true;

		local damageTo: EntityClass? = damageData.DamageTo;
		if damageTo == nil then return end;

		if damageData.ToolHandler == nil or modifier.EquipmentClass ~= damageData.ToolHandler.EquipmentClass then
			return;
		end

		if modifier.WieldComp == nil or modifier.WieldComp.CompOwner == nil then return end;
		local characterClass: CharacterClass = modifier.WieldComp.CompOwner :: CharacterClass;

		local targetHealthComp: HealthComp? = damageTo.HealthComp;
		if targetHealthComp == nil or targetHealthComp.IsDead then return end;
		if not targetHealthComp:CanTakeDamageFrom(characterClass) then return end;

		local targetClass: EntityClass = targetHealthComp.CompOwner;
		local statusComp: StatusComp? = targetClass.StatusComp;
		if statusComp == nil then return end;

		local configurations = modifier.EquipmentClass and modifier.EquipmentClass.Configurations;
		if configurations == nil then return end;

		local chance = getProcChance(configurations.Rpm);
		if math.random() > chance then return end;

		local now = workspace:GetServerTimeNow();
		local damage = configurations.PreModDamage or 1;

		local statusClass: StatusClassInstance? = statusComp:GetOrDefault(STATUS_ID);
		if statusClass then
			statusClass.Expires = now + STATUS_DURATION;
			statusClass.Duration = STATUS_DURATION;
			
		else
			statusComp:Apply(STATUS_ID, {
				Expires = now + STATUS_DURATION;
				Duration = STATUS_DURATION;
				ApplyBy = characterClass;
				Values = {
					Reduction = modifier.Properties.Reduction;
					StorageItemBy = modifier.EquipmentClass and modifier.EquipmentClass.StorageItem;
					TargetPart = damageData.TargetPart;
					_ToolHandler = modifier.WieldComp and modifier.WieldComp.ToolHandler;
				};
			});
		end

		local targetCharacterClass = targetClass :: CharacterClass;
		spawnRadioactivePuddle(modifier, characterClass, targetCharacterClass, damageData.TargetPart, damage);
	end

	function modifierPackage.Binds.WeaponShotProjectileNew(modifier: ItemModifierInstance, projectile: ProjectileInstance)
		if not isActive(modifier) then return end;
		local projectilePart = projectile.Part;

		projectilePart.Color = Color3.fromRGB(255, 83, 146);
		projectilePart.Material = Enum.Material.Neon;
		if projectilePart:IsA("MeshPart") then
			projectilePart.TextureID = "";
		end

		local bulletTracer = projectilePart:FindFirstChild("BulletTracer");
		if bulletTracer then
			bulletTracer.Color = ColorSequence.new(Color3.fromRGB(255, 83, 146));
		end
	end

	function modifierPackage.Binds.WeaponTriggerSpecial(modifier: ItemModifierInstance)
		local now = workspace:GetServerTimeNow();
		local cooldownUntil = modifier.Properties.CooldownUntil;
		if cooldownUntil and now < cooldownUntil then return end;
		local activeUntil = modifier.Properties.ActiveUntil;
		if activeUntil and now < activeUntil then return end;

		modifier.Properties.ActiveUntil = now + ACTIVATION_DURATION;
		modifier.Properties.CooldownUntil = now + ACTIVATION_DURATION + COOLDOWN_DURATION;
		modifier:Sync({"ActiveUntil"; "CooldownUntil"});

		local equipmentClass = modifier.EquipmentClass;
		local storageItem = equipmentClass and equipmentClass.StorageItem;
		if storageItem then
			storageItem:SetValues("AT", modSyncTime.GetTime());
			storageItem:Sync({"AT"});
		end
	end

elseif RunService:IsClient() then

	function modifierPackage.Binds.WeaponRenderStepped(modifier: ItemModifierInstance, ...)
		if modifier.Enabled == false then return end;

		local toolHandler: ToolHandlerInstance, toolStatusHud: anydict = ...;

		if toolStatusHud.Radioactive == nil then
			toolStatusHud.Radioactive = {
				ModifierId = modifier.Id;
				ModItemId = "radmod";
				Order = 1;
				Text = "";
			};
		end

		local hudData = toolStatusHud.Radioactive;
		local now = workspace:GetServerTimeNow();
		local activeUntil = modifier.Properties.ActiveUntil;
		local cooldownUntil = modifier.Properties.CooldownUntil;

		if activeUntil and now < activeUntil then
			local activeLeft = activeUntil - now;
			hudData.Rays = true;
			hudData.Glow = true;
			hudData.KeyString = nil;
			hudData.Text = `{math.ceil(activeLeft)}s`;
			hudData.ColorPercent = math.clamp(activeLeft / ACTIVATION_DURATION, 0, 1);
		elseif cooldownUntil and now < cooldownUntil then
			local cooldownLeft = cooldownUntil - now;
			hudData.Rays = false;
			hudData.Glow = nil;
			hudData.KeyString = nil;
			hudData.Text = `{math.ceil(cooldownLeft)}s`;
			hudData.ColorPercent = 1 - math.clamp(cooldownLeft / COOLDOWN_DURATION, 0, 1);
		else
			hudData.Rays = false;
			hudData.Glow = true;
			hudData.KeyString = "KeyToggleSpecial";
			hudData.Text = "Ready";
			hudData.ColorPercent = 1;
		end
	end

end

function modifierPackage.Binds.ApplyWeaponShotTracerColor(modifier: ItemModifierInstance)
	if isActive(modifier) then
		return Color3.fromRGB(255, 83, 146);
	end
	return;
end

return modifierPackage;
