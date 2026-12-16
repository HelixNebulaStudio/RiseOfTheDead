local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local Objective = {};
Objective.__index = Objective;

Objective.Title = "Eliminate";
Objective.Description = "Kill all enemies";

Objective.Controller = nil;
--==

function Objective.new()
	local self = {};
	
	setmetatable(self, Objective);
	return self;
end

function Objective:Load()
end

function Objective:Begin()
	local controller = self.Controller;

	self.StartTime = tick()+5;
	self.LastSpawnTick = tick();
    self.EliminateCount = math.ceil(math.clamp(controller.Wave *(controller.IsHard and 7 or 5), 20, 200));

	self.SpawnCount = 0;
	self.SpawnPattern = math.random(1, 3);
	self.PauseTick = nil;
	
end

function Objective:Tick()
    local liveEnemies = self.Controller.EnemyNpcClasses;
    local activeEnemyCount = #liveEnemies;
    
	local canSpawn = true;
    if tick()-self.LastSpawnTick <= (self.Controller.IsHard and 0.3 or 0.5)
	and activeEnemyCount >= self.Controller.MaxEnemyNpcClasses/2 then
        canSpawn = false;
    end
    if activeEnemyCount >= self.Controller.MaxEnemyNpcClasses then
        canSpawn = false;
    end
	if self.PauseTick and tick() < self.PauseTick then
		canSpawn = false;
	end
    if self.SpawnCount >= self.EliminateCount then
        canSpawn = false;
    end
	
	if canSpawn then
		self.LastSpawnTick = tick();
		
		local enemyName = self.Controller:PickEnemy();
        local enemyLevel = self.Controller:GetWaveLevel();

		self.LastSpawnName = enemyName;
		self.SpawnCount = self.SpawnCount+1;
		self.PauseTick = nil;

		self.Controller:SpawnEnemy(enemyName, {
			Level = enemyLevel;
		});
	end

	if self.SpawnCount >= self.EliminateCount then
		local enemiesLeft = activeEnemyCount;
		if enemiesLeft <= 0 then
			return true;
		else
			if self.InformTick == nil or tick()-self.InformTick > 10 then
				self.InformTick = tick();
				shared.Notify(game.Players:GetPlayers(), `{enemiesLeft} enemies remaining..`, "Inform");
			end
			if tick()-self.LastSpawnTick > 150 then					
				if self.DespawnTick == nil or tick() > self.DespawnTick then
					self.DespawnTick = tick()+3;

					local pickEnemy = #liveEnemies > 1 and liveEnemies[math.random(1, #liveEnemies)] or liveEnemies[1];
					if pickEnemy then
						Debugger:Warn("Despawned potential stuck");
						pickEnemy:Destroy();
					end
				end
			end
		end
	end
	
	return false;
end

function Objective:End()
	for a=#self.Controller.EnemyNpcClasses, 1, -1 do
		game.Debris:AddItem(self.Controller.EnemyNpcClasses[a].Character, 0);
		table.remove(self.Controller.EnemyNpcClasses, a);
	end
end

return Objective;
