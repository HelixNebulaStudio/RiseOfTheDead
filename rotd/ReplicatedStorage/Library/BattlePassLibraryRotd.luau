local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local RunService = game:GetService("RunService");

local library = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);
local StoryIndexCounter = {};

local function newTree(list)
	local lastLvl = list[#list].Index;

	local emptyTable = {Empty=true;};
	local tree = table.create(lastLvl, emptyTable);

	for a=1, #list do
		local index = list[a].Index;
		tree[index] = list[a];
	end

	return tree;
end
local function leaf(index, data)
	data = data or {};

	data.Index = index;

	if data.Story then
		local storyId = data.Story.Id;
		local storyIndex = (StoryIndexCounter[storyId] or 0) +1;
		StoryIndexCounter[storyId] = storyIndex;

		data.Story.Index = storyIndex;
	end

	return data;
end

function library.onRequire()
	--MARK: ACTIVE EVENT PASS
	library.Active = {"rotd3"; "winterfal26"};

	-- Event pass Token shop
	-- library.GiftShop = {
	-- 	{ItemId="apron"; Cost=4;};
	-- };

	-- MARK: BP Season 1
	library:Add{
		Id="bpseason1";
		EndUnixTime=1693526400;

		Title="Apocalypse Origins";
		Icon="rbxassetid://13890447995";
		Desc="Unlock the Apocalypse Origin Event Pass to claim more rewards!";
		
		Tree = newTree{
			leaf(0, {
				Reward={ItemId="survivorsoutpostunlockpapers"; PassOwner=true;};
			});
			leaf(3, {
				Reward={ItemId="metal"; Quantity=100;};
			});
			leaf(6, {
				Reward={ItemId="fotlcardgame";};
			});
			leaf(9, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(12, {
				Reward={ItemId="brownbeltwhite";};
			});
			leaf(15, {
				Reward={ItemId="woodpackage";};
			});
			leaf(18, {
				Reward={ItemId="divinggogglesyellow"; PassOwner=true;};
			});
			leaf(21, {
				Reward={ItemId="skinstreetart";};
			});
			leaf(24, {
				Reward={ItemId="leatherglovesred";};
			});
			leaf(27, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(30, {
				Reward={ItemId="annihilationsoda";};
			});
			leaf(33, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(36, {
				Reward={ItemId="watchyellow"; PassOwner=true;};
			});
			leaf(39, {
				Reward={ItemId="glasspackage";};
			});
			leaf(42, {
				Reward={ItemId="energydrink";};
			});
			leaf(45, {
				Reward={ItemId="disguisekitwhite"; PassOwner=true;};
			});
			leaf(48, {
				Reward={ItemId="tomeoftweaks";};
			});
			leaf(51, {
				Reward={ItemId="woodpackage";};
			});
			leaf(54, {
				Reward={ItemId="rusty48blaze"; RequiresPremium=true;};
			});
			leaf(57, {
				Reward={ItemId="armwrapsrat";}; 
			});
			leaf(60, {
				Reward={ItemId="glasspackage";};
			});
			leaf(63, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(66, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(69, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(72, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(75, {
				Reward={ItemId="hardhatorigins";}; 
			});
			leaf(78, {
				Reward={ItemId="energydrink";};
			});
			leaf(81, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(84, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(87, {
				Reward={ItemId="energydrink";};
			});
			leaf(90, {
				Reward={ItemId="clothbagmask"; RequiresPremium=true;};
			});
			leaf(93, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(96, {
				Reward={ItemId="militarybootsforest";};
			});
			leaf(99, {
				Reward={ItemId="dufflebagorigins"; PassOwner=true;};
			});
			leaf(100, {
				Reward={ItemId="vexglovesinferno";};
			});
		};
	};

	-- MARK: BP Halloween 1
	library:Add{
		Id="bphalloween1";
		EndUnixTime=1698796800;

		Title="Slaughter Fest 2023";
		Icon="rbxassetid://15034446263";
		Desc="Unlock the Slaughter Fest Pass to claim more rewards!";

		Tree = newTree{
			leaf(0, {
				Reward={ItemId="slaughterwoodsunlockpapers"; PassOwner=true;};
			});
			--
			leaf(3, {
				Reward={ItemId="metal"; Quantity=100;};
			});
			leaf(6, {
				Reward={ItemId="divinggogglesred";};
			});
			leaf(9, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(12, {
				Reward={ItemId="jackolantern";};
			});
			leaf(15, {
				Reward={ItemId="woodpackage";};
			});
			leaf(18, {
				Reward={ItemId="ammobox"; PassOwner=true;};
			});
			leaf(21, {
				Reward={ItemId="colorhellsfire";};
			});
			leaf(24, {
				Reward={ItemId="skullmask";};
			});
			leaf(27, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(30, {
				Reward={ItemId="sr308slaughterwoods";};
			});
			leaf(33, {
				Reward={ItemId="annihilationsoda";};
			});
			leaf(36, {
				Reward={ItemId="nekrostrenchhauntedpumpkin"; PassOwner=true;};
			});
			leaf(39, {
				Reward={ItemId="glasspackage";};
			});
			leaf(42, {
				Reward={ItemId="energydrink";};
			});
			leaf(45, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(48, {
				Reward={ItemId="skincutebutscary";};
			});
			leaf(51, {
				Reward={ItemId="woodpackage";};
			});
			leaf(54, {
				Reward={ItemId="armwrapscbsghosts"; RequiresPremium=true;};
			});
			leaf(57, {
				Reward={ItemId="sandwich";};
			});
			leaf(60, {
				Reward={ItemId="glasspackage";};
			});
			leaf(63, {
				Reward={ItemId="skullmaskgold"; PassOwner=true;};
			});
			leaf(66, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(69, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(72, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(75, {
				Reward={ItemId="sandwich";};
			});
			leaf(78, {
				Reward={ItemId="energydrink";};
			});
			leaf(81, {
				Reward={ItemId="maraudersmaskcbspumpkins"; PassOwner=true;};
			});
			leaf(84, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(87, {
				Reward={ItemId="energydrink";};
			});
			leaf(90, {
				Reward={ItemId="clothbagmask"; RequiresPremium=true;};
			});
			leaf(93, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(96, {
				Reward={ItemId="clothbagmaskcbsskulls";};
			});
			leaf(99, {
				Reward={ItemId="vectorxpossession"; PassOwner=true;};
			});
			leaf(100, {
				Reward={ItemId="gold"; Quantity=250;};
			});
		};
	};

	-- MARK: BP 5 Years Anniversary
	library:Add{
		Id="bp5years";
		EndUnixTime=1722556799;

		Title="5 Years Anniversary";
		Icon="rbxassetid://17271606182";
		Desc="Unlock the 5 Years Anniversary Event Pass to claim more rewards!";
		EventBooksActive=true;

		Tree = newTree{
			leaf(0, {
				Reward={
					ItemId="wantedposter";
					ItemNameOverwrite = "Lydia Wanted Poster";
					ItemDescriptionOverwrite = "A poster for when you are looking for Lydia. This item can be given to Patrick to guarantee her as the next survivor in \"Another Survivor\".";
					Data={Values={WantedNpc="Lydia";}};
					PassOwner=true;
				};
			});
			--
			leaf(3, {
				Reward={ItemId="metal"; Quantity=100;};
			});
			leaf(6, {
				Reward={ItemId="divinggoggleswhite";};
			});
			leaf(9, {
				Reward={ItemId="leatherglovesultraviolet"; RequiresPremium=true;};
			});
			leaf(12, {
				Reward={ItemId="sr308horde";};
			});
			leaf(15, {
				Reward={ItemId="ammobox";};
			});
			leaf(18, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(21, {
				Reward={ItemId="tirearmorred";};
			});
			leaf(24, {
				Reward={
					ItemId="colorcustom";
					Data={Values={Color="ff3c3c";}};
					ItemNameOverwrite = "Rise of the Dead: Red Color";
				};
			});
			leaf(27, {
				Reward={ItemId="tomeoftweaks"; RequiresPremium=true;};
			});
			leaf(30, {
				Reward={ItemId="maraudersmask";};
			});
			leaf(33, {
				Reward={ItemId="annihilationsoda";};
			});
			leaf(36, {
				Reward={ItemId="militarybootsgold"; PassOwner=true;};
			});
			leaf(39, {
				Reward={ItemId="mercskneepads";};
			});
			leaf(42, {
				Reward={ItemId="energydrink";};
			});
			leaf(45, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(48, {
				Reward={ItemId="maraudersmaskrisingsun";};
			});
			leaf(51, {
				Reward={ItemId="woodpackage";};
			});
			leaf(54, {
				Reward={ItemId="divingfinswhite"; RequiresPremium=true;};
			});
			leaf(57, {
				Reward={ItemId="sandwich";};
			});
			leaf(60, {
				Reward={ItemId="glasspackage";};
			});
			leaf(63, {
				Reward={ItemId="divingsuitwhite"; PassOwner=true;};
			});
			leaf(66, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(69, {
				Reward={ItemId="tomeoftweaks";};
			});
			leaf(72, {
				Reward={ItemId="skinfancy"; RequiresPremium=true;};
			});
			leaf(75, {
				Reward={ItemId="sandwich";};
			});
			leaf(78, {
				Reward={ItemId="energydrink";};
			});
			leaf(81, {
				Reward={ItemId="deaglecryogenics"; PassOwner=true;};
			});
			leaf(84, {
				Reward={ItemId="skincarbonfiber";};
			});
			leaf(87, {
				Reward={ItemId="energydrink";};
			});
			leaf(90, {
				Reward={ItemId="dufflebagfancy"; RequiresPremium=true;};
			});
			leaf(93, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(96, {
				Reward={ItemId="flamethrowerblaze";};
			});
			leaf(99, {
				Reward={ItemId="tirearmorgoldplating"; PassOwner=true;};
			});
			leaf(103, {
				Reward={ItemId="gold"; Quantity=250;};
			});
			leaf(107, {
				Reward={
					ItemId="colorcustom";
					Data={Values={Color="1b6a17";}};
					ItemNameOverwrite = "Rise of the Dead: Green Color";
				};
			});
			leaf(111, {
				Reward={ItemId="gold"; Quantity=200; RequiresPremium=true;};
			});
			leaf(115, {
				Reward={ItemId="ammobox";};
			});
			leaf(119, {
				Reward={ItemId="skinfancy";};
			});
			leaf(123, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(127, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(131, {
				Reward={ItemId="colorcustom"; Quantity=1;};
			});
			leaf(135, {
				Reward={ItemId="gold"; Quantity=200; RequiresPremium=true;};
			});
			leaf(139, {
				Reward={ItemId="fireworks"; Quantity=3;};
			});
			leaf(143, {
				Reward={ItemId="annihilationsoda";};
			});
			leaf(147, {
				Reward={ItemId="ziphoningserum"; Quantity=3; PassOwner=true;};
			});
			leaf(151, {
				Reward={ItemId="mercskneepadscarbonfiberblack";};
			});
			leaf(155, {
				Reward={ItemId="nekronparticulatecache"; Quantity=2;};
			});
			leaf(159, {
				Reward={ItemId="gold"; Quantity=200; RequiresPremium=true;};
			});
			leaf(163, {
				Reward={ItemId="nekronparticulatecache"; Quantity=2;};
			});
			leaf(167, {
				Reward={ItemId="sandwich";};
			});
			leaf(171, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(175, {
				Reward={ItemId="survivorsbackpackstreetart";};
			});
			leaf(179, {
				Reward={ItemId="energydrink";};
			});
			leaf(183, {
				Reward={ItemId="gold"; Quantity=200; RequiresPremium=true;};
			});
			leaf(187, {
				Reward={ItemId="annihilationsoda";};
			});
			leaf(191, {
				Reward={ItemId="liquidmetalpolish"; Quantity=3;};
			});
			leaf(195, {
				Reward={ItemId="tomeoftweaks"; PassOwner=true;};
			});
			leaf(199, {
				Reward={ItemId="ziphoningserum"; Quantity=3;};
			});
			leaf(200, {
				Reward={ItemId="gold"; Quantity=200;};
			});
		};
	};
	
	library:Add{ -- kept for titles
		Id="slaughterfest2024";

		Title="Slaughterfest 2024";
		HudTitle="Slaughterfest 2024 badge";
		Icon="rbxassetid://129368759663555";
	};

	library:Add{ -- kept for titles
		Id="slaughterfest2025";

		Title="Slaughterfest 2025";
		HudTitle="Slaughterfest 2025 badge";
		Icon="rbxassetid://128981081654450";
	};


	-- MARK: Frostivus 2024
	library:Add{
		Id="frostivus2024";
		EndUnixTime=1738371600;

		Title="Frostivus 2024";
		Icon="rbxassetid://125482397634613";
		Desc="Unlock the Frostivus 2024 Event Pass to claim more rewards!";
		BpPage=script.BpPages.frostivus2024;

		Tree = newTree{
			leaf(0, {
				Reward={ItemId="santahat";};
			});
			--
			leaf(3, {
				Reward={ItemId="p250toygun";};
			});
			leaf(7, {
				Reward={ItemId="xmassweater";};
			});

			leaf(10, {
				Reward={ItemId="gold"; Quantity=50; RequiresPremium=true;};
			});
			leaf(13, {
				Reward={ItemId="santahatblue";};
			});
			leaf(17, {
				Reward={ItemId="gingerbreadman"; PassOwner=true;};
			});

			leaf(20, {
				Reward={ItemId="gold"; Quantity=50; PassOwner=true;};
			});
			leaf(23, {
				Reward={ItemId="brownbeltxmasorange";};
			});
			leaf(27, {
				Reward={ItemId="xmassweatersnowflakered";};
			});

			leaf(30, {
				Reward={ItemId="gold"; Quantity=50; RequiresPremium=true;};
			});
			leaf(33, {
				Reward={ItemId="santahatgreen";};
			});
			leaf(37, {
				Reward={ItemId="eggnog";};
			});

			leaf(40, {
				Reward={ItemId="gold"; Quantity=50; PassOwner=true;};
			});
			leaf(43, {
				Reward={ItemId="xmaspresent2024";};
			});
			leaf(47, {
				Reward={ItemId="arelshiftcrossgingerbread"; PassOwner=true;};
			});

			leaf(50, {
				Reward={ItemId="gold"; Quantity=50; RequiresPremium=true;};
			});
			leaf(53, {
				Reward={ItemId="ammopouchnight";};
			});
			leaf(57, {
				Reward={ItemId="gingerbreadman";};
			});

			leaf(60, {
				Reward={ItemId="gold"; Quantity=50; PassOwner=true;};
			});
			leaf(63, {
				Reward={ItemId="fedoraxmasred";};
			});
			leaf(67, {
				Reward={ItemId="eggnog";};
			});

			leaf(70, {
				Reward={ItemId="gold"; Quantity=50; RequiresPremium=true;};
			});
			leaf(73, {
				Reward={ItemId="portableautoturretcryogenics"; PassOwner=true;};
			});
			leaf(77, {
				Reward={ItemId="eggnog";};
			});

			leaf(80, {
				Reward={ItemId="gold"; Quantity=50; PassOwner=true;};
			});
			leaf(83, {
				Reward={ItemId="snowsledge"; PassOwner=true;};
			});
			leaf(87, {
				Reward={ItemId="gingerbreadman";};
			});

			leaf(90, {
				Reward={ItemId="gold"; Quantity=50; RequiresPremium=true;};
			});
			leaf(93, {
				Reward={ItemId="tacticalbowneondeath"; PassOwner=true;};
			});
			leaf(97, {
				Reward={ItemId="eggnog";};
			});

			leaf(100, {
				Reward={ItemId="gold"; Quantity=50; PassOwner=true;};
			});
			
		};
	};


	-- MARK: rotd3
	local STORY_ACCCESSGRANTED = "storyaccessgranted";
	library:Add{
		Id = "rotd3";
		EndUnixTime = 1798808400; --1790726400;

		Title = "Revived 3.0";
		Icon = "rbxassetid://79371010030621";
		Desc = "Unlock the Revived 3.0 Event Pass to claim more rewards!";

		FreeUnlockInfo = {
			Label = "Unlock for free if you are a player before 1st June 2026.";
			DateStr = "June 1st 2026";
			UnixTime = 1780318800;
		};

		CardsActive = true;

		
		Tree = newTree{
			leaf(0, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			--
			leaf(1, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(3, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="dufflebaghighvis"; PassOwner=true;};
			});
			leaf(5, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(6, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(9, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="knightshelmetcorrupted"; PassOwner=true;};
			});

			leaf(10, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			
			leaf(12, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(15, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="leatherglovessurgical";};
			});

			leaf(18, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(21, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(24, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="vexglovesdisposal"; PassOwner=true;};
			});

			leaf(27, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(30, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(33, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="greavesandsabatonscorrupted"; PassOwner=true;};
			});

			leaf(36, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(39, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(42, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="dualuzichevrons";};
			});

			leaf(45, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(48, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(51, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="tirearmorlegion"; PassOwner=true;};
			});

			leaf(54, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(57, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(60, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="militarybootsjades"; PassOwner=true;};
			});
			
			leaf(63, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(66, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(69, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="skinstuds";};
			});

			leaf(72, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(75, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(78, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="mercskneepadsastropads"; PassOwner=true;};
			});

			leaf(81, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(84, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(87, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="gasmaskjades"; PassOwner=true;};
			});
			
			leaf(90, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(93, {
				Story={Id=STORY_ACCCESSGRANTED;};
			});
			leaf(96, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="highvisjacketterra";};
			});

			leaf(99, {
				Story={Id=STORY_ACCCESSGRANTED;};
				Reward={ItemId="militaryglovesastrogaunts"; PassOwner=true;};
			});
		};
	};

	-- MARK: Winterfal 2026
	library:Add{
		Id = "winterfal26";
		EndUnixTime = 1803772800;

		Title = "Winterfal 2026";
		Icon = "rbxassetid://125482397634613";
		Desc = "Unlock the Winterfal 2026 Event Pass to claim more rewards!";
		-- BpPage = script.BpPages.winterfal26;

		Tree = newTree{
			leaf(0, {
				Reward={ItemId="eggnog";};
			});
			--
			leaf(5, {
				Reward={ItemId="skinpresents";};
			});
			leaf(10, {
				Reward={ItemId="tomeoftweaks";};
			});
			leaf(15, {
				Reward={ItemId="juggernog";};
			});
			leaf(20, {
				Reward={ItemId="skinaurora";};
			});
			leaf(25, {
				Reward={ItemId="tomeoftweaks";};
			});
			leaf(30, {
				Reward={ItemId="santahataurora";};
			});
			leaf(25, {
				Reward={ItemId="colorcustom";};
			});
			leaf(30, {
				Reward={ItemId="hardhatsanta";};
			});
		};
	};


	library.init();
end

return library;