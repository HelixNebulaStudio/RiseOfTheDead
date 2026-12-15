local PageInterface = {};
PageInterface.__index = PageInterface;

local modRemotesManager = shared.require(game.ReplicatedStorage.Library.RemotesManager);
local modLeaderboardService = shared.require(game.ReplicatedStorage.Library.LeaderboardService);
local modLeaderboardInterface = shared.require(game.ReplicatedStorage.Library.UI.LeaderboardInterface);

--==

function PageInterface:Load(interface: Interface, window: InterfaceWindow, activeId: string?)
	local remoteLeaderboardService = modRemotesManager:Get("LeaderboardService");

	local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);

	modLeaderboardService.ClientSyncRequest();

	local activeIdList = activeId and {activeId} or (modBattlePassLibrary.Active or {});
	for _, bpId in ipairs(activeIdList) do
		if modBattlePassLibrary:Find(bpId) == nil then continue end;

		local keyTable = {
			StatName = "Event Level";
			AllTimeTableKey = bpId;
		};

		local newLeaderboard = modLeaderboardInterface.new(keyTable, "AllTime");
		newLeaderboard.Frame.Parent = window.Binds.PageFrame;
	end
end

return PageInterface;