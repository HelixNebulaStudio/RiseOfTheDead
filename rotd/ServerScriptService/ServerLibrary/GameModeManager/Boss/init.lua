local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local bossAnnouncements = {
	"Who is provoking $bossName!";
	"$bossName is being awoken!";
	"Who dares disturb $bossName!";
	"$bossName is being summoned!";
	"$bossName is riled up!"
}

--==
local RunService = game:GetService("RunService");

local modGlobalVars = shared.require(game.ReplicatedStorage.GlobalVariables);

local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);
local modGameModeLibrary = shared.require(game.ReplicatedStorage.Library.GameModeLibrary);
local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modPlayers = shared.require(game.ReplicatedStorage.Library.Players);
local modInteractables = shared.require(game.ReplicatedStorage.Library.Interactables);
local modGarbageHandler = shared.require(game.ReplicatedStorage.Library.GarbageHandler);

local modNpcs = shared.modNpcs;
local modMission = shared.require(game.ServerScriptService.ServerLibrary.Mission);
local modAnalyticsService = shared.require(game.ServerScriptService.ServerLibrary.AnalyticsService);
local modProfile = shared.require(game.ServerScriptService.ServerLibrary.Profile);

local BossArenaModules = script;

local remoteGameModeUpdate = modRemotesManager:Get("GameModeUpdate");
local remoteGameModeHud = modRemotesManager:Get("GameModeHud");
--==
local GameMode = {};
GameMode.__index = GameMode;

function GameMode.onRequire()
	shared.modEventService:OnInvoked("Players_BindTeleport", function(event: EventPacket, ...)
		local player = event.Player;
		if player == nil then return end;

		task.spawn(function()
			local modGameModeManager = shared.require(game.ServerScriptService.ServerLibrary.GameModeManager);

			local playerLobby = modGameModeManager:GetPlayerLobby(player);
			if playerLobby == nil or playerLobby.State <= 3 or playerLobby.Boss ~= true then return end;

			modGameModeManager:Purge(player);
		end)
	end)
end

function GameMode:Init(gameTable)
	self.GameTable = gameTable;
end

