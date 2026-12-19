local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local modStatusClass = shared.require(game.ReplicatedStorage.Library.StatusLibrary.StatusClass);

local radioactiveTexture;
--
local statusPackage = {
    Id = "Radioactive";
    Icon = "rbxassetid://71647379455338";
    Name = "Radioactive";
    Description = "Healing and damage is reduced Reduction%.";
    Buff = false;
    Tags = {"DOT"; "Radioactive"};
    ExpiresOnDeath = true;
};

function statusPackage.onRequire()
    radioactiveTexture = game.ReplicatedStorage.Prefabs.Textures:WaitForChild("RadioactiveTexture");
end

local faces = {Enum.NormalId.Back; Enum.NormalId.Bottom; Enum.NormalId.Front; Enum.NormalId.Left; Enum.NormalId.Right; Enum.NormalId.Top;};
function statusPackage.RadioactiveEffect(targetModel: Model, garbageHandler: GarbageHandler)
    local bodyParts = targetModel:GetDescendants();

    local function applyRadioactiveShader(bodyPart: BasePart)
        for b=1, #faces do
            local new = radioactiveTexture:Clone();
            new.Face = faces[b];
            new.Parent = bodyPart;
            garbageHandler:Tag(new);
        end
    end

    for a=1, #bodyParts do
        local bodyPart: BasePart = bodyParts[a];
        if not bodyPart:IsA("BasePart") then 
            if bodyPart:IsA("Accessory") and bodyPart:FindFirstChild("Handle") then
                applyRadioactiveShader(bodyPart.Handle);
            end
            continue
        end;
        if bodyPart.Name == "HumanoidRootPart" then continue end;
        if bodyPart.Transparency > 0.88 then continue end;

        applyRadioactiveShader(bodyPart);
    end
end

function statusPackage.BindApply(statusClass: StatusClassInstance)
    if RunService:IsClient() then return end;

    local characterClass: CharacterClass = statusClass.StatusOwner :: CharacterClass;
    local healthComp: HealthComp? = characterClass.HealthComp;
    if healthComp == nil or healthComp.IsDead then return end;

    local modifier: ItemModifierInstance = characterClass.Configurations:GetModifier(statusPackage.Id) :: ItemModifierInstance;
    if modifier == nil then
        modifier = characterClass.Configurations.newModifier(statusPackage.Id) :: ItemModifierInstance;
        modifier.Name = statusPackage.Name;
        modifier.Tags.StatusMod = true;

        function modifier.Binds.CharacterClassDoDamage(
            modifier: ItemModifierInstance, 
            targetClass: CharacterClass, 
            damageData: DamageData
        )
            if damageData.Damage == nil then return end;
            local prevDmg = damageData.Damage;

            damageData.Damage = damageData.Damage * modifier.Properties.Reduction;
        end

        function modifier.Binds.CharacterClassTakenDamage(modifier: ItemModifierInstance, damageData: DamageData)
            if damageData.Damage == nil then return end;
            if damageData.DamageType ~= "Heal" then return end;

            local prevDmg = damageData.Damage;
            damageData.Damage = damageData.Damage * modifier.Properties.Reduction;
        end
    end

    modifier.Properties.Reduction = statusClass.Values.Reduction;

    characterClass.Configurations:AddModifier(modifier);
    characterClass.WieldComp:RefreshCharacterModifiers();

    if characterClass.ClassName == "NpcClass" and characterClass.Character then
        statusPackage.RadioactiveEffect(characterClass.Character, statusClass.Garbage);
    end
end

function statusPackage.BindExpire(statusClass: StatusClassInstance)
    if RunService:IsClient() then return end;

    local characterClass: CharacterClass = statusClass.StatusOwner :: CharacterClass;
    if characterClass == nil then return end;

    characterClass.Configurations:RemoveModifier(statusPackage.Id);
    characterClass.WieldComp:RefreshCharacterModifiers();
end

return modStatusClass.new(statusPackage);
