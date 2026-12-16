local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modItemModifierClass = shared.require(game.ReplicatedStorage.Library.ItemModifierClassRotd);

local modifierPackage = {
	Name = "Bow Featherstep";
	
	Tags = {};
	Binds = {};
};
--==

function modifierPackage.Update(modifier: ItemModifierInstance)
	local durationInfo = modItemModifierClass.Library.calculateLayer(modifier, "D");
	local durationValue, durationTweak = durationInfo.Value, durationInfo.TweakValue;
	if durationTweak then
		durationValue = durationValue + durationTweak;
	end

	local cooldownInfo = modItemModifierClass.Library.calculateLayer(modifier, "CD");
	local cooldownValue, cooldownTweak = cooldownInfo.Value, cooldownInfo.TweakValue;
	if cooldownTweak then
		cooldownValue = cooldownValue - cooldownTweak;
	end

	modifier.Properties.HoverDuration = math.max(durationValue, 0);
	modifier.Properties.CooldownDuration = math.max(cooldownValue, 0);
end

if RunService:IsClient() then

	local localPlayer = game.Players.LocalPlayer;

	local BODY_VELOCITY_KEY = "bowfeatherstep";
	local HOVER_HEIGHT = 12;
	local HOVER_RAY_DISTANCE = 16;
	local HOVER_SPEED = 4;
	local HOVER_MAX_SPEED = 16;
	local HOVER_DEADZONE = 0.5;

	local modData;
	local modifierStates = {};

	local function getCharacterProperties()
		if modData == nil then
			modData = shared.require(localPlayer:WaitForChild("DataModule") :: ModuleScript);
		end
		local modCharacter = modData:GetModCharacter();
		return modCharacter and modCharacter.CharacterProperties or nil;
	end

	local function getState(modifier: ItemModifierInstance)
		local state = modifierStates[modifier];
		if state == nil then
			state = {
				IsFocused = false;
				HoverEndTime = nil;
				CooldownTick = nil;
				Connection = nil;
				JumpConnection = nil;
				JumpHumanoid = nil;
			};
			modifierStates[modifier] = state;
		end
		return state;
	end

	local function stopHover(modifier: ItemModifierInstance)
		local state = modifierStates[modifier];
		if state == nil then return end;

		if state.Connection then
			state.Connection:Disconnect();
			state.Connection = nil;
		end

		local characterProperties = getCharacterProperties();
		if characterProperties then
			characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
		end
	end

	local function startHover(modifier: ItemModifierInstance)
		local state = getState(modifier);
		stopHover(modifier);

		local characterClass: CharacterClass? = modifier.WieldComp and modifier.WieldComp.CompOwner :: CharacterClass;
		if characterClass == nil then return end;

		local characterProperties = getCharacterProperties();
		if characterProperties == nil then return end;

		local character = characterClass.Character;
		if character == nil then return end;

		local rayParams = RaycastParams.new();
		rayParams.FilterType = Enum.RaycastFilterType.Exclude;
		rayParams.FilterDescendantsInstances = {character};
		rayParams.IgnoreWater = true;

		local hoverEndTime = state.HoverEndTime;
		if hoverEndTime == nil then
			hoverEndTime = workspace:GetServerTimeNow() + (modifier.Properties.HoverDuration or 0);
			state.HoverEndTime = hoverEndTime;
		end

		local connection = RunService.Heartbeat:Connect(function()
			local curTime = workspace:GetServerTimeNow();

			if modifier.Enabled == false then
				stopHover(modifier);
				state.HoverEndTime = nil;
				state.CooldownTick = curTime + (modifier.Properties.CooldownDuration or 0);
				state.IsFocused = false;
				return;
			end

			if curTime >= hoverEndTime then
				stopHover(modifier);
				state.HoverEndTime = nil;
				state.CooldownTick = curTime + (modifier.Properties.CooldownDuration or 0);
				return;
			end

			local characterProperties = getCharacterProperties();
			if characterProperties == nil then return end;

			if state.IsFocused ~= true then
				characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
				return;
			end

			local rootPart = characterClass.RootPart;
			if rootPart == nil or rootPart.Anchored then
				characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
				return;
			end

			local humanoid = characterClass.Humanoid;
			if humanoid == nil or humanoid.Sit or humanoid.PlatformStand then
				characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
				return;
			end

			local healthComp = characterClass.HealthComp;
			if healthComp and healthComp.IsDead then
				stopHover(modifier);
				state.HoverEndTime = nil;
				state.CooldownTick = curTime + (modifier.Properties.CooldownDuration or 0);
				state.IsFocused = false;
				return;
			end

			local character = characterClass.Character;
			if character == nil then
				characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
				return;
			end
			rayParams.FilterDescendantsInstances = {character};

			local origin = rootPart.Position;
			local rayResult = workspace:Raycast(origin, Vector3.new(0, -HOVER_RAY_DISTANCE, 0), rayParams);

			local targetY;
			if rayResult then
				targetY = rayResult.Position.Y + HOVER_HEIGHT;
			else
				targetY = origin.Y;
			end

			local errorY = targetY - origin.Y;
			local desiredYVelocity;
			if math.abs(errorY) > HOVER_DEADZONE then
				desiredYVelocity = math.clamp(errorY * HOVER_SPEED, -HOVER_MAX_SPEED, HOVER_MAX_SPEED);
			else
				desiredYVelocity = 0;
			end

			local charBodyVelocity = characterProperties.BodyVelocity;
			charBodyVelocity:Set(BODY_VELOCITY_KEY, {
				Velocity = Vector3.new(0, desiredYVelocity, 0);
				MaxForce = Vector3.new(0, characterProperties.BaseBodyMaxForce, 0);
			}, charBodyVelocity.Priority.ControllableStatus);
		end);

		state.Connection = connection;
	end

	local function tryStartHover(modifier: ItemModifierInstance)
		local state = getState(modifier);
		local curTime = workspace:GetServerTimeNow();

		if state.HoverEndTime and curTime < state.HoverEndTime then
			return;
		end

		if state.CooldownTick and curTime < state.CooldownTick then return end;

		local equipmentClass: EquipmentClass? = modifier.EquipmentClass;
		local properties = equipmentClass and equipmentClass.Properties;
		if properties 
		and (properties.Ammo and properties.Ammo <= 0) 
		and (properties.MaxAmmo and properties.MaxAmmo) <= 0 then return end;

		local hoverDuration = modifier.Properties.HoverDuration or 0;
		if hoverDuration <= 0 then return end;

		state.CooldownTick = nil;
		state.HoverEndTime = curTime + hoverDuration;
		startHover(modifier);
	end

	local function ensureJumpConnection(modifier: ItemModifierInstance)
		local state = getState(modifier);

		local characterClass: CharacterClass? = modifier.WieldComp and modifier.WieldComp.CompOwner :: CharacterClass;
		local humanoid = characterClass and characterClass.Humanoid;

		if humanoid == nil then
			if state.JumpConnection then
				state.JumpConnection:Disconnect();
				state.JumpConnection = nil;
				state.JumpHumanoid = nil;
			end
			return;
		end

		if state.JumpHumanoid == humanoid and state.JumpConnection then
			return;
		end

		if state.JumpConnection then
			state.JumpConnection:Disconnect();
		end

		state.JumpHumanoid = humanoid;
		state.JumpConnection = humanoid.Jumping:Connect(function()
			if modifier.Enabled == false then return end;
			tryStartHover(modifier);
		end);
	end

	function modifierPackage.Binds.CharacterClassIsFocusedChanged(modifier: ItemModifierInstance, isFocused: boolean)
		local state = getState(modifier);
		state.IsFocused = isFocused == true;

		ensureJumpConnection(modifier);

		if isFocused == false then
			local characterProperties = getCharacterProperties();
			if characterProperties then
				characterProperties.BodyVelocity:Remove(BODY_VELOCITY_KEY);
			end
			return;
		end
	end

	function modifierPackage.Binds.WeaponRenderStepped(modifier: ItemModifierInstance, ...)
		if modifier.Enabled == false then return end;

		local toolHandler: ToolHandlerInstance, toolStatusHud: anydict = ...;

		local equipmentClass: EquipmentClass? = modifier.EquipmentClass;
		if equipmentClass == nil then return end;

		if toolStatusHud.BowFeatherstep == nil then
			toolStatusHud.BowFeatherstep = {
				ModItemId = `bowfeatherstepmod`;
				Order = 1;
				Text = "";
			};
		end

		local hudData = toolStatusHud.BowFeatherstep;
		local curTime = workspace:GetServerTimeNow();
		local state = getState(modifier);

		if state.HoverEndTime and curTime < state.HoverEndTime then
			local hoverDuration = modifier.Properties.HoverDuration or 1;
			local timeLeft = math.max(state.HoverEndTime - curTime, 0);
			hudData.ColorSat = 1;
			hudData.ColorPercent = math.clamp(timeLeft / math.max(hoverDuration, 0.001), 0, 1);
			hudData.Glow = true;

		else
			hudData.Glow = nil;
			
			local cooldownTick = state.CooldownTick;
			local cooldownDuration = modifier.Properties.CooldownDuration or 0;
			if cooldownTick and curTime < cooldownTick then
				local cooldownLeft = cooldownTick - curTime;
				hudData.ColorSat = 0.6;
				hudData.ColorPercent = 1 - math.clamp(cooldownLeft / math.max(cooldownDuration, 0.001), 0, 1);
			else
				hudData.ColorSat = 1;
				hudData.ColorPercent = 1;
			end

		end

		ensureJumpConnection(modifier);

		local characterClass: CharacterClass? = modifier.WieldComp and modifier.WieldComp.CompOwner :: CharacterClass;
		if characterClass then
			state.IsFocused = characterClass.Properties.IsFocused == true;
		end

	end

end

return modifierPackage;