function GameMode:AnnounceReady()
	shared.Notify(
		game.Players:GetPlayers(), 
		(bossAnnouncements[math.random(1, #bossAnnouncements)]):gsub("$bossName", self.GameTable.Stage), "Defeated");
end

function GameMode:Load(room)
	local bossArenaModel = room.LobbyPrefab;
	
	local arenaInteractables = bossArenaModel:WaitForChild("Interactables") and bossArenaModel.Interactables:GetChildren();
	
	for a=1, #arenaInteractables do
		if arenaInteractables[a]:IsA("BasePart") then
			--arenaInteractables[a].Parent = workspace.Interactables;
			arenaInteractables[a].Transparency = 1;
			
			table.insert(room.Prefabs, arenaInteractables[a]);
			if arenaInteractables[a].Name == "ExitDoor" then
				room.ExitDoor = arenaInteractables[a];
				
				local exitDoorInteractConfig = modInteractables.createInteractable("BossExit");
				exitDoorInteractConfig:SetAttribute("Stage", self.GameTable.Stage);
				exitDoorInteractConfig.Parent = room.ExitDoor;
				
			elseif arenaInteractables[a].Name == "neonSign" then
				room.NeonSign = arenaInteractables[a]:FindFirstChild("ExitSign", true);
			end
		end
	end
	
	local arenaClips = bossArenaModel:FindFirstChild("Clips") and bossArenaModel.Clips:GetChildren();
	if arenaClips then
		for _, obj in pairs(arenaClips) do
			if obj:IsA("BasePart") then
				obj.Transparency = 1;
			end
		end
	end

	local roomMeta = getmetatable(room);
	if roomMeta.Garbage == nil then
		roomMeta.Garbage = modGarbageHandler.new();
	end
	
	local bossArenaModule = BossArenaModules:FindFirstChild(bossArenaModel.Name);
	if bossArenaModule then
		local bossArenaHandler = shared.require(bossArenaModule);

		if bossArenaHandler.BindLoad then
			task.spawn(bossArenaHandler.BindLoad, room);
		end
	end
end

function GameMode:Start(room)
	local roomMeta = getmetatable(room);
	
	local gameStage = self.GameTable.Stage;
	local bossLib = self.GameTable.StageLib;
	
	local died = false;

	room.Boss = true;
					
	local bossArenaModel = room.LobbyPrefab;
	local bossSpawnObject = bossArenaModel:WaitForChild("BossSpawn");
	local newSpawnPoint = modNpcs.GetCFrameFromPlatform(bossSpawnObject);
	
	local players = room:GetInstancePlayers();

	local highestFocusLevel = 0;
	for _, player in pairs(players) do
		local playerProfile = modProfile:Get(player);
		if playerProfile then
			local playerSave = playerProfile:GetActiveSave();
			local playerLevel = playerSave and playerSave:GetStat("Level") or 1;
			local focusLevel = modGlobalVars.GetLevelToFocus(playerLevel);
			if focusLevel > highestFocusLevel then
				highestFocusLevel = focusLevel;
			end
		end
	end
	for _, player in pairs(players) do
		local mission = modMission:GetMission(player, 7);
		if mission == nil or mission.ProgressionPoint <= 4 then
			highestFocusLevel = 1;
		end
	end

	local bossLevel = math.clamp(highestFocusLevel, 1, math.huge);
	Debugger:Warn("Boss started with level:", bossLevel);
		
	for a=1, #players do
		local playerClass: PlayerClass = modPlayers.get(players[a]);
		if playerClass == nil then continue end;

		playerClass.Properties.InBossBattle = gameStage;
		
		remoteGameModeUpdate:FireClient(players[a], "closemenu");
		remoteGameModeHud:FireClient(players[a], {
			Action="Open";
			Type="Boss";
			Stage=gameStage;
			Room=room;
		});
	end
	room.BossPrefabs = {};
	
	task.wait(3);
	if room.State ~= modGameModeLibrary.RoomStatesEnums.InProgress then return end;
	
	local arenaTimer = tick();
	
	for npcName, _ in pairs(bossLib.Prefabs) do
		newSpawnPoint = modNpcs.GetCFrameFromPlatform(bossSpawnObject);
		
		if roomMeta.BossNpcClasses == nil then
			roomMeta.BossNpcClasses = {};
		end
		local bossNpcClass: NpcClass = modNpcs.spawn2{
			Name = npcName;
			CFrame = newSpawnPoint;

			AddComponents = {"CrateReward"};
			Properties = {
				Level = math.max(bossLevel, 1);

				Arena = bossArenaModel;
				HardMode = room.IsHard;
				CrateId = bossLib.CrateId;
				TargetableDistance = 4096;
				HordeAggression = true;

				IsBoss = true;
			};
			BindPreSetup = function(npcClass: NpcClass)
				npcClass.NetworkOwners = players;
			end;
			BindSetup = function(npcClass: NpcClass)
				local bossCharacter = npcClass.Character;

				table.insert(room.BossPrefabs, bossCharacter);
				table.insert(room.Prefabs, bossCharacter);
				bossCharacter:SetAttribute("EntityHudHealth", true);
			
				for _, player in pairs(players) do
					bossCharacter:AddPersistentPlayer(player);

					local playerClass: PlayerClass = modPlayers.get(player);
					if playerClass and playerClass.Humanoid then
						npcClass.Garbage:Tag(playerClass.Humanoid.Died:Connect(function()
							if npcClass.NetworkOwners == nil then
								return;
							end
							for a=#npcClass.NetworkOwners, 1, -1 do
								if npcClass.NetworkOwners[a] == player then
									table.remove(npcClass.NetworkOwners, a);
								end
							end
						end));
					end
					
					local bossTargetHandlerComp = npcClass:GetComponent("TargetHandler");
					if bossTargetHandlerComp then
						bossTargetHandlerComp:AddTarget(playerClass.Character, playerClass.HealthComp);
					end

					local playerNpcsList = modNpcs.listNpcClasses(function(npcClass: NpcClass)
						if npcClass.Player == nil then return false; end;
						return npcClass.Player == player;
					end)
					if playerNpcsList then
						for a=1, #playerNpcsList do
							local playerNpcClass: NpcClass = playerNpcsList[a];
							if playerNpcClass.Properties.FollowingPlayer ~= player then
								continue;
							end

							local targetHandlerComp = playerNpcClass:GetComponent("TargetHandler");
							if targetHandlerComp then
								targetHandlerComp:AddTarget(npcClass.Character, npcClass.HealthComp);
							end
							if bossTargetHandlerComp then
								bossTargetHandlerComp:AddTarget(playerNpcClass.Character, playerNpcClass.HealthComp);
							end
						end
					end
					
				end

				local healthComp: HealthComp = npcClass.HealthComp;
				healthComp.OnIsDeadChanged:Connect(function(isDead)
					if not isDead then return end;
					
					players = room:GetInstancePlayers();

					Debugger:Warn("Boss IsDeadChanged", #players);
					local deathPos = npcClass.RootPart.Position;

					for a=#room.BossPrefabs, 1, -1 do
						if room.BossPrefabs[a] == bossCharacter then
							table.remove(room.BossPrefabs, a);
						end
					end

					if #players > 0 then
						for _, player in pairs(players) do
							shared.Notify(player, npcClass.Name, ("BossDefeat" :: any));
						end
						shared.modEventService:ServerInvoke("Boss_BindDefeated", {ReplicateTo=players}, {
							NpcClass = npcClass;
						});
					end

					if room.State == modGameModeLibrary.RoomStatesEnums.InProgress and #room.BossPrefabs <= 0 then
						room:SetState(modGameModeLibrary.RoomStatesEnums.Ending);
						
						if died then return end;
						died = true;
						
						task.spawn(function()
							if #players < 0 then return end;
							local crateRewardComp = npcClass:GetComponent("CrateReward");
							if crateRewardComp then
								local crateSpawnPos = bossArenaModel.PrimaryPart:FindFirstChild("CrateSpawn") and bossArenaModel.PrimaryPart.CrateSpawn.WorldPosition;
								local spawnCFrame = crateSpawnPos and CFrame.new(crateSpawnPos) or nil;
								if crateSpawnPos == nil then
									local _dropRayHit, dropRayPos = workspace:FindPartOnRayWithWhitelist(
										Ray.new(deathPos, Vector3.new(0, -32, 0)), 
										{workspace.Environment; workspace.Terrain}, 
										true
									);
									spawnCFrame = CFrame.new(dropRayPos);
								end
								spawnCFrame = spawnCFrame * CFrame.Angles(0, math.rad(math.random(0, 360)), 0);

								local cratePrefab = crateRewardComp(spawnCFrame, players);
								Debugger.Expire(cratePrefab, 15);
							else
								Debugger:Warn(`Missing CrateReward component for {npcClass.Name}`);
							end
							
							for _, player in pairs(players) do
								modAnalyticsService:LogProgressionCompleteEvent{
									Player = player;
									PathName = `Boss`;
									Level = bossLib.Index;
									LevelName = `{(room.IsHard and "Hard-" or "")..gameStage}`;
								};
								
								local profile = modProfile:Get(player);
								local timePlayed = math.ceil(tick()-arenaTimer);
								profile.Analytics:LogTime("Arena:"..(room.IsHard and "Hard-" or "")..gameStage, timePlayed);
							end
						end)
					end

				end)
			end;
		};
		
		table.insert(roomMeta.BossNpcClasses, bossNpcClass);
	end
	
	task.spawn(function()
		task.wait(0.5);
		for i=1, 3 do
			for a=1, #players do
				remoteGameModeHud:FireClient(players[a], {
					Action="Open";
					Type="Boss";
					Stage=gameStage;
					Room=room;
				});
			end
			task.wait(1);
		end
	end)
	
	task.spawn(function()
		local arenaCFrame = bossArenaModel:GetPrimaryPartCFrame();
		local arenaSize = arenaCFrame:vectorToWorldSpace(bossArenaModel:GetExtentsSize());
		arenaSize = Vector3.new(math.abs(arenaSize.X), math.abs(arenaSize.Y), math.abs(arenaSize.Z));

		local arenaMin = Vector3.new(arenaCFrame.p.X - arenaSize.X/2, arenaCFrame.p.Y-2, arenaCFrame.p.Z - arenaSize.Z/2);
		local arenaMax = Vector3.new(arenaCFrame.p.X + arenaSize.X/2, arenaCFrame.p.Y + arenaSize.Y, arenaCFrame.p.Z + arenaSize.Z/2);
		
		while room.State == modGameModeLibrary.RoomStatesEnums.InProgress and #room.Players > 0 do
			if bossLib.NoArenaBoundaries ~= true then
				room:ForEachPlayer(function(playerData)
					local player: Player = playerData.Instance;
					local playerClass: PlayerClass = modPlayers.get(player);
					if playerClass == nil then return end;

					local rootPart = playerClass.RootPart;
					if rootPart then
						if rootPart.CFrame.p.X <= arenaMin.X
						or rootPart.CFrame.p.Y <= arenaMin.Y
						or rootPart.CFrame.p.Z <= arenaMin.Z
						or rootPart.CFrame.p.X >= arenaMax.X
						or rootPart.CFrame.p.Y >= arenaMax.Y
							or rootPart.CFrame.p.Z >= arenaMax.Z then
							
							playerClass:SetCFrame(newSpawnPoint); --Teleport back into arena;
						end
					end
				end);
			end
			
			-- clear overtime lobbies.
			if room.StartTime and modSyncTime.GetTime() - room.StartTime >= 600 then
				shared.Notify(room:GetInstancePlayers(), "Times up! You could not defeat "..self.GameTable.Stage.." in time.", "Negative");
				room:SetState(modGameModeLibrary.RoomStatesEnums.Ending);
			end

			task.wait(0.5);
		end
		room.OnPlayersChanged:Fire();
	end)
	
	local bossArenaModule = BossArenaModules:FindFirstChild(bossArenaModel.Name);
	if bossArenaModule then
		local bossArenaHandler = shared.require(bossArenaModule);

		if bossArenaHandler.BindBegin then
			task.spawn(bossArenaHandler.BindBegin, room);
		end
	end
end

function GameMode:End(room)
	local bossArenaModel = room.LobbyPrefab;
	if room.BossPrefabs then
		for a=#room.BossPrefabs, 1, -1 do
			if room.BossPrefabs[a] then
				--room.BossPrefabs[a]:Destroy();
				table.remove(room.BossPrefabs, a);
			end
		end
	end
	local players = room:GetInstancePlayers();
	
	for a=1, #players do
		local playerClass: PlayerClass = modPlayers.get(players[a]);
		if playerClass == nil then continue end;

		playerClass.Properties.InBossBattle = nil;
		
		remoteGameModeHud:FireClient(players[a], {
			Action="Open";
			Type="Boss";
			Stage=self.GameTable.Stage;
			EndTime=room.EndTime;
			Room=room;
		});
	end
	
	if room.ExitDoor then
		local exitDoorInteractConfig = room.ExitDoor:FindFirstChild("Interactable");
		
		local exitDoorInteractable: InteractableInstance = modInteractables.getOrNew(exitDoorInteractConfig);
		function exitDoorInteractable.Values.ExitFunc(player)
			remoteGameModeHud:FireClient(player, {
				Action="Close";
			});
			self.GameTable:DisconnectPlayer(player);
			room:RemovePlayer(player);
		end

	else
		for a=1, #players do
			self.GameTable:DisconnectPlayer(players[a], false);
			room:RemovePlayer(players[a]);
			remoteGameModeHud:FireClient(players[a], {
				Action="Close";
			});
		end
		
		Debugger:Warn("Arena does not have an exit door!");
	end
	if room.NeonSign then
		room.NeonSign.Material = Enum.Material.Neon;
		room.NeonSign.SpotLight.Enabled = true;
	end
	
	local bossArenaModule = BossArenaModules:FindFirstChild(bossArenaModel.Name);
	if bossArenaModule then
		local bossArenaHandler = shared.require(bossArenaModule);

		if bossArenaHandler.BindEnded then
			task.spawn(bossArenaHandler.BindEnded, room);
		end
	end

	if room.Garbage then
		room.Garbage:Destruct();
	end
end

function GameMode.new(gameTable)
	local self = {};
	
	setmetatable(self, GameMode);
	return self;
end

return GameMode;