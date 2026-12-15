local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local npcPackage = {
    Name = "Bunny Man";
    HumanoidType = "Human";
    
	Configurations = {};
    Properties = {
        Immortal = 1;
    };

    DialogueInteractable = true;

    AddComponents = {
        "TargetHandler";
        "Chat";
        "ProtectPlayer";
        "FollowPlayer";
        "WaitForPlayer";
    };

    Voice = {
        VoiceId = 3;
        Pitch = -5;
        Speed = 1.5;
        PlaybackSpeed = 1.4;
    };
};

function npcPackage.Spawning(npcClass: NpcClass)
end

function npcPackage.Spawned(npcClass: NpcClass)
    local npcChar = npcClass.Character;

    task.spawn(function()
        local modCustomizationData = shared.require(game.ReplicatedStorage.Library.CustomizationData);
        local apronAccessories = {
            npcChar:WaitForChild("UT");
            npcChar:WaitForChild("LT");
            npcChar:WaitForChild("LT2");
        };
        for _, accessory in ipairs(apronAccessories) do
            local plan = modCustomizationData.newCustomizationPlan();
            plan.BaseSkin = "aproncarnage";
            for _, part in pairs(accessory:GetDescendants()) do
                if not part:IsA("BasePart") then continue end;
                plan:ApplyAccessory(part);
            end
        end
    end)
end

return npcPackage;