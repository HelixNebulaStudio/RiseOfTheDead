local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--== Configuration;
local RunService = game:GetService("RunService");

local modGlobalVars = shared.require(game.ReplicatedStorage:WaitForChild("GlobalVariables"));
local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibraryRotd);
local modBranchConfigurations = shared.require(game.ReplicatedStorage.Library.BranchConfigurations);
local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);

local library = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);

local ItemDropTypes = modGlobalVars.ItemDropsTypes;

local bpItemDropChance = 1/100;
local quan2m4 = {Min=2; Max=4};
--==

function library.onRequire()
	library:SetOnAdd(function(data)
		if data.CollectionName == nil then return end

		local maxTier = 1;
		for a=1, #data.Rewards do
			local rewardInfo = data.Rewards[a];

			local itemLib = modItemsLibrary:Find(rewardInfo.ItemId);
			if itemLib == nil then continue end;

			itemLib.CollectionRewardId = data.Id;
			itemLib.CollectionTier = rewardInfo.Tier;

			maxTier = math.max(maxTier, rewardInfo.Tier);
		end

		data.MaxCollectionTier = maxTier;
	end)
	
	library:Add{
		Id = "hordeattack_default";
		Name = "World Event: Horde Attack";
		Rewards={
			{ItemId="scarecrowbp"; Quantity=1; Chance=1/10;};
			{ItemId="barbedwoodenbp"; Quantity=1; Chance=1/10;};
			{ItemId="metalbarricadebp"; Quantity=1; Chance=1/10;};
			
			{ItemId="mk2grenade"; Quantity=1; Chance=1/32;};
			{ItemId="zricerahornbp"; Quantity=1; Chance=1/32;};
		};
	};

	library:Add{
		Id = "safehomebreach_default";
		Name = "World Event: Safehome Breach";
		Rewards={
			{ItemId="ticksnaretrapbp"; Quantity=1; Chance=1/10;};
			{ItemId="barbedmetalbp"; Quantity=1; Chance=1/10;};
			{ItemId="gastankiedbp"; Quantity=1; Chance=1/10;};
			
			{ItemId="vexlingbp"; Quantity=1; Chance=1/32;};
			{ItemId="floodlightsbp"; Quantity=1; Chance=1/32;};
		};
	};
	

	library:Add{
		Id="RegionDrop:Mall Street";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Kat";}; Chance=1/500;};
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Rachel";}; Chance=1/500;};
		};
	};

	library:Add{
		Id="RegionDrop:Residential Street";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Rafael";}; Chance=1/50;};
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Scarlett";}; Chance=1/500;};
		};
	};

	library:Add{
		Id="RegionDrop:Harbor Crash Site";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Jackie";}; Chance=1/50;};
			{Type=ItemDropTypes.Tool; ItemId="wantedposter"; ItemValues={WantedNpc="Zoey";}; Chance=1/500;};
		};
	};


	-- MARK: Survival;
		--{Wave=13; ItemId="dualuziparts1"; Quantity=1; Chance=0.075;};
		--{Wave=13; ItemId="rechamber1216parts1"; Quantity=1; Chance=0.075;};
	

	library:Add{
		Id="npctask:foodscavenge";
		Rewards={
			{Index=1; ItemId="cannedbeans"; Quantity={Min=3; Max=6}; Chance=1;};
			{Index=1; ItemId="chocobar"; Quantity={Min=3; Max=6}; Chance=1;};
			{Index=1; ItemId="cannedfish"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="sandwich"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="bloxycola"; Quantity=1; Chance=1/8;};
			{Index=1; ItemId="annihilationsoda"; Quantity=1; Chance=1/8;};
			{Index=1; ItemId="energydrink"; Quantity=1; Chance=1/16;};
		};
	};
	

	library:Add{
		Id="npctask:componentscavenge";
		Rewards={
			{Index=1; ItemId="metalpipes"; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="igniter"; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="gastank"; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="gears"; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="battery"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="liquidmetalpolish"; Quantity=1; Chance=1/16;};
		};
	};

	--MARK: Holiday Rewards:
	library:Add{
		Id="easteregg";
		Rewards={
			{Index=1; ItemId="metal"; Quantity={Min=10; Max=20}; Chance=1;};
			{Index=1; ItemId="wood"; Quantity={Min=10; Max=20}; Chance=7/10;};
			{Index=1; ItemId="glass"; Quantity={Min=10; Max=20}; Chance=7/10;};
			
			{Index=1; ItemId="bunnyplush"; Quantity=1; Chance=7/10;};
			{Index=1; ItemId="coloreaster"; Quantity=1; Chance=1/5;};
			{Index=1; ItemId="skineaster"; Quantity=1; Chance=1/5;};
			{Index=1; ItemId="crowbar"; Quantity=1; Chance=1/5;};
			
			{Index=1; ItemId="m9legacy"; Quantity=1; Chance=4.7/100;};
		};
		SpecialEvent="Easter";
	};

	library:Add{
		Id="easteregg2021";
		Rewards={
			{Index=1; ItemId="metal"; Quantity={Min=10; Max=20}; Chance=1;};
			{Index=1; ItemId="wood"; Quantity={Min=10; Max=20}; Chance=6/10;};
			{Index=1; ItemId="glass"; Quantity={Min=10; Max=20}; Chance=6/10;};

			{Index=1; ItemId="m9legacy"; Quantity=1; Chance=6/10;};
			{Index=1; ItemId="crowbar"; Quantity=1; Chance=6/10;};
			{Index=1; ItemId="coloreaster"; Quantity=1; Chance=4/10;};
			{Index=1; ItemId="skineaster"; Quantity=1; Chance=4/10;};
			{Index=1; ItemId="dufflebageaster1"; Quantity=1; Chance=4/10;};
			{Index=1; ItemId="dufflebageaster2"; Quantity=1; Chance=4/10;};
			
			{Index=1; ItemId="chippyplush"; Quantity=1; Chance=10/100;};
		};
		SpecialEvent="Easter";
	};

	library:Add{
		Id="easteregg2023";
		Rewards={
			{Index=1; ItemId="m9legacy"; Quantity=1; Chance=1;};
			
			{Index=1; ItemId="hardhatcherryblossom"; Quantity=1; Chance=2/10;};
			{Index=1; ItemId="highvisjacketfallenleaves"; Quantity=1; Chance=2/10;};
			{Index=1; ItemId="scraparmorcherryblossom"; Quantity=1; Chance=2/10;};

			{Index=1; ItemId="liquidmetalpolish"; Quantity=1; Chance=4/10;};
			{Index=1; ItemId="skineaster2023"; Quantity=1; Chance=4/10;};
			
			{Index=1; ItemId="wantedposter"; Quantity=1; Chance=6/10;};
			{Index=1; ItemId="annihilationsoda"; Quantity=1; Chance=6/10;};

			{Index=1; ItemId="chippyplush"; Quantity=1; Chance=10/100;};
			{Index=1; ItemId="zriceraskullinferno"; Quantity=1; Chance=4/100;};
		};
		SpecialEvent="Easter";
	};

	library:Add{
		Id="xmaspresent";
		Rewards={
			{Index=1; ItemId="cloth"; Quantity={Min=10; Max=40}; Chance=1;};
			{Index=1; ItemId="gingerbreadman"; Quantity=1; Chance=1;};
			{Index=1; ItemId="eggnog"; Quantity=1; Chance=1;};
			
			{Index=1; ItemId="shotgunautomod"; Quantity=1; Chance=7/10;};
			{Index=1; ItemId="sniperpiercingmod"; Quantity=1; Chance=7/10;};
			{Index=1; ItemId="wood"; Quantity={Min=10; Max=20}; Chance=7/10;};
			{Index=1; ItemId="glass"; Quantity={Min=10; Max=20}; Chance=7/10;};
			{Index=1; ItemId="riflehyperdamagemod"; Quantity=1; Chance=1/2;};
			
			{Index=1; ItemId="m9legacy"; Quantity=1; Chance=8/100;};
		};
		SpecialEvent="Christmas";
	};

	library:Add{
		Id="xmaspresent2020";
		Rewards={
			{Index=1; ItemId="coal"; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="wood"; Quantity={Min=10; Max=20}; Chance=7/10;};
			{Index=1; ItemId="glass"; Quantity={Min=10; Max=20}; Chance=7/10;};
			{Index=1; ItemId="gps"; Quantity=1; Chance=7/10;};
			
			{Index=1; ItemId="gingerbreadman"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="eggnog"; Quantity=1; Chance=1/4;};

			{Index=1; ItemId="snowman"; Quantity=1; Chance=1/8;};
			{Index=1; ItemId="naughtycane"; Quantity=1; Chance=1/8;};
			{Index=1; ItemId="tomeoftweaks"; Quantity=1; Chance=1/8;};
			
			{Index=1; ItemId="xmassweater"; Quantity=1; Chance=8/100;};
			{Index=1; ItemId="santahat"; Quantity=1; Chance=8/100;};
			{Index=1; ItemId="greensantahat"; Quantity=1; Chance=1/1000;};
		};
		SpecialEvent="Christmas";
	};

	library:Add{
		Id="xmaspresent2021";
		Rewards={
			{Index=1; ItemId="coal"; Quantity={Min=1; Max=2}; Chance=1;};

			{Index=1; ItemId="snowman"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="disguisekitxmas"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="leatherglovesxmasred"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="leatherglovesxmasgreen"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="disguisekit"; Quantity=1; Chance=1/4;};
			{Index=1; ItemId="santahat"; Quantity=1; Chance=1/4;};
			
			{Index=1; ItemId="leatherglovesxmasrgb"; Quantity=1; Chance=1/8;};
			{Index=1; ItemId="gasmaskxmas"; Quantity=1; Chance=1/8;};
		};
		SpecialEvent="Christmas";
	};


	library:Add{
		Id="xmaspresent2022";
		Rewards={
			{Index=1; ItemId="snowballs"; Quantity=1; Chance=1;};
			{Index=1; ItemId="santahat"; Quantity=1; Chance=1;};
			{Index=1; ItemId="naughtycane"; Quantity=1; Chance=1;};

			{Index=1; ItemId="xmassweatergreen"; Quantity=1; Chance=1;};
			{Index=1; ItemId="xmassweateryellow"; Quantity=1; Chance=1;};
			
			{Index=1; ItemId="fotlcardgame"; Quantity=1; Chance=1/2;};
			{Index=1; ItemId="santahatwinterfest"; Quantity=1; Chance=1/2;};
			{Index=1; ItemId="mercskneepadswinterfest"; Quantity=1; Chance=1/4;};
			
		};
		SpecialEvent="Christmas";
	};

	library:Add{
		Id="xmaspresent2023";
		Rewards={
			{Index=1; ItemId="desolatorheavytoygun"; Quantity=1; Chance=1;};
			{Index=1; ItemId="czevo3asiimov"; Quantity=1; Chance=1;};
			{Index=1; ItemId="rusty48blaze"; Quantity=1; Chance=1;};
			{Index=1; ItemId="survivorsoutpostunlockpapers"; Quantity=1; Chance=1;};
			{Index=1; ItemId="bunkerunlockpapers"; Quantity=1; Chance=1;};
		};
		SpecialEvent="Christmas";
	};

	library:Add{
		Id="xmaspresent2024";
		Rewards={
			{Index=1; ItemId="santahatred"; Quantity=1; Chance=1;};
			{Index=1; ItemId="santahatblue"; Quantity=1; Chance=1;};
			{Index=1; ItemId="santahatgreen"; Quantity=1; Chance=1;};
			{Index=1; ItemId="santahatyellow"; Quantity=1; Chance=1;};
			{Index=1; ItemId="xmassweatersnowflakegreen"; Quantity=1; Chance=1;};
			{Index=1; ItemId="xmassweatersnowflakeblue"; Quantity=1; Chance=1;};
			{Index=1; ItemId="brownbeltxmaspink"; Quantity=1; Chance=1;};
			{Index=1; ItemId="ammopouchnight"; Quantity=1; Chance=1;};
			{Index=1; ItemId="ammopouchhexcamo"; Quantity=1; Chance=1;};
			{Index=1; ItemId="p250toygun"; Quantity=1; Chance=1;};
			{Index=1; ItemId="arelshiftcrossgingerbread"; Quantity=1; Chance=1;};
			{Index=1; ItemId="grandgarandornaments"; Quantity=1; Chance=1;};
			{Index=1; ItemId="portableautoturretblue"; Quantity=1; Chance=1;};
			{Index=1; ItemId="snowsledgexmasgreen"; Quantity=1; Chance=1;};
		};
		SpecialEvent="Christmas";
	};

	--MARK: Event Pass
	library:Add{
		Id="bpseason1";
		Rewards={
			{ItemId="metalpipes"; Quantity={Min=1; Max=3}; Chance=1;};
			{ItemId="wires"; Quantity={Min=1; Max=3}; Chance=1;};
			{ItemId="circuitboards"; Quantity={Min=1; Max=3}; Chance=1;};
			{ItemId="gears"; Quantity={Min=1; Max=3}; Chance=1;};
			{ItemId="rope"; Quantity={Min=1; Max=3}; Chance=1;};
			
			{ItemId="zricerahorn"; Quantity=1; Chance=0.5;};
			{ItemId="vexling"; Quantity=1; Chance=0.5;};
			{ItemId="nekronparticulatecache"; Quantity=1; Chance=0.5;};

			{ItemId="purplelemon"; Quantity=1; Chance=0.25;};
			{ItemId="tomeoftweaks"; Quantity=1; Chance=0.25;};
			
			{ItemId="clothbagmasksuits"; Quantity=1; Chance=0.125;};
		};
	};

	library:Add{
		Id="bphalloween1";
		Rewards={
			{ItemId="coal"; Quantity={Min=10; Max=15}; Chance=1;};
			{ItemId="sulfur"; Quantity={Min=10; Max=15}; Chance=1;};
			{ItemId="explosives"; Quantity=1; Chance=1;};
			{ItemId="gold"; Quantity=20; Chance=1;};

			{ItemId="divinggogglesred"; Quantity=1; Chance=0.5;};
			{ItemId="jackolantern"; Quantity=1; Chance=0.5;};
			{ItemId="sr308slaughterwoods"; Quantity=1; Chance=0.5;};
			{ItemId="nekrostrenchhauntedpumpkin"; Quantity=1; Chance=0.5;};
			{ItemId="armwrapscbsghosts"; Quantity=1; Chance=0.5;};
			{ItemId="skullmaskgold"; Quantity=1; Chance=0.5;};
			{ItemId="maraudersmaskcbspumpkins"; Quantity=1; Chance=0.5;};
			{ItemId="clothbagmaskcbsskulls"; Quantity=1; Chance=0.5;};
			{ItemId="vectorxpossession"; Quantity=1; Chance=0.5;};

			{ItemId="balaclavasuits"; Quantity=1; Chance=0.125;};
		};
	};

	library:Add{
		Id="bp5years";
		Rewards={
			{ItemId="coal"; Quantity={Min=10; Max=15}; Chance=1;};
			{ItemId="sulfur"; Quantity={Min=10; Max=15}; Chance=1;};
			{ItemId="explosives"; Quantity=1; Chance=1;};
			{ItemId="gold"; Quantity=20; Chance=1;};

			{ItemId="colorcustom"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="divinggoggleswhite"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="mercskneepadscarbonfiberblack"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="sr308horde"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="fedorauvunwrapped"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="maraudersmaskrisingsun"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="militarybootsgold"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="nekrostrenchgreen"; Quantity=1; Chance=0.5; TokensAmount=2;};
			{ItemId="nekrostrenchblue"; Quantity=1; Chance=0.5; TokensAmount=2;};

			{ItemId="highvisjacketsuits"; Quantity=1; Chance=0.125; TokensAmount=4;};
		};
	};

	library:Add{
		Id="slaughterfestcandybag";
		Rewards={
			{Index=1; ItemId="zombiejello"; Quantity=1; Chance=1;};
			{Index=1; ItemId="eyeballgummies"; Quantity=1; Chance=1;};
			{Index=1; ItemId="spookmallow"; Quantity=1; Chance=1;};
			{Index=1; ItemId="cherrybloodbar"; Quantity=1; Chance=1;};
			{Index=1; ItemId="wickedtaffy"; Quantity=1; Chance=1;};

			{Index=2; ItemId="zombiejello"; Quantity=1; Chance=1;};
			{Index=2; ItemId="eyeballgummies"; Quantity=1; Chance=1;};
			{Index=2; ItemId="spookmallow"; Quantity=1; Chance=1;};
			{Index=2; ItemId="cherrybloodbar"; Quantity=1; Chance=1;};
			{Index=2; ItemId="wickedtaffy"; Quantity=1; Chance=1;};

			{Index=3; ItemId="zombiejello"; Quantity=1; Chance=1;};
			{Index=3; ItemId="eyeballgummies"; Quantity=1; Chance=1;};
			{Index=3; ItemId="spookmallow"; Quantity=1; Chance=1;};
			{Index=3; ItemId="cherrybloodbar"; Quantity=1; Chance=1;};
			{Index=3; ItemId="wickedtaffy"; Quantity=1; Chance=1;};
		};
		SpecialEvent="Halloween";
	};

	library:Add{
		Id="slaughterfestcauldron";
		Rewards={
			{ItemId="skincutebutscary"; Quantity=1; Chance=1; Tier=1;};
			
			{ItemId="clothbagmaskcbsskulls"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="armwrapscbsghosts"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="maraudersmaskcbspumpkins"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="brownleatherbootsblack"; Quantity=1; Chance=1; Tier=2;};
			{ItemId="aproncarnage"; Quantity=1; Chance=1; Tier=2;};

			{ItemId="tophat"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="clownmask"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="skullmask"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="maraudersmask"; Quantity=1; Chance=1; Tier=1;};

			{ItemId="sr308slaughterwoods"; Quantity=1; Chance=1; Tier=1;};
			
			{ItemId="nekrostrenchhauntedpumpkin"; Quantity=1/10; Chance=1; Tier=2;};
			{ItemId="skullmaskgold"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="jackolanternhaunted"; Quantity=1; Chance=1/10; Tier=3;};
			{ItemId="maraudersmaskghastlyglow"; Quantity=1; Chance=1/10; Tier=2;};

			{ItemId="jackolantern"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="clownmaskus"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="clownmaskmissjoyful"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="maraudersmaskblue"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="tophatgrey"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="tophatpurple"; Quantity=1; Chance=1/10; Tier=2;};
			{ItemId="tophatred"; Quantity=1; Chance=1/10; Tier=2;};
			
			{ItemId="maraudersmaskrisingsun"; Quantity=1; Chance=1/40; Tier=3;};
			{ItemId="tophatgold"; Quantity=1; Chance=1/40; Tier=3;};
			{ItemId="tirearmorhaunted"; Quantity=1; Chance=1/40; Tier=3;};
			{ItemId="ammopouchghastlyglow"; Quantity=1; Chance=1/40; Tier=3;};

			{ItemId="slaughterwoodsunlockpapers"; Quantity=1; Chance=1/100; Tier=4;};
			{ItemId="vectorxpossession"; Quantity=1; Chance=1/100; Tier=4;};
			{ItemId="nvghaunted"; Quantity=1; Chance=1/100; Tier=4;};
			{ItemId="scraparmorghastlyglow"; Quantity=1; Chance=1/100; Tier=4;};

			{ItemId="skinhalloweenpixelart"; Quantity=1; Chance=1/10000; Tier=5;};
		};
		SpecialEvent="Halloween";
	};

	library:Add{
		Id="slaughterfestcandyrecipes2024";
		Rewards={
			{ItemId="jackolanternhaunted"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="tirearmorhaunted"; Quantity=1; Chance=1; Tier=2;};
			{ItemId="nvghaunted"; Quantity=1; Chance=1; Tier=3;};

			{ItemId="brownleatherbootsblack"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="aproncarnage"; Quantity=1; Chance=1; Tier=2;};
		};
		SpecialEvent="Halloween";
	};

	library:Add{
		Id="slaughterfestcandyrecipes2025";
		Rewards={
			{ItemId="maraudersmaskghastlyglow"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="scraparmorghastlyglow"; Quantity=1; Chance=1; Tier=2;};
			{ItemId="ammopouchghastlyglow"; Quantity=1; Chance=1; Tier=3;};
			
		};
		SpecialEvent="Halloween";
	};

	library:Add{
		Id="slaughterfestcandyrecipes2026";
		Rewards={
			{ItemId="pouchvestcarnage"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="clownmaskcarnage"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="portableautoturretcarnage"; Quantity=1; Chance=1; Tier=1;};
		};
		SpecialEvent="Halloween";
	};


	library:Add{
		Id="frostivus2024";
		Rewards={
			{ItemId="xmaspresent2024"; Quantity=1; Chance=1;}; -- TokensAmount=5;
		};
	};

	library:Add{
		Id="rotd3";
		CollectionName = "Revive 3.0";
		Rewards={
			{ItemId="leatherglovessurgical"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="dualuzichevrons"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="skinstuds"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="vexglovesdisposal"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="knightshelmetcorrupted"; Tier=1; Quantity=1; Chance=1;};

			{ItemId="militarybootsjades"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="mercskneepadsastropads"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="greavesandsabatonscorrupted"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="gasmaskjades"; Tier=2; Quantity=1; Chance=1/6;};

			{ItemId="highvisjacketterra"; Tier=3; Quantity=1; Chance=1/20;};
			{ItemId="tirearmorlegion"; Tier=3; Quantity=1; Chance=1/20;};
			{ItemId="dufflebaghighvis"; Tier=3; Quantity=1; Chance=1/20;};

			{ItemId="militaryglovesastrogaunts"; Tier=4; Quantity=1; Chance=1/100;};
			{ItemId="cowboyhattreasures"; Tier=4; Quantity=1; Chance=1/100;};
		};
	};

	library:Add{
		Id="winterfal26";
		CollectionName = "Winterfal 2026";
		Rewards={
			{ItemId="skinpresents"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="skinaurora"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="greavesandsabatonshardware"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="portableautoturretaurora"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="hardhatsanta"; Tier=1; Quantity=1; Chance=1;};
			{ItemId="balaclavagingerbread"; Tier=1; Quantity=1; Chance=1;};
			
			{ItemId="knightshelmetpermafrost"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="ammopouchaurora"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="eodvestdiamonds"; Tier=2; Quantity=1; Chance=1/6;};
			{ItemId="mercskneepadspigiron"; Tier=2; Quantity=1; Chance=1/6;};

			{ItemId="survivorsbackpackaurora"; Tier=3; Quantity=1; Chance=1/20;};
			{ItemId="tirearmorpigiron"; Tier=3; Quantity=1; Chance=1/20;};
			{ItemId="eodvesthardware"; Tier=3; Quantity=1; Chance=1/20;};
			
			{ItemId="nekrostrenchpermafrost"; Tier=4; Quantity=1; Chance=1/100;};
			{ItemId="highvisjacketsanta"; Tier=4; Quantity=1; Chance=1/100;};

			{ItemId="nekrostrenchgingerbread"; Tier=5; Quantity=1; Chance=1/1000;};
		};
	};

	

	--MARK: Offerings
	library:Add{
		Id = "crimsonofferings";
		Rewards = {
			-- 1
			{ItemId="leatherglovesred"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="gasmaskwhite"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="p250toygun"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="divinggogglesred"; Quantity=1; Chance=1; Tier=1;};
			{ItemId="plankarmormaple"; Quantity=1; Chance=1; Tier=1;};

			-- 2
			{ItemId="clownmaskus"; Quantity=1; Chance=1/2; Tier=2;};
			{ItemId="scraparmorcopper"; Quantity=1; Chance=1/2; Tier=2;};
			{ItemId="armwrapsrat"; Quantity=1; Chance=1/2; Tier=2;};

			-- 3
			{ItemId="rusty48blaze"; Quantity=1; Chance=1/4; Tier=3;};
			{ItemId="gasmaskunionjack"; Quantity=1; Chance=1/4; Tier=3;};
			{ItemId="dufflebagstreetart"; Quantity=1; Chance=1/4; Tier=3;};

			-- 4
			{ItemId="nekrostrenchblaze"; Quantity=1; Chance=1/8; Tier=4;};

			-- 5
			{ItemId="tirearmorred"; Quantity=1; Chance=1/16; Tier=5;};
		};
	};
	library:Add{
		Id = "azureofferings";
		Rewards = {
			-- 1
			{ItemId = "gasmaskblue"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "disguisekitwhite"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "inflatablebuoyrat"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "ammopouchnight"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "divinggogglesyellow"; Quantity = 1; Chance = 1; Tier=1;};
			
			-- 2
			{ItemId = "portableautoturretblue"; Quantity = 1; Chance = 1/2; Tier=2;};
			{ItemId = "prisonshirtblue"; Quantity = 1; Chance = 1/2; Tier=2;};
			{ItemId = "prisonpantsblue"; Quantity = 1; Chance = 1/2; Tier=2;};

			-- 3
			{ItemId = "eodvestblue"; Quantity = 1; Chance = 1/4; Tier=3;};
			{ItemId = "dufflebagarticscape"; Quantity = 1; Chance = 1/4; Tier=3;};
			{ItemId = "pouchvestwhite"; Quantity = 1; Chance = 1/4; Tier=3;};

			-- 4
			{ItemId = "scraparmorbiox"; Quantity = 1; Chance = 1/8; Tier=4;};

			-- 5
			{ItemId = "cowboyhatbluetrim"; Quantity = 1; Chance = 1/16; Tier=5;};
		};
	};
	library:Add{
		Id = "sageofferings";
		Rewards = {
			-- 1
			{ItemId = "gasmaskyellow"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "brownbeltwhite"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "plankarmorash"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "arelshiftcrossantique"; Quantity = 1; Chance = 1; Tier=1;};
			{ItemId = "desolatorheavytoygun"; Quantity = 1; Chance = 1; Tier=1;};

			-- 2
			{ItemId = "watchyellow"; Quantity = 1; Chance = 1/2; Tier=2;};
			{ItemId = "ammopouchhexcamo"; Quantity = 1; Chance = 1/2; Tier=2;};
			{ItemId = "militarybootsforest"; Quantity = 1; Chance = 1/2; Tier=2;};

			-- 3
			{ItemId = "dufflebagvintage"; Quantity = 1; Chance = 1/4; Tier=3;};
			{ItemId = "dufflebagfancy"; Quantity = 1; Chance = 1/4; Tier=3;};
			{ItemId = "czevo3asiimov"; Quantity = 1; Chance = 1/4; Tier=3;};

			-- 4
			{ItemId = "survivorsbackpackstreetart"; Quantity = 1; Chance = 1/8; Tier=4;};

			-- 5
			{ItemId = "dufflebagfirstaidgreen"; Quantity = 1; Chance = 1/16; Tier=5;};
		};
	};


	local ItemDropTypes = modGlobalVars.ItemDropsTypes;
	local SpecialEvent = modConfigurations.SpecialEvent;

	local isPrivateWorld = not modBranchConfigurations.WorldInfo.PublicWorld;

	library:Add{
		Id="zombie";
		Name="Zombies";
		Rewards={
			{Type=ItemDropTypes.Metal; ItemId="metal"; Quantity=quan2m4; Chance=1/2.2;};
			{Type=ItemDropTypes.Cloth; ItemId="cloth"; Quantity=quan2m4; Chance=1/4;};
			{Type=ItemDropTypes.Tool; ItemId="cannedbeans"; Chance=1/24;};
			{Type=ItemDropTypes.Tool; ItemId="chocobar"; Chance=1/24;};
			{Type=ItemDropTypes.Blueprint; ItemId="pistolreloadspeedbp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="pistolammocapbp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="shotgunreloadspeedbp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="shotgunammocapbp"; Chance=bpItemDropChance;};
			(isPrivateWorld and {Type=ItemDropTypes.Screws; ItemId="screws"; Quantity={Min=4; Max=6}; Chance=1/3;} or nil);

			(SpecialEvent.Christmas and {Type=ItemDropTypes.Coal; ItemId="coal"; Quantity=quan2m4; Chance=1/10;} or nil);
			--(SpecialEvent.Easter and {Type=ItemDropTypes.Tool; ItemId="easteregg2023"; Quantity=1; Chance=4/100;} or nil);
		};
	};

	library:Add{
		Id="leaper";
		Name="Leaper";
		Rewards={
			{Type=ItemDropTypes.Screws; ItemId="screws"; Quantity={Min=10; Max=12}; Chance=1/4;};
			{Type=ItemDropTypes.Blueprint; ItemId="subdamagebp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="subfireratebp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="shotgundamagebp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="shotgunfireratebp"; Chance=bpItemDropChance;};
		};
	};

	library:Add{
		Id="ticks";
		Name="Ticks";
		Rewards={
			{Type=ItemDropTypes.Adhesive; ItemId="adhesive"; Quantity={Min=10; Max=12}; Chance=1/4;};
			{Type=ItemDropTypes.Blueprint; ItemId="binocularsbp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Rope; ItemId="rope"; Quantity={Min=2; Max=3}; Chance=1/100;};
			{Type=ItemDropTypes.MetalPipes; ItemId="metalpipes"; Quantity={Min=1; Max=1}; Chance=1/100;};
			{Type=ItemDropTypes.Igniter; ItemId="igniter"; Quantity={Min=1; Max=1}; Chance=1/100;};
			{Type=ItemDropTypes.GasTank; ItemId="gastank"; Quantity={Min=1; Max=1}; Chance=1/100;};
			{Type=ItemDropTypes.Tool; Quantity=1; ItemId="mk2grenade"; Chance=1/100;};
			
		};
	};

	library:Add{
		Id="heavy";
		Name="Heavy";
		Rewards={
			{Type=ItemDropTypes.Wood; ItemId="wood"; Quantity=quan2m4; Chance=1/2.2;};
			{Type=ItemDropTypes.Blueprint; ItemId="barbedwoodenbp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Blueprint; ItemId="explosivedamagebp"; Chance=bpItemDropChance;};
			{Type=ItemDropTypes.Battery; ItemId="battery"; Quantity={Min=1; Max=1}; Chance=1/100;};
			{Type=ItemDropTypes.Wires; ItemId="wires"; Quantity={Min=1; Max=1}; Chance=1/100;};
			{Type=ItemDropTypes.Motor; ItemId="motor"; Quantity={Min=1; Max=1}; Chance=1/100;};
		};
	};

	library:Add{
		Id="bloater";
		Name="Bloaters";
		Rewards={
			{ItemId="lens"; Quantity={Min=1; Max=2}; Chance=1/4;};
			{Type=ItemDropTypes.Blueprint; ItemId="stickygrenadebp"; Chance=1/50;};
			{Type=ItemDropTypes.Igniter; ItemId="igniter"; Quantity={Min=1; Max=1}; Chance=1/100;};
		};
	};

	library:Add{
		Id="growler";
		Name="Growler";
		Rewards={
			{Type=ItemDropTypes.Glass; ItemId="glass"; Quantity={Min=10; Max=12}; Chance=1/4;};
			{Type=ItemDropTypes.Tool; ItemId="molotov"; Chance=1/50;};
			{Type=ItemDropTypes.NekronScales; ItemId="nekronscales"; Quantity={Min=1; Max=2}; Chance=1/100;};
			{Type=ItemDropTypes.Battery; ItemId="battery"; Quantity={Min=1; Max=1}; Chance=1/100;};
		};
	};

	library:Add{
		Id="tendrils";
		Name="Tendrils";
		Rewards={
			{Type=ItemDropTypes.Rope; ItemId="rope"; Quantity={Min=3; Max=4}; Chance=1;};
			{Type=ItemDropTypes.NekronScales; ItemId="nekronscales"; Quantity={Min=10; Max=25}; Chance=1;};
		};
	};

	--== Bandits;
	library:Add{
		Id="bandit";
		Name="Bandits";
		Rewards={
			{Type=ItemDropTypes.Metal; ItemId="metal"; Quantity=quan2m4; Chance=1/4;};
			{Type=ItemDropTypes.Cloth; ItemId="cloth"; Quantity=quan2m4; Chance=1/5;};
			{Type=ItemDropTypes.Glass; ItemId="glass"; Quantity={Min=1; Max=2}; Chance=1/16;};
			{Type=ItemDropTypes.Wood; ItemId="wood"; Quantity=quan2m4; Chance=1/16;};
			
			{Type=ItemDropTypes.Mod; ItemId="beltslotsmod"; Chance=1/32;};
		};
	};

	--== Crate Rewards;

	-- MARK: sundaysGift : 20
	library:Add{
		Id="sundaysGift";
		Level=20;
		Rewards={
			{Index=1; ItemId="metal"; Quantity=35; Chance=1;};
			{Index=2; ItemId="pistolhappyautomod"; Chance=1;};
		};
	};

	-- MARK: underbridgeGift : 50
	library:Add{
		Id="underbridgeGift";
		Level=50;
		Rewards={
			{Index=1; ItemId="shotgunhappyautomod"; Chance=1;};
			{Index=2; ItemId="gastank"; Quantity=1; Chance=1;};
		};
	};

	-- MARK: mallGift : 150
	library:Add{
		Id="mallGift";
		Level=150;
		Rewards={
			{Index=1; ItemId="energydrink"; Quantity=1; Chance=1;};
			{Index=2; ItemId="sniperskullcrackmod"; Chance=1;};
		};
	};

	-- MARK: clinicGift : 250
	library:Add{
		Id="clinicGift";
		Level=250;
		Rewards={
			{Index=1; ItemId="tomeoftweaks"; Quantity=1; Chance=1;};
			{Index=2; ItemId="energydrink"; Chance=1;};
		};
	};

	-- MARK: residentialGift : 300
	library:Add{
		Id="residentialGift";
		Level=300;
		Rewards={
			{Index=1; ItemId="liquidmetalpolish"; Quantity=4; Chance=1;};
			{Index=2; ItemId="fotlcardgame"; Chance=1;};
		};
	};

	-- MARK: harborGift : 380
	library:Add{
		Id="harborGift";
		Level=380;
		Rewards={
			{Index=1; ItemId="tomeoftweaks"; Quantity=1; Chance=1;};
			{Index=2; ItemId="vectorxbp"; Chance=1;};
		};
	};

	local modBpChance = 1/2;
	local weaponBpChance = 3/4;
	local componentChance = 1/3;
	local commodityChance = 1/3;

	-- MARK: prisoner
	library:Add{
		Id="prisoner";
		Rewards={
			{Index=1; ItemId="metal"; Quantity={Min=16; Max=25}; Chance=1;};
			{Index=1; ItemId="metalpipes"; Quantity=1; Chance=1;};
			{Index=1; ItemId="igniter"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="subreloadspeedbp";  Chance=modBpChance;};
			{Index=2; ItemId="subammocapbp";  Chance=modBpChance;};
			{Index=2; ItemId="boomboxbp"; Quantity=1; Chance=commodityChance;};
			
			{Index=3; ItemId="tec9bp";  Chance=weaponBpChance;};
			{Index=3; ItemId="survivalknife";  Chance=3/10;};
			
			{Index=4; ItemId="prisonshirt"; HardMode=true; Chance=1;};
			{Index=4; ItemId="prisonpants"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: tanker
	library:Add{
		Id="tanker";
		Rewards={
			{Index=1; ItemId="wood"; Quantity={Min=3; Max=8}; Chance=1;};
			{Index=1; ItemId="igniter"; Quantity=1; Chance=1;};
			{Index=1; ItemId="gastank"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="shotgundamagebp"; Chance=modBpChance;};
			{Index=2; ItemId="shotgunfireratebp"; Chance=modBpChance;};
			{Index=2; ItemId="portablestovebp"; Quantity=1; Chance=commodityChance;};

			{Index=3; ItemId="sawedoffbp"; Chance=weaponBpChance;};

			{Index=4; ItemId="balaclava"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: fumes
	library:Add{
		Id="fumes";
		Rewards={
			{Index=1; ItemId="glass"; Quantity={Min=3; Max=5}; Chance=1;};
			{Index=1; ItemId="gastank"; Quantity=1; Chance=1;};
			{Index=1; ItemId="battery"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="subdamagebp";  Chance=modBpChance;};
			{Index=2; ItemId="subfireratebp";  Chance=modBpChance;};
			{Index=2; ItemId="lanternbp"; Quantity=1; Chance=commodityChance;};
			{Index=2; ItemId="chargerbp"; Quantity=1; Chance=commodityChance;};
			
			{Index=3; ItemId="mp7bp";  Chance=weaponBpChance;};

			{Index=4; ItemId="gasmasksovietfumes"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: corrosive
	library:Add{
		Id="corrosive";
		Rewards={
			{Index=1; ItemId="glass"; Quantity={Min=4; Max=8}; Chance=1;};
			{Index=1; ItemId="battery"; Quantity=1; Chance=1;};
			{Index=1; ItemId="wires"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="riflereloadspeedbp";  Chance=modBpChance;};
			{Index=2; ItemId="rifleammocapbp";  Chance=modBpChance;};
			
			{Index=3; ItemId="m4a4bp";  Chance=weaponBpChance;};
		};
	};

	-- MARK: zpider
	library:Add{
		Id="zpider";
		Rewards={
			{Index=1; ItemId="wood"; Quantity={Min=5; Max=12}; Chance=1;};
			{Index=1; ItemId="wires"; Quantity=1; Chance=1;};
			{Index=1; ItemId="motor"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="musicboxbp"; Quantity=1; Chance=modBpChance;};
			{Index=2; ItemId="sniperfireratebp";  Chance=modBpChance;};
			{Index=2; ItemId="sniperammocapbp";  Chance=modBpChance;};
			
			{Index=3; ItemId="awpbp";  Chance=weaponBpChance;};
		};
	};

	-- MARK: shadow
	library:Add{
		Id="shadow";
		Rewards={
			{Index=1; ItemId="glass"; Quantity={Min=7; Max=14}; Chance=1;};
			{Index=1; ItemId="motor"; Quantity=1; Chance=1;};
			{Index=1; ItemId="circuitboards"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="walkietalkiebp"; Chance=commodityChance;};
			{Index=2; ItemId="hmgreloadspeedmod";  Chance=modBpChance;};
			{Index=2; ItemId="hmgammocapmod";  Chance=modBpChance;};
			{Index=2; ItemId="largemedkitbp";  Chance=modBpChance;};
			
			{Index=3; ItemId="minigunbp";  Chance=weaponBpChance;};
		};
	};

	-- MARK: zomborg
	library:Add{
		Id="zomborg";
		Rewards={
			{Index=1; ItemId="glass"; Quantity={Min=40; Max=50}; Chance=1;};
			{Index=1; ItemId="circuitboards"; Quantity=1; Chance=1;};
			{Index=1; ItemId="lightbulb"; Quantity=1; Chance=componentChance;};
			
			{Index=2; ItemId="handgeneratorbp";  Chance=commodityChance;};
			{Index=2; ItemId="pistolammomagmod"; Chance=modBpChance;};
			{Index=2; ItemId="flinchcushioning"; Chance=modBpChance;};
			
			{Index=3; ItemId="basicgunpartbp"; Chance=1};
			{Index=3; ItemId="dualp250bp"; Chance=weaponBpChance;};
			{Index=3; ItemId="pickaxe"; Chance=3/10;};
		};
	};

	-- MARK: billies
	library:Add{
		Id="billies";
		Rewards={
			{Index=1; ItemId="wood"; Quantity={Min=50; Max=60}; Chance=1;};
			{Index=1; ItemId="lightbulb"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="spotlightbp";  Chance=commodityChance;};
			{Index=2; ItemId="explosivedamagebp";  Chance=modBpChance;};
			{Index=2; ItemId="explosiveammocapbp";  Chance=modBpChance;};
			
			{Index=3; ItemId="grenadelauncherbp";  Chance=weaponBpChance;};
			
			{Index=4; ItemId="strawhat"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: hectorshot
	library:Add{
		Id="hectorshot";
		Rewards={
			{Index=1; ItemId="rope"; Quantity={Min=5; Max=8}; Chance=1;};
			{Index=1; ItemId="tires"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="walkietalkiebp";  Chance=commodityChance;};
			{Index=2; ItemId="labcoat";  Chance=modBpChance;};
			{Index=2; ItemId="edgeddamagebp";  Chance=modBpChance;};
			
			{Index=3; ItemId="revolver454bp";  Chance=weaponBpChance;};
			
			{Index=4; ItemId="cowboyhat"; HardMode=true; Chance=1;};
			{Index=4; ItemId="brownleatherboots"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: zomborgprime
	library:Add{
		Id="zomborgprime";
		Rewards={
			{Index=1; ItemId="lens"; Quantity={Min=6; Max=8}; Chance=1;};
			{Index=1; ItemId="zricerahornbp"; Quantity=1; Chance=1;};
			{Index=1; ItemId="metalpipes"; Quantity={Min=2; Max=4}; Chance=1;};
			
			{Index=2; ItemId="explosiveradiusmod"; Chance=modBpChance;};
			{Index=2; ItemId="riflecritmultimod"; Chance=modBpChance;};
			{Index=2; ItemId="sniperdmgrevmod"; Chance=modBpChance;};
			{Index=2; ItemId="circuitboards"; Quantity={Min=1; Max=3}; Chance=1;};
			
			{Index=3; ItemId="at4bp"; Chance=weaponBpChance;};
		};
	};

	library:Add{
		Id="wintertreelum";
		Rewards={
			{Index=1; ItemId="xmaspresent2022"; Quantity=1; Chance=1;};
			{Index=2; ItemId="coal"; Quantity={Min=20; Max=35}; Chance=1;};
		};
	};

	--==Extreme;

	-- MARK: zricera
	library:Add{
		Id="zricera";
		Rewards={
			{Index=1; Weekday="Monday"; ItemId="hmgdamagemod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Tuesday"; ItemId="machete"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Wednesday"; ItemId="flamethrowerbp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Thursday"; ItemId="pyroammocapbp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Friday"; ItemId="flamethrowerbp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Saturday"; ItemId="pyrodamagebp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Sunday"; ItemId="pyrodamagebp"; Quantity=1; Chance=1;};

			{Index=2; ItemId="at4parts"; HardMode=true; Quantity=quan2m4; Chance=1;};
			{Index=2; ItemId="zriceraskull"; HardMode=true; Chance=1;};
		};
	};

	-- MARK: vexeron
	library:Add{
		Id="vexeron";
		Rewards={
			{Index=1; Weekday="Monday"; ItemId="riflehyperdamagemod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Tuesday"; ItemId="shotgunautomod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Wednesday"; ItemId="desolatorheavybp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Thursday"; ItemId="smgcritmultimod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Friday"; ItemId="desolatorheavybp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Saturday"; ItemId="spikedbat"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Sunday"; ItemId="spikedbat"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="rifledmgrevmod"; HardMode=true; Chance=modBpChance;};
			{Index=2; ItemId="sr308parts"; HardMode=true; Quantity=quan2m4; Chance=1;};
		};
	};

	library:Add{
		Id="pathoroth";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="annihilationsoda"; Chance=1/4;};
		};
	};

	-- MARK: mothena
	library:Add{
		Id="mothena";
		Rewards={
			{Index=1; Weekday="Monday"; ItemId="nekronparticulatecachebp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Tuesday"; ItemId="pacifistamuletmod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Wednesday"; ItemId="disguisekit"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Thursday"; ItemId="pacifistamuletmod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Friday"; ItemId="disguisekit"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Saturday"; ItemId="dufflebag"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Sunday"; ItemId="dufflebag"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="vectorxparts"; Quantity=quan2m4; Chance=1;};
		};
	};

	-- MARK: banditheli
	library:Add{
		Id="banditheli";
		Rewards={
			{Index=1; Weekday="Monday"; ItemId="bluntdamagebp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Tuesday"; ItemId="bluntknockbackmod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Wednesday"; ItemId="rec21bp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Thursday"; ItemId="shotgunslugmod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Friday"; ItemId="rec21bp"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Saturday"; ItemId="broomspear"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Sunday"; ItemId="broomspear"; Quantity=1; Chance=1;};

			{Index=2; ItemId="shotgundeadeyemod"; HardMode=true; Chance=modBpChance;};
			{Index=2; ItemId="rusty48parts"; HardMode=true; Quantity=quan2m4; Chance=1;};
		};
	};

	-- MARK: : veinofnekron
	library:Add{
		Id="veinofnekron";
		Rewards={
			{Index=1; Weekday="Monday"; ItemId="shovel"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Tuesday"; ItemId="ammorecyclermod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Wednesday"; ItemId="highvisjacket"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Thursday"; ItemId="shovel"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Friday"; ItemId="highvisjacket"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Saturday"; ItemId="smgshotsplittermod"; Quantity=1; Chance=1;};
			{Index=1; Weekday="Sunday"; ItemId="nekrosampmod"; Quantity=1; Chance=1;};
		};
	};

	--==Raid

	-- MARK: : factorycrate
	library:Add{
		Id="factorycrate";
		Rewards={
			{Index=1; ItemId="cannedbeans"; Quantity={Min=1; Max=2}; Chance=1;};

			{Index=2; ItemId="rifledamagebp"; Recyclable=true;  Chance=1;};
			{Index=2; ItemId="riflefireratebp"; Recyclable=true;  Chance=1;};
			{Index=2; ItemId="sniperfocusrate"; Recyclable=true;  Chance=1;};
			{Index=2; ItemId="metalpackage"; Recyclable=true;  Chance=1/8;};
		};
	};


	-- MARK: : officecrate
	library:Add{
		Id="officecrate";
		Rewards={
			{Index=1; ItemId="metalpipes"; Quantity=1; Chance=1;};
			{Index=1; ItemId="igniter"; Quantity=1; Chance=1;};
			{Index=1; ItemId="gastank"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="radiator"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="frostbp"; Recyclable=true; Quantity=1; Chance=0.5;};
			{Index=2; ItemId="riflehyperdamagemod"; Recyclable=true; Quantity=1; Chance=0.5;};
			{Index=2; ItemId="sniperdamagebp"; Recyclable=true; Quantity=1; Chance=0.5;};
		};
	};

	-- MARK: : tombschest
	library:Add{
		Id="tombschest";
		Rewards={
			{Index=1; ItemId="tacticalbowparts"; Quantity={Min=2; Max=3}; Chance=1;};
			
			{Index=2; ItemId="bowdamagebp"; Recyclable=true;  Chance=1;};
			{Index=2; ItemId="bowammocapbp"; Recyclable=true;  Chance=1;};
			{Index=2; ItemId="bowricochetmod"; Recyclable=true;  Chance=1/5;};
			
			{Index=3; ItemId="sledgehammer"; Recyclable=true;  Chance=1/2;};
			{Index=3; ItemId="onyxhoodie"; Recyclable=true;  Chance=1/100;};
			{Index=3; ItemId="onyxhoodiehood"; Recyclable=true;  Chance=1/1000;};
		};
	};

	-- MARK: railwayscrate
	library:Add{
		Id="railwayscrate";
		Rewards={
			{Index=1; ItemId="coal"; Quantity={Min=30; Max=60}; Chance=1;};
			
			{Index=2; ItemId="fnfalbp"; Recyclable=true; Chance=weaponBpChance;};
			{Index=2; ItemId="leathergloves"; Recyclable=true; Chance=weaponBpChance;};
			{Index=2; ItemId="gripmod"; Recyclable=true; Chance=modBpChance;};
			{Index=2; ItemId="swifthandsmod"; Recyclable=true; Chance=modBpChance;};
			{Index=2; ItemId="meleefurymod"; Recyclable=true; Chance=1/4;};
		};
	};

	-- MARK: banditcrate
	library:Add{
		Id="banditcrate";
		Rewards={
			{Index=1; ItemId="pulleymechanicsbp";  Chance=commodityChance;};
			
			{Index=1; ItemId="plankarmorbp"; Recyclable=true;  Chance=1;};
			{Index=1; ItemId="pointdamagebp"; Recyclable=true;  Chance=1;};
			{Index=1; ItemId="armorpointsmod"; Recyclable=true;  Chance=1/3;};
			{Index=1; ItemId="hmgrapidfiremod"; Recyclable=true;  Chance=1/3;};
			
			{Index=2; ItemId="nvg"; Recyclable=true;  Chance=1/100;};
		};
	};

	-- MARK: hbanditcrate
	library:Add{
		Id="hbanditcrate";
		Rewards={
			{Index=1; ItemId="scraparmorbp"; Recyclable=true; Chance=1;};

			{Index=1; ItemId="fireaxe"; Recyclable=true; Chance=1;};
			{Index=1; ItemId="warmongerscalesmod"; Recyclable=true; Chance=1/3;};
			{Index=1; ItemId="hmgrapidfiremod"; Recyclable=true; Chance=1/3;};
			{Index=1; ItemId="walkietalkiebp"; Chance=commodityChance;};

			{Index=1; ItemId="nvg"; Recyclable=true; Chance=3/100;};
		};
	};

	-- MARK: abandonedbunkercrate
	library:Add{
		Id="abandonedbunkercrate";
		Rewards={
			{Index=1; ItemId="rope"; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="abgreenkey"; Recyclable=true; Chance=1;};

			{Index=2; ItemId="arelshiftcrossbp"; Recyclable=true; Chance=weaponBpChance;};
			{Index=2; ItemId="newspaper"; Recyclable=true; Chance=1;};
			{Index=2; ItemId="bowdeadweightmod"; Recyclable=true; Chance=1;};
			{Index=2; ItemId="blacklightstick"; Recyclable=true; Chance=1;};
			
			{Index=3; ItemId="abandonedbunkermap"; Recyclable=true; Chance=1;};
		};
	};

	-- MARK: northstarcrate
	library:Add{
		Id="northstarcrate";
		Rewards={
			{Index=1; ItemId="metalpipes"; Quantity={Min=4; Max=5}; Chance=1;};
			{Index=1; ItemId="stickygrenade"; Chance=1;};

			{Index=2; ItemId="militarygloves"; Recyclable=true; Chance=weaponBpChance;};
			{Index=2; ItemId="skateboard"; Recyclable=true; Chance=1;};
			{Index=2; ItemId="pointguardbulwark"; Recyclable=true; Chance=7/10;};
			
		};
	};

	library:Add{
		Id="world1crates";
		Rewards={
			
		};
	};

	--== Survival;

	-- MARK: sectorfcrate
	library:Add{
		Id="sectorfcrate";
		Rewards={
			{Index=1; ItemId="advmedkit"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="metalpipes"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="wires"; Level=0; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="toxiccontainer"; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="toxicbp"; Recyclable=true; Quantity=1; Chance=8/10;};
			{Index=2; ItemId="brownbeltbp"; Recyclable=true; Quantity=1; Chance=7/10;};
			{Index=2; ItemId="subskullcrackmod"; Recyclable=true; Quantity=1; Chance=6/10;};

			{Index=3; ItemId="ak47bp"; Recyclable=true; Quantity=1; Chance=5/10;};
		};
	};

	-- MARK: ucsectorfcrate
	library:Add{
		Id="ucsectorfcrate";
		Rewards={
			{Index=1; ItemId="crowbar"; Level=0; Recyclable=true; Quantity=1; Chance=1;};
			{Index=1; ItemId="subdmgcalibremod"; Level=30; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=1; ItemId="militarybootsbp"; Level=50; Recyclable=true; Quantity=1; Chance=8/10;};
			{Index=1; ItemId="gasmask"; Level=70; Recyclable=true; Quantity=1; Chance=7/10;};
			{Index=1; ItemId="rifledmgcalibremod"; Level=90; Recyclable=true; Quantity=1; Chance=6/10;};

			{Index=2; ItemId="czevo3bp"; Recyclable=true; Quantity=1; Chance=5/10;};
		};
	};
	
	-- MARK: corruptedsectorfcrate
	library:Add{
		Id = "corruptedsectorfcrate";
		Name = "Corrupted Sector F Survival";
		Rewards = {
			{Wave=4; ItemId="stickygrenade"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="advmedkit"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="abgreenkey"; Quantity=1; Chance=1;};

			{Wave=8; ItemId="apron"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="hardhat"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="sandwich"; Quantity=1; Chance=1;};

			{Wave=10; ItemId="skullburstmod"; Quantity=1; Chance=0.3;};
			{Wave=11; ItemId="hydroponiccapsule"; Quantity=1; Chance=0.15;};
			{Wave=12; ItemId="boomerang"; Quantity=1; Chance=0.075;};
			{Wave=13; ItemId="rechamber1216parts1"; Quantity=1; Chance=0.038;};
			{Wave=14; ItemId="ammopouch"; Quantity=1; Chance=0.019;};
			{Wave=15; ItemId="rechamber1216bp"; Quantity=1; Chance=0.001;};
		};
		WaveBased=true;
	};

	-- MARK: prisoncrate
	library:Add{
		Id="prisoncrate";
		Rewards={
			{Index=1; ItemId="advmedkit"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="bloxycola"; Level=0; Quantity=1; Chance=9/10;};
			{Index=1; ItemId="igniter"; Level=0; Quantity=1; Chance=8/10;};

			{Index=2; ItemId="fermentationvatbp"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="matchbox"; Recyclable=true; Quantity=1; Chance=7/10;};
			{Index=2; ItemId="molotov"; Recyclable=true; Quantity=1; Chance=6/10;};

			{Index=3; ItemId="mariner590bp"; Recyclable=true; Quantity=1; Chance=5/10;};
		};
	};

	-- MARK: nprisoncrate
	library:Add{
		Id="nprisoncrate";
		Rewards={
			{Index=1; ItemId="motor"; Level=0; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="tires"; Quantity={Min=1; Max=2}; Chance=1;};

			{Index=2; ItemId="smgcritmultimod"; Level=30; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="thornmod"; Level=50; Recyclable=true; Quantity=1; Chance=8/10;};
			{Index=2; ItemId="pyroeverlastmod"; Level=70; Recyclable=true; Quantity=1; Chance=7/10;};

			{Index=3; ItemId="deaglebp"; Recyclable=true; Quantity=1; Chance=6/10;};
		};
	};

	-- MARK: corruptedprisoncrate
	library:Add{
		Id = "corruptedprisoncrate";
		Name = "Corrupted Prison Survival";
		Rewards = {
			{Wave=4; ItemId="stickygrenade"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="advmedkit"; Quantity={Min=1; Max=2}; Chance=1;};
			{Wave=4; ItemId="abgreenkey"; Quantity=1; Chance=1;};

			{Wave=8; ItemId="apron"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="hardhat"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="sandwich"; Quantity=1; Chance=1;};
			
			{Wave=10; ItemId="skullburstmod"; Quantity=1; Chance=0.3;};
			{Wave=11; ItemId="hydroponiccapsule"; Quantity=1; Chance=0.15;};
			{Wave=12; ItemId="boomerang"; Quantity=1; Chance=0.075;};
			{Wave=13; ItemId="grandgarandparts2"; Quantity=1; Chance=0.038;};
			{Wave=14; ItemId="ammopouch"; Quantity=1; Chance=0.019;};
			{Wave=15; ItemId="grandgarandbp"; Quantity=1; Chance=0.001;};
		};
		WaveBased=true;
	};

	-- MARK: sectordcrate
	library:Add{
		Id="sectordcrate";
		Rewards={
			{Index=1; ItemId="cannedfish"; Level=0; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="mk2grenade"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="gastank"; Level=0; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="healthmod"; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="vexlingbp"; Recyclable=true; Quantity=1; Chance=8/10;};
			{Index=2; ItemId="bluntknockoutmod"; Recyclable=true; Quantity=1; Chance=7/10;};

			{Index=3; ItemId="vexgloves"; Recyclable=true; Quantity=1; Chance=5/10;};
		};
	};


	-- MARK: ucsectordcrate
	library:Add{
		Id="ucsectordcrate";
		Rewards={
			{Index=1; ItemId="wires"; Level=0; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="sandwich"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="radiator"; Level=0; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="armwraps"; Level=30; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="riflecritmultimod"; Level=50; Recyclable=true; Quantity=1; Chance=8/10;};
			{Index=2; ItemId="sr308bp"; Level=70; Recyclable=true; Quantity=1; Chance=7/10;};
			{Index=2; ItemId="hazmathood"; Recyclable=true; Quantity=1; Chance=1/100;};
		};
	};

	-- MARK: corruptedsectordcrate
	library:Add{
		Id = "corruptedsectordcrate";
		Name = "Corrupted Sector D Survival";
		Rewards = {
			{Wave=4; ItemId="stickygrenade"; Quantity={Min=1; Max=2}; Chance=1;};
			{Wave=4; ItemId="advmedkit"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="abgreenkey"; Quantity=1; Chance=1;};

			{Wave=8; ItemId="apron"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="hardhat"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="sandwich"; Quantity=1; Chance=1;};

			{Wave=10; ItemId="skullburstmod"; Quantity=1; Chance=0.3;};
			{Wave=11; ItemId="hydroponiccapsule"; Quantity=1; Chance=0.15;};
			{Wave=12; ItemId="boomerang"; Quantity=1; Chance=0.075;};
			{Wave=13; ItemId="dualuziparts2"; Quantity=1; Chance=0.038;};
			{Wave=14; ItemId="ammopouch"; Quantity=1; Chance=0.019;};
			{Wave=15; ItemId="grandgarandparts3"; Quantity=1; Chance=0.001;};
		};
		WaveBased=true;
	};

	-- MARK: mangrovecrate
	library:Add{
		Id = "mangrovecrate";
		Rewards = {
			{Index=1; ItemId="tires"; Level=0; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="radiator"; Level=0; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="fermentationvatbp"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="hydroponiccapsulebp"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="biocharkilnbp"; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="pointguardbulwark"; Recyclable=true; Quantity=1; Chance=7/10;};

			{Index=3; ItemId="greavesandsabatons"; Recyclable=true; Quantity=1; Chance=5/10;};
		};
	};
	
	library:Add{
		Id = "dmangrovecrate";
		Rewards = {
			{Index=1; ItemId="motor"; Level=0; Quantity={Min=1; Max=2}; Chance=1;};
			{Index=1; ItemId="toxiccontainer"; Level=0; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="bicyclepoweredgeneratorbp"; Level=30; Recyclable=true; Quantity=1; Chance=9/10;};
			{Index=2; ItemId="frenzydamagemod"; Level=50; Recyclable=true; Quantity=1; Chance=7/10;};
			{Index=2; ItemId="healthreaper"; Level=70; Recyclable=true; Quantity=1; Chance=1/10;};

			{Index=3; ItemId="pouchvest"; Level=200; Recyclable=true; Quantity=1; Chance=8/10;};
		};
	};
	

	-- MARK: corruptedmangrovecrate
	library:Add{
		Id = "corruptedmangrovecrate";
		Name = "Corrupted Swamplands Survival";
		Rewards = {
			{Wave=4; ItemId="stickygrenade"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="advmedkit"; Quantity=1; Chance=1;};
			{Wave=4; ItemId="scarecrow"; Quantity=1; Chance=1;};

			{Wave=8; ItemId="dualuziparts1"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="megaswitchblade"; Quantity=1; Chance=1;};
			{Wave=8; ItemId="sandwich"; Quantity=1; Chance=1;};

			{Wave=10; ItemId="damagedividermod"; Quantity=1; Chance=0.3;};
			{Wave=11; ItemId="hydroponiccapsule"; Quantity=1; Chance=0.15;};
			{Wave=12; ItemId="ammorecyclermod"; Quantity=1; Chance=0.075;};
			{Wave=13; ItemId="dualuziparts3"; Quantity=1; Chance=0.038;};
			{Wave=14; ItemId="knightshelmet"; Quantity=1; Chance=0.019;};
			{Wave=15; ItemId="dualuzibp"; Quantity=1; Chance=0.001;};
		};
		WaveBased=true;
	};


	--== Coop;
	-- MARK: genesiscrate
	library:Add{
		Id="genesiscrate";
		Rewards={
			{Index=1; ItemId="battery"; Quantity={Min=1; Max=3}; Chance=1;};

			{Index=2; ItemId="explosives"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="smgdeadeyemod"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="ticksnaretrapbp"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="chainsawbp"; Recyclable=true; Quantity=1; Chance=1;};
		};
	};

	-- MARK: ggenesiscrate
	library:Add{
		Id="ggenesiscrate";
		Rewards={
			{Index=1; ItemId="battery"; Quantity={Min=1; Max=3}; Chance=1;};

			{Index=2; ItemId="rusty48bp"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="engineersplanner"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="sniperpiercingmod"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="tirearmorbp"; Recyclable=true; Quantity=1; Chance=1;};
		};
	};


	-- MARK: sunkenchest
	library:Add{
		Id="sunkenchest";
		Rewards={
			{Index=1; ItemId="gears"; Quantity={Min=2; Max=3}; Chance=1;};
			
			{Index=2; ItemId="divingfins"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="divingsuit"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="inflatablebuoy"; Recyclable=true; Quantity=1; Chance=1/3;};
			{Index=2; ItemId="shotgundualshellmod"; Recyclable=true; Quantity=1; Chance=1/5;};

			{Index=3; ItemId="cultisthoodnekros"; Recyclable=true; Quantity=1; Chance=1/100;};
		};
	};

	-- MARK: zenithcrate : maxlevel
	library:Add{
		Id="zenithcrate";
		Level=math.round(modGlobalVars.MaxLevels-100);
		Rewards={
			{Index=1; ItemId="ziphoningserum"; Quantity=1; Chance=1;};
			{Index=1; ItemId="mendingmod"; Quantity=1; Chance=1;};
			
			{Index=2; ItemId="armwrapsmissingtextures"; Quantity=1; Chance=1/100;};
			{Index=2; ItemId="scraparmormissingtextures"; Quantity=1; Chance=1/100;};
		};
	};

	--== Special area;

	library:Add{
		Id="ab:greenroomdrop";
		Name="Abandoned Bunker: Green Room";
		Rewards={
			{Type=ItemDropTypes.Mod; ItemId="launchertriplethreatmod"; Quantity=1; Chance=1;};
		};
	};

	library:Add{
		Id="ab:darkroomdrop";
		Name="Abandoned Bunker: Dark Room";
		Rewards={
			{Type=ItemDropTypes.Mod; ItemId="rocketmanmod"; Quantity=1; Chance=1;};
			{Type=ItemDropTypes.Tool; ItemId="arelshiftcrossparts"; Chance=1;};
		};
	};

	library:Add{
		Id="ab:arelshiftpartsdrop";
		Name="Abandoned Bunker: Arelshift Cross Parts";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="arelshiftcrossparts"; Chance=1;};
		};
	};

	library:Add{
		Id="ab:isolationdrop";
		Name="Abandoned Bunker: Isolation Room";
		Rewards={
			{Type=ItemDropTypes.Mod; ItemId="flamethrowerflameburstmod"; Quantity=1; Chance=1;};
			{Type=ItemDropTypes.Blueprint; ItemId="nekrostrenchbp"; Chance=1;};
		};
	};


	--== Community;
	library:Add{
		Id="communitycrate";
		Rewards={
			{Index=1; ItemId="advmedkit"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="gears"; Level=0; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="liquidmetalpolish"; Level=0; Quantity=2; Chance=1;};
			
			{Index=2; ItemId="explosives"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="fotlcardgame"; Recyclable=true; Quantity=1; Chance=1;};
			{Index=2; ItemId="mercskneepads"; Recyclable=true; Quantity=1; Chance=1/4;};
			{Index=2; ItemId="hardhat"; Recyclable=true; Quantity=1; Chance=1/4;};
			{Index=2; ItemId="lasso"; Recyclable=true; Quantity=1; Chance=1/100;};
		};
	};

	library:Add{
		Id="communitycrate2";
		Rewards={
			{Index=1; ItemId="advmedkit"; Level=0; Quantity=1; Chance=1;};
			{Index=1; ItemId="gears"; Level=0; Quantity={Min=1; Max=3}; Chance=1;};
			{Index=1; ItemId="liquidmetalpolish"; Level=0; Quantity=2; Chance=1;};
			
			{Index=2; ItemId="sandwich"; Recyclable=true; Quantity=1; Chance=1/2;};
			{Index=2; ItemId="skinwindtrails"; Recyclable=true; Quantity=1; Chance=1/4;};
			{Index=2; ItemId="fedora"; Recyclable=true; Quantity=1; Chance=1/100;};
		};
	};


	--==Environment
	library:Add{ -- Randomly spawned
		Id="lootTier1";
		Name="Tier 1 Environment Loot";
		Rewards={
			{Type=ItemDropTypes.Tool; ItemId="cannedbeans"; Chance=1;};
			{Type=ItemDropTypes.Tool; ItemId="cannedfish"; Chance=1;};
			{Type=ItemDropTypes.Tool; ItemId="bloxycola"; Chance=1;};
			{Type=ItemDropTypes.PurpleLemon; ItemId="purplelemon"; Chance=1;};
			
			(SpecialEvent.AprilFools and {Type=ItemDropTypes.Tool; ItemId="rubberchicken"; Chance=1;} or nil);
			(SpecialEvent.Easter and {Type=ItemDropTypes.Tool; ItemId="easteregg2023"; Chance=1;} or nil);
		};
	};

	library:Add{
		Id="lootTier2";
		Name="Tier 2 Environment Loot";
		Rewards={
			{ItemId="ammobox"; Quantity=1; Chance=1;};
			
			{ItemId="lantern"; Quantity=1; Chance=1/2;};
			{ItemId="colorcustom"; Quantity=1; Chance=1/2;};

			{ItemId="zricerahornbp"; Quantity=1; Chance=1/3;};
			{ItemId="vexlingbp"; Quantity=1; Chance=1/3;};
			{ItemId="nekronparticulatecachebp"; Quantity=1; Chance=1/3;};
		};
	};

	--== Safehome;
	library:Add{
		Id="safehomeMedic";
		Rewards={
			{Name="Nicole"; Chance=1;};
			{Name="Jackson"; Chance=1;};
			{Name="Rachel"; Chance=1/2;};
			{Name="Sullivan"; Chance=1/2;};
			{Name="Kat"; Chance=1/10;};
		};
	};

	library:Add{
		Id="safehomeNpcs";
		Rewards={
			{Name="Nicole"; Chance=1;};
			{Name="Jackson"; Chance=1;};
			{Name="Jackie"; Chance=1;};
			{Name="Berry"; Chance=1;};
			
			{Name="Rachel"; Chance=1/2;};
			{Name="Sullivan"; Chance=1/2;};
			{Name="Zoey"; Chance=1/2;};
			{Name="Rafael"; Chance=1/2;};
			
			{Name="Scarlett"; Chance=1/5;};
			
			{Name="Kat"; Chance=1/10;};
			{Name="Lydia"; Chance=1/10;};
		};
	};

	--== Misc;
	library:Add{
		Id="t1Vending";
		Name="Tier 1 Vending Machine";
		Rewards={
			{Index=1; ItemId="bloxycola"; Chance=1;};
			{Index=1; ItemId="mk2grenade"; Chance=1;};
			{Index=1; ItemId="liquidmetalpolish"; Chance=0.25;};
			{Index=1; ItemId="largemedkit"; Chance=0.75;};
			{Index=1; ItemId="fireworks"; Chance=0.5;};
			{Index=1; ItemId="beachball"; Chance=0.25;};
			{Index=1; ItemId="energydrink"; Chance=0.04;};
		};
	};

	library:Add{
		Id="michaelkills";
		Rewards={
			{Type=ItemDropTypes.Metal; ItemId="metal"; Quantity={Min=1; Max=2}; Chance=1/20;};
		};
		IgnoreScan=true;
	};

	library:Add{
		Id="FallenTree";
		Name="Fallen Tree";
		Rewards={
			{Index=1; ItemId="wood"; Quantity={Min=5; Max=30}; Chance=1;};
		};
	};

	library:Add{
		Id="empty";
		Name="empty";
		Rewards={};
	};

	library:Add{
		Id="HalloweenCandyCauldron";
		Rewards={
			--{Index=1; Value=200; ItemId="clownmask"; Quantity=1; Chance=1;};
			--{Index=2; Value=500; ItemId="clownmaskmissjoyful"; Quantity=1; Chance=1;};
			--{Index=3; Value=800; ItemId="skullmask"; Quantity=1; Chance=1;};
			--{Index=4; Value=1200; ItemId="maraudersmask"; Quantity=1; Chance=1;};
			--{Index=5; Value=1500; ItemId="maraudersmaskblue"; Quantity=1; Chance=1;};
		};
	};


	--== Resource Packages
	local resourcePackagesLib = modItemsLibrary.Library:ListByKeyValue("ResourceItemId", function(v) return v ~= nil; end);
	for a=1, #resourcePackagesLib do
		local itemLib = resourcePackagesLib[a];
		local resourceItemId = itemLib.ResourceItemId;
		local resourceItemLib = modItemsLibrary:Find(resourceItemId);
		
		library:Add{
			Hidden=true;
			Id=itemLib.Id;
			Rewards={
				{Index=1; ItemId=resourceItemId; Quantity=resourceItemLib.Stackable; Chance=1;};
			};
		};
	end


	--== Define recyclable;
	for id, data in pairs(library.Library) do
		for a=1, #data.Rewards do
			if data.Rewards[a] and data.Rewards[a].ItemId and data.Rewards[a].Recyclable then
				local itemId = data.Rewards[a].ItemId;
				local itemLib = modItemsLibrary:Find(itemId);
				
				if itemLib then
					itemLib.Recyclable = true;
					if itemLib.CrateList == nil then
						itemLib.CrateList = {};

						local crateItemLib = modItemsLibrary:Find(id);
						if crateItemLib then
							crateItemLib.RecyclerDrop = true;
						end
					end
					table.insert(itemLib.CrateList, id);
					
				else
					Debugger:Warn("Missing recyclable item ", itemId);
					
				end
				
			end
		end
	end

	--== Components Droptable
	local componentsDropTable = {};
	modItemsLibrary.Library:ListByMatchFunc(function(itemLib)
		if itemLib.Type ~= modItemsLibrary.Types.Component then return end;
		
		table.insert(componentsDropTable, {
			ItemId = itemLib.Id;
			Quantity = 1;
			Chance = 1;
		});
	end)
	library:Add{
		Id = "components";
		Name = "Components Drop Table";
		Sources = {
			"Corrupted Survival End Waves";
		};
		Rewards = componentsDropTable;
	};
end

return library;