local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modStoriesLibrary = shared.require(game.ReplicatedStorage.Library.StoriesLibrary);
local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibrary);
local modChatBoardUI = shared.require(game.ReplicatedStorage.Library.UI.ChatBoardUI);

local StoryScreenInterface = {};
--==

function StoryScreenInterface.new(super)
	local window = super.Window;
	local RightFrame = window.Frame:WaitForChild("RightBackground");
	local storyScreenTemplate = script:WaitForChild("StoryScreen");

	local module = {};

	local curStoryPlaying, curStoryIndex = nil;
	module.play = function(id, index, skipDelay)
		if curStoryPlaying == id and curStoryIndex == index then return end;

		curStoryPlaying = id;
		curStoryIndex = index;

		local storyLib = modStoriesLibrary:Find(id);
		if storyLib == nil then Debugger:Warn(`No storylib for {id}:{index}.`); return end;

		RightFrame:ClearAllChildren();

		local storyScreen = RightFrame:FindFirstChild("StoryScreen");
		if storyScreen == nil then
			storyScreen = storyScreenTemplate:Clone();
			storyScreen.Parent = RightFrame;
		end

		local sceneLineLabel = storyScreen:WaitForChild("SceneLine");
		sceneLineLabel.Text = `<b>{storyLib.Title}</b>: Plot {index}`;

		local statePanel = storyScreen:WaitForChild("StatePanel");
		statePanel.Visible = false;

		local scrollingFrame = storyScreen:WaitForChild("ScrollingFrame");

		local plotList = storyLib.Plots;
		local scenePlot = plotList[index];
		
		task.spawn(function()
			local cSP = id;
			local cSI = index;

			local chatBoard = modChatBoardUI.new(scrollingFrame);
			chatBoard.SkipDelay = skipDelay == true;

			chatBoard.OnUpdate:Connect(function()
				if chatBoard.TweeningChat then
					statePanel.Visible = true;
					scrollingFrame.Size = UDim2.new(1, 0, 1, -80);
				else
					statePanel.Visible = false;
					scrollingFrame.Size = UDim2.new(1, 0, 1, -30);
				end
			end)

			storyScreen.Destroying:Connect(function()
				chatBoard:Destroy();
			end)

			for a=1, #scenePlot do
				local chatInfo = scenePlot[a];
				if chatInfo.N then
					local npcProfileLib = modNpcProfileLibrary:Find(chatInfo.N);
					if npcProfileLib then
						chatInfo.AvatarImage = npcProfileLib.Avatar;
					end
				end
			end

			chatBoard:Render(scenePlot);
			if index ~= #scenePlot then
				chatBoard:Add({L="To be continued.."; SkipWaits=true;}, {Order=99;});
			end
			
			if cSP == curStoryPlaying and cSI == curStoryIndex then
				curStoryPlaying = nil;
				curStoryIndex = nil;
			end
		end)
	end

	return module;
end

return StoryScreenInterface;