local RunService = game:GetService("RunService");
local modStatusClass = shared.require(game.ReplicatedStorage.Library.StatusLibrary.StatusClass);
--==
local statusPackage = {
    Id = "InfernalArmor";
    Icon = shared.Const.PlaceholderIcon;
    Name = "Infernal Armor";
    Description = "Regenerates armor based on armor damage taken per second.";
    Buff = true;
    ExpiresOnDeath = true;
};

function statusPackage.BindApply(statusClass: StatusClassInstance)
    if RunService:IsClient() then return end;

    local healthComp: HealthComp? = statusClass.StatusOwner.HealthComp;
    if healthComp == nil then return end;

    statusClass.Values.DamageTaken = 0;

    statusClass.Garbage:Tag(healthComp.OnArmorChanged:Connect(function(curArmor, prevArmor, damageData)
        if curArmor >= prevArmor then return end;
        if damageData and damageData.DamageType == "Heal" then return end;

        local damage = prevArmor - curArmor;
        statusClass.Values.DamageTaken = (statusClass.Values.DamageTaken or 0) + damage;
    end));
end

function statusPackage.BindTickUpdate(statusClass: StatusClassInstance, tickData: TickData)
    if RunService:IsClient() then return end;
    if tickData.ms100 ~= true then return end;

    local healthComp: HealthComp? = statusClass.StatusOwner.HealthComp;
    if healthComp == nil or healthComp.IsDead then return end;

    local damageTaken = statusClass.Values.DamageTaken or 0;

    if damageTaken <= 0 then return end;
    if healthComp.CurArmor >= healthComp.MaxArmor then return end;

    local rate = statusClass.Values.Rate or 0.1;
    local restoreAmount = math.max(damageTaken * rate, 10);
    if restoreAmount <= 0 then return end;

    statusClass.Values.DamageTaken = math.max(damageTaken - restoreAmount, 0);

    healthComp:SetArmor(healthComp.CurArmor + restoreAmount);
end

return modStatusClass.new(statusPackage);
