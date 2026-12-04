local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local TweenService = game:GetService("TweenService");

local modStrings = shared.require(game.ReplicatedStorage.Library.Util.Strings);
local modAudio = shared.require(game.ReplicatedStorage.Library.Audio);
local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);
local modInteractables = shared.require(game.ReplicatedStorage.Library.Interactables);

local modItemDrops = shared.require(game.ServerScriptService.ServerLibrary.ItemDrops);

local modTilePrototypeClass = shared.require(game.ReplicatedStorage.Library.WaveCollapseSystem.TilePrototypeClass);
local TilePrototypePackage = {};

--==
function TilePrototypePackage.onRequire()

end

function TilePrototypePackage:Init(raidController, waveCollapseSystem)
	if self.Initiated == true then return; end;
	self.Initiated = true;

	local isRoadSide = modStrings.stringListHas(self.Model:GetAttribute("PathGraphs"), "Roads");

	if isRoadSide then
		self.Controller = raidController;
		self.WaveCollapseSystem = waveCollapseSystem;
	end

	local newModel = self.Model:WaitForChild("Layout");

	local baseWalls = newModel:FindFirstChild("Scene") and newModel.Scene:FindFirstChild("BuildingBase");
	if not isRoadSide then
		if baseWalls then
			baseWalls.Color = Color3.fromRGB(80, 80, 80);
		end
		return;
	end

	if baseWalls then
		local rngColor = BrickColor.random().Color;
		local rngColorH, rngColorS, rngColorV = rngColor:ToHSV();
		rngColor = Color3.fromHSV(rngColorH, math.min(rngColorS, 0.47), math.max(rngColorV, 0.33));
		baseWalls.Color = rngColor;
	end


end


function TilePrototypePackage.new(tileModel)
	local self = modTilePrototypeClass.new(TilePrototypePackage);

	self.Model = tileModel;
	self.Active = false;
		
	self.Controller = nil;
	self.WaveCollapseSystem = nil;
			
	return self;
end

return TilePrototypePackage;
