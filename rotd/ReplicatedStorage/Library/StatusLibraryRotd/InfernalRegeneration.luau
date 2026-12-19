local RunService = game:GetService("RunService");
local modStatusClass = shared.require(game.ReplicatedStorage.Library.StatusLibrary.StatusClass);
local DamageData = shared.require(game.ReplicatedStorage.Data.DamageData);
--==
local statusPackage = {
    Id = "InfernalRegeneration";
    Icon = shared.Const.PlaceholderIcon;
    Name = "Infernal Regeneration";
    Description = "Regenerates health based on damage taken per second.";
    Buff = true;
    ExpiresOnDeath = true;
};

function statusPackage.BindApply(statusClass: StatusClassInstance)
    if RunService:IsClient() then return end;

    local healthComp: HealthComp? = statusClass.StatusOwner.HealthComp;
    if healthComp == nil then return end;

    statusClass.Values.DamageTaken = 0;

    statusClass.Garbage:Tag(healthComp.OnHealthChanged:Connect(function(curHealth, prevHealth, damageData)
        if curHealth >= prevHealth then return end;
        if damageData and damageData.DamageType == "Heal" then return end;

        local damage = prevHealth - curHealth;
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
    if healthComp.CurHealth >= healthComp.MaxHealth then return end;

    local rate = statusClass.Values.Rate or 0.1;
    local healAmount = math.max(damageTaken * rate, 10);
    if healAmount <= 0 then return end;
    
    statusClass.Values.DamageTaken = math.max(damageTaken - healAmount, 0);

    local dmgData = DamageData.new{
        TargetPart = statusClass.StatusOwner.RootPart;
        Damage = -healAmount;
        DamageType = "Heal";
    };
    healthComp:TakeDamage(dmgData);
end

return modStatusClass.new(statusPackage);
