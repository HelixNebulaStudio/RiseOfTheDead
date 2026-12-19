local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");
local TweenService = game:GetService("TweenService");

local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);
local modTouchHandler = shared.require(game.ReplicatedStorage.Library.TouchHandler);
local modHealthComponent = shared.require(game.ReplicatedStorage.Components.HealthComponent);

local DamageData = shared.require(game.ReplicatedStorage.Data.DamageData);

local STATUS_ID = "Radioactive";
local STATUS_DURATION = 3;

local TWEENINFO = TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out);

local projectilePackage = {
	Id = script.Name;

	ArcTracerConfig = {
		Velocity = 50;
		LifeTime = 14;
		Bounce = 0;
		Acceleration = Vector3.new(0, -workspace.Gravity, 0);
		KeepAcceleration = true;
		IgnoreEntities = true;
	};

	Properties = {
		Damage = 5;
	};

    TouchHandler = nil;
    PartList = {};
    CleanupTick = tick()+10;
};
--==

function projectilePackage.onRequire()
    local dropletPart = Instance.new("Part");
    local dropletMesh = Instance.new("SpecialMesh");
    dropletMesh.MeshType = Enum.MeshType.Sphere;
    dropletMesh.Scale = Vector3.new(1, 0.1, 1);
    dropletMesh.Parent = dropletPart;
    dropletPart.Size = Vector3.new(0.8, 10, 0.8);
    dropletPart.Material = Enum.Material.Neon;
    dropletPart.CanCollide = false;
    dropletPart.Anchored = true;
    dropletPart.Name = `RadioactivePuddle`;
    
    projectilePackage.ProjectilePrefab = dropletPart;

    if RunService:IsServer() then
        local radioactiveTouchHandler = modTouchHandler.new("RadioactivePuddle", 0.2);

        function radioactiveTouchHandler:OnHumanoidTouch(humanoid, hitbox, part)
            local projectile: ProjectileInstance? = projectilePackage.PartList[hitbox];
            if projectile == nil then return end;

            local targetModel = part.Parent;
            if not targetModel then return end;

            local healthComp: HealthComp = modHealthComponent.getByModel(targetModel);
            if not healthComp then return end;
            targetModel = healthComp:GetModel();

            local damageBy: CharacterClass? = projectile.CharacterClass;
            local damageTo: CharacterClass = healthComp.CompOwner :: CharacterClass;

            if not healthComp:CanTakeDamageFrom(damageBy) then return end;
            if damageTo.ClassName == "PlayerClass" then return end;

            local damage = projectile.Properties.Damage or 1;
            healthComp:TakeDamage(DamageData.new{
                DamageBy = projectile.CharacterClass;
                StorageItem = projectile.StorageItem;
                Damage = damage;
                DamageType = "Radioactive";
                TargetPart = part;
                _ToolHandler = projectile.ToolHandler;
            });

            local statusComp: StatusComp? = damageTo.StatusComp;
            if statusComp == nil then return end;

            local now = workspace:GetServerTimeNow();
            
            local statusClass: StatusClassInstance? = statusComp:GetOrDefault(STATUS_ID);
            if statusClass then
                statusClass.Expires = now + STATUS_DURATION;
                statusClass.Duration = STATUS_DURATION;
                return;
            end

            statusComp:Apply(STATUS_ID, {
                Expires = now + STATUS_DURATION;
                Duration = STATUS_DURATION;
                ApplyBy = damageBy;
                Values = {
                    StorageItemBy = projectile.StorageItem;
                    TargetPart = part;
                    _ToolHandler = projectile.ToolHandler;
                };
            });
        end

        projectilePackage.TouchHandler = radioactiveTouchHandler;
    end
end

function projectilePackage.BindInstance(projectile: ProjectileInstance)
    local pinkColor = Color3.fromRGB(255, 83, 146);

    local newDroplet = projectilePackage.ProjectilePrefab:Clone();
    local colorOffset = math.random(-500, 500)/10000;
    newDroplet.Color = Color3.new(pinkColor.R+colorOffset, pinkColor.G+colorOffset, pinkColor.B+colorOffset);

	projectile.Part = newDroplet;
end

function projectilePackage.BindFire(projectile: ProjectileInstance)
    local projectilePart = projectile.Part;
    Debugger.Expire(projectilePart, 15);
end

function projectilePackage.BindArcContact(projectile: ProjectileInstance, arcPoint: ArcPoint)
    local hitPart = arcPoint.Hit;
    local hitPosition = arcPoint.Point;
    if hitPart == nil or arcPoint.Normal == nil then return end;

    local projectilePart = projectile.Part;

    local damageBy: CharacterClass? = projectile.CharacterClass;

    if damageBy and damageBy.Character then
        projectilePart:SetAttribute("Owner", damageBy.Character.Name);
    end
    
    if hitPart.Name == "RadioactivePuddle" then
        local despawnTime = projectilePart:GetAttribute("DespawnTime");
        if despawnTime then
            projectilePart:SetAttribute("DespawnTime", tick()+1);
        end
        
        projectilePart:Destroy();
        return;
    end
    
    projectilePart.Anchored = true;
    
    if projectilePart.Parent == nil then return end;
    
    projectilePart.CFrame = CFrame.new(hitPosition, hitPosition + arcPoint.Normal) * CFrame.Angles(math.rad(-90), 0, 0);
    
    if projectilePart.Parent and projectilePart.Parent.Name ~= "RadioactivePuddle" then
        local newModel = Instance.new("Model");
        newModel.Name = "RadioactivePuddle";
        newModel.Parent = workspace.Environment;

        projectilePart.Parent = newModel;
        newModel.PrimaryPart = projectilePart;
            
        if math.random(1, 3) == 1 then
            modAudio.Play("AcidSplash", projectilePart).PlaybackSpeed = math.random(110, 140)/100;
        end
    end
    
    local hitWorldSize = hitPart.CFrame:vectorToWorldSpace(hitPart.Size);
    local maxSize = math.clamp(
        math.min(math.abs(hitWorldSize.X), math.abs(hitWorldSize.Z), 16), 
        2, 
        16
    );
    
    TweenService:Create(projectilePart, TWEENINFO, {
        Size = Vector3.new(maxSize, 2.2, maxSize);
    }):Play();

    projectilePackage.PartList[projectilePart] = projectile;
    projectilePackage.TouchHandler:AddObject(projectilePart);
    projectile.Garbage:Tag(function()
        projectilePackage.PartList[projectilePart] = nil;
    end)

    task.spawn(function() 
        if tick() <= projectilePackage.CleanupTick then return end;
        projectilePackage.CleanupTick = tick()+60;

        for part, projectile in pairs(projectilePackage.PartList) do
            if workspace:IsAncestorOf(part) then continue end;
            projectilePackage.PartList[part] = nil;
        end
    end)
end

return projectilePackage;
