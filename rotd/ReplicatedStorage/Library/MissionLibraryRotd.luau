local MissionLibrary = shared.require(game.ReplicatedStorage.Library.MissionLibrary);
--==
local RunService = game:GetService("RunService");

local modMarkers = shared.require(game.ReplicatedStorage.Library.Markers);
local modSyncTime = shared.require(game.ReplicatedStorage.Library.SyncTime);

local BOARD_TIME_LIMIT = 3600;
local FACTION_MISSION_EXPIRE_TIME = 3600*20;

local PerksReward = {
	Core = 5;
	Side = 20;
	
	Easy = 5;
	Normal = 10;
	Hard = 25;
	Extreme = 40;
	Insane = 80;
};
MissionLibrary.PerksReward = PerksReward;

local MoneyReward = {
	Core=100;
	Side=1000;
};
MissionLibrary.MoneyReward = MoneyReward;

local StoryLineEnum = {
	Rat="Rat";
	Bandit="Bandit";
}
MissionLibrary.StoryLineEnum = StoryLineEnum;

local function getDayNumber() : number
	return tonumber(os.date("%j")) :: number;
end

local function getHourNumber() : number
	return tonumber(os.date("%H")) :: number;
end
--==


-- MARK: 1 - Unconscious
MissionLibrary.New{
	MissionId = 1;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Unconscious";
	From = "Mason";
	Description = "Mason found you unconscious in the middle of the Wrighton Dale bridge.";
	Persistent = true;
	World = "TheBeginning";
	Checkpoint = {
		{Text="Wake up"; Notify=false;};
		{Text="Follow Mason"; Notify=true;};
		{Text="Take the gun by pressing [E] while pointing at it with your mouse"; Notify=true;};
		{Text="Equip the gun by pressing [1] OR clicking it on screen."; Notify=true;};
		{Text="Defend off the zombies"; Notify=true;};
	};
	GuideText = "";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
	};
	Markers = {
		[2]={World="TheBeginning"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[4]={Label="Careful, Zombies"; Target=Vector3.new(4.307, 53.68, -150.452); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	CanRedo = {
		Travel="TheBeginning";
	};
	LinkNextMission = 2;
	
};


-- MARK: 2 - Where am I
MissionLibrary.New{
	MissionId = 2;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Where am I";
	From = "Mason";
	Description = "You woke up in a warehouse after the explosion on the Wrighton Dale bridge.";
	Persistent = true;
	World = "TheWarehouse";
	Checkpoint = {
		{Text="Talk to Mason"; Notify=true;};
		{Text="Exit the bedroom"; Notify=true;};
		{Text="Talk to Dr. Deniski to ask him to heal you"; Notify=true;};
		{Text="Talk to Mason"; Notify=true;};
		{Text="Talk to Nick"; Notify=true;};
		
		{Text="Go to shop and click your gun to buy ammo"; Notify=true;};
		{Text="Return to Nick"; Notify=true;};
		{Text="Leave the warehouse"; Notify=true;};
		{Text="Kill $Kills zombies"; Notify=true;};
		{Text="Return to Nick"; Notify=true;};
	};
	SaveData = {Kills=5;};
	GuideText = "";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=5};
		{Type="Item"; ItemId="metal"; Quantity=50;};
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheWarehouse"; Label="Exit"; Target=Vector3.new(-5.8, 60.2, -23); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheWarehouse"; Label="Dr. Deniski"; Target="Dr. Deniski"; Type=modMarkers.MarkerTypes.Npc;};
		[4]={World="TheWarehouse"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[5]={World="TheWarehouse"; Label="Nick"; Target="Nick"; Type=modMarkers.MarkerTypes.Npc;};
		[6]={World="TheWarehouse"; Label="Shop"; Target=Vector3.new(-9.7, 61.0, 18.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[7]={World="TheWarehouse"; Label="Nick"; Target="Nick"; Type=modMarkers.MarkerTypes.Npc;};
		[8]={World="TheWarehouse"; Label="Exit"; Target=Vector3.new(61.5, 60.2, -28.7); Type=modMarkers.MarkerTypes.Waypoint;};
		[10]={World="TheWarehouse"; Label="Nick"; Target="Nick"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 3 - Stephanie's Book
MissionLibrary.New{
	MissionId=3;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Stephanie's Book";
	From="Stephanie";
	Description="Stephanie is searching for a book, help her look for it.";
	Persistent=true;
	World="TheWarehouse";
	Objectives={
		["BookSearch"]={Index=1; Description="Search for the book in the warehouse"; Type="RequireItem"; ItemId="oddbluebook"};
	};
	ObjectivesCompleteText="Return the book to Stephanie";
	GuideText="Talk to Stephanie to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 3;
	};
	
};


-- MARK: 4 - Lend A Hand
MissionLibrary.New{
	MissionId = 4;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Lend A Hand";
	From = "Dr. Deniski";
	Description = "Dr. Deniski wants you to find a zombie arm for his experiments.";
	Persistent = true;
	World = "TheWarehouse";
	Objectives = {
		["ArmSearch"]={Index=1; Description="Kill some zombies for a zombie arm"; Type="RequireItem"; ItemId="zombiearm"};
	};
	ObjectivesCompleteText = "Return the zombie arm to Dr. Deniski";
	GuideText = "Talk to Dr. Deniski to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=8;};
	};
	StartRequirements = {
		Level = 3;
	};
	
};


-- MARK: 5 - Time To Upgrade
MissionLibrary.New{
	MissionId = 5;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Time To Upgrade";
	From = "Mason";
	Description = "Mason teaches you how to upgrade your weapons.";
	Persistent = true;
	World = "TheWarehouse";
	Checkpoint = {
		{Text="Use the workbench in the Warehouse"; Notify=true;};
		{Text="Check the requirements for to build a Pistol Damage Mod"; Notify=true;};
		{Text="Kill Zombies and Sell items to obtain crafting materials"; CompleteText="Build the Pistol Damage Mod"; Objectives={"Item1"; "Item2"}; Notify=true;};
		{Text="Build the Pistol Damage Mod"; Notify=true;};
		{Text="Wait for the mod to build"; Notify=true;};

		{Text="Collect the Pistol Damage Mod from the workbench"; Notify=true;};
		{Text="Add the mod to your weapon by selecting the weapon on the workbench"; Notify=true;};
	};
	Objectives = {
		["Item1"]={Index=1; Description="$Amount Metal Scraps from Zombies"; Type="RequireItem"; ItemId="metal"; Amount=10;};
		["Item2"]={Index=1; Description="$$Amount from selling items in shop"; Type="RequireStat"; StatName="Money"; Amount=60;};
	};
	GuideText = "Talk to Mason to learn how to upgrade your weapons";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Item"; ItemId="pistolfireratebp"; Quantity=1;};
		{Type="Mission"; Id=6};
		{Type="Mission"; Id=72};
	};
	LinkNextMission = 6;
	StartRequirements = {
		Level = 3;
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[6]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[7]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	CanRedo = {};
	
};


-- MARK: 6 - First Rescue
MissionLibrary.New{
	MissionId = 6;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "First Rescue";
	From = "Robert";
	Description = "You found Robert trapped inside Bloxmart and you want to get him out.";
	Persistent = true;
	World = "TheWarehouse";
	Checkpoint = {
		{Text="Destroy the wooden barricade";};
		{Text="Bring Robert back to the safehouse";};
	};
	SaveData = {HP=5;};
	GuideText = "Someone is screaming for help in Bloxmart, go check it out";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=3};
		{Type="Mission"; Id=4};
		{Type="Mission"; Id=7};
	};
	LinkNextMission = 7;
	StartRequirements = {
		Level = 2;
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Destroy"; Target=Vector3.new(269.352, 62.881, 34.188); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheWarehouse"; Label="Warehouse Safehouse"; Target=Vector3.new(62.4, 63.2, -28.7); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	CanRedo = {};
	
};


-- MARK: 7 - The Prisoner
MissionLibrary.New{
	MissionId=7;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name="The Prisoner";
	From="Robert";
	Description="Robert wants to get back to his safehouse, but there's something dangerous in the way.";
	Persistent=true;
	World="TheWarehouse";
	Checkpoint={
		{Text="Follow Robert to the armored door inside Bloxmart";};
		{Text="Enter the boss door and ready up to fight";};
		{Text="Defeat The Prisoner boss";};
		{Text="Exit the boss arena";};
		{Text="Press the green button to open the Bloxmart gate";};

		{Text="Exit the security room";};
		{Text="Run!"; Notify=true;};
	};
	GuideText="Help Robert get back to his safehouse";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=9};
		{Type="Mission"; Id=11};
		{Type="Mission"; Id=16};
		{Type="Mission"; Id=46;};
		{Type="Mission"; Id=43;};
	};
	LinkNextMission = 11;
	StartRequirements={
		Level = 2;
	};
	Markers={
		[1]={World="TheWarehouse"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheWarehouse"; Label="Boss"; Target=Vector3.new(308.37, 60.2, 62.06); Type=modMarkers.MarkerTypes.Waypoint;};
		[5]={World="TheWarehouse"; Label="Green Button"; Target=Vector3.new(303.242, 76.489, 10.267); Type=modMarkers.MarkerTypes.Waypoint;};
		[6]={World="TheWarehouse"; Label="Exit"; Target=Vector3.new(297.45, 74.85, -22.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[7]={World="TheWarehouse"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo={};
	
};


-- MARK: 8 - Bandage Up
MissionLibrary.New{
	MissionId = 8;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Bandage Up";
	From = "Dr. Deniski";
	Description = "Dr. Deniski has something for you to heal yourself while you're outside. He teaches you how to make medkits.";
	Persistent = true;
	World = "TheWarehouse";
	Checkpoint = {
		{Text="Build the Medkit from the Workbench";};
	};
	GuideText = "Talk to Dr. Deniski to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	AddRequirements = {
		{Type="MissionCompleted"; Value={4}};
	};
	StartRequirements = {
		Level = 4;
	};
	
};


-- MARK: 9 - Special Mods
MissionLibrary.New{
	MissionId=9;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Special Mods";
	From="Stephanie";
	Description="Stephanie read the book you found and she finds something that you could use.";
	Persistent=true;
	World="TheWarehouse";
	Checkpoint={
		{Text="Build the Incendiary Rounds mod using the workbench";};
	};
	GuideText="Talk to Stephanie to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	AddRequirements={
		{Type="MissionCompleted"; Value={3}};
	};
	StartRequirements={
		Level = 7;
	};
	
};


-- MARK: 10 - Infected
MissionLibrary.New{
	MissionId=10;
	MissionType = MissionLibrary.MissionTypes.Secret;
	Name="Infected";
	From="Jefferson";
	Description="You found Jefferson wounded outside the warehouse. You insisted on helping him.";
	Persistent=true;
	World="TheWarehouse";
	Objectives={
		["BioticsSearch"]={Index=1; Description="Search for antibiotics in Sunday's"; Type="RequireItem"; ItemId="antibiotics"};
	};
	ObjectivesCompleteText="Return the antibiotics to Jefferson";
	StartRequirements={
		MissionCompleted={7};
	};
	GuideText="Talk to Jefferson to start";
	RewardText="Unlocked Army Colors Pack";
	Rewards={};
	
};


-- MARK: 11 - Radio Signal
MissionLibrary.New{
	MissionId=11;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name="Radio Signal";
	From="Jane";
	Description="Jane is searching for emergency signals on the radio and she needs help.";
	Persistent=true;
	World="TheWarehouse";
	Checkpoint={
		{Text="Repair the satellite on the roof of Sunday's Safehouse";};
		{Text="Return back to Jane";};
	};
	GuideText="Talk to Jane to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=12};
		{Type="Mission"; Id=14};
		{Type="Mission"; Id=49};
	};
	LinkNextMission = 12;
	StartRequirements={
		Level = 4;
	};
	Markers={
		[1]={World="TheWarehouse"; Label="Satellite To Repair"; Target=Vector3.new(635.642, 95, -50.283); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheWarehouse"; Label="Jane"; Target="Jane"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo={};
	
};


-- MARK: 12 - Factory Raid
MissionLibrary.New{
	MissionId = 12;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Factory Raid";
	From = "Mason";
	Description = "The warehouse is starting to run low on supplies, Mason needs your help on restocking them.";
	Persistent = true;
	World = {"TheWarehouse", "Factory"};
	Checkpoint = {
		{Text = "Talk to Mason";};
		{Text = "Follow Mason";};
		{Text = "Destroy the barricade to enter the factory door";};
		{Text = "Complete the factory raid";};
		{Text = "Talk to Mason";};

		{Text = "Return to the warehouse";};
	};
	GuideText = "Talk to Mason to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=15;};
		{Type="Mission"; Id=18};
		{Type="Mission"; Id=27};
	};
	LinkNextMission = 18;
	StartRequirements = {
		Level = 6;
	};
	Markers = {
		[1] = {World="TheWarehouse"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[2] = {World="TheWarehouse"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[3] = {World="TheWarehouse"; Label="Destroy Barricade"; Target=Vector3.new(12.6, 60.15, 177.3); Type=modMarkers.MarkerTypes.Waypoint;};
		[4] = {World="TheWarehouse"; Label="Factory Raid"; Target=Vector3.new(12.6, 60.15, 177.3); Type=modMarkers.MarkerTypes.Waypoint;};
		[5] = {World="Factory"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[6] = {World="TheWarehouse"; Label="Warehouse"; Target=Vector3.new(62.4, 60.2, -28.7); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	CanRedo = {};
	
};


-- MARK: 13 - Crowd Control
MissionLibrary.New{
	MissionId=13;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Crowd Control";
	From="Wilson";
	Description="The amount of zombies are increasing and Wilson needs you to get rid of them.";
	Persistent=true;
	World="TheWarehouse";
	Progression={
		"Kill $Kills zombies";
		"Return to Wilson";
	};
	SaveData={Kills=100;};
	LogEntry={};
	GuideText="Talk to Wilson to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=19};
	};
	StartRequirements={
		Level = 11;
	};
	
};


-- MARK: 14 - Pigeon Post
MissionLibrary.New{
	MissionId = 14;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Pigeon Post";
	From = "Nick";
	Description = "Nick learnt that Jane is in another safehouse, and he needs your help with delivering a message.";
	Persistent = true;
	World = "TheWarehouse";
	Progression = {
		"Head to Sundays Safehouse";
		"Talk to Jane";
		"Return to Nick";
	};
	GuideText = "Talk to Nick to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements = {
		Level = 11;
	};
	
};


-- MARK: 15 - Chain Reaction
MissionLibrary.New{
	MissionId=15;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Chain Reaction";
	From="Stephanie";
	Description="Stephanie worked out another blueprint for another elemental mod and she wants you to build it.";
	Persistent=true;
	World="TheWarehouse";
	Progression={
		"Build the Electric Charge mod using the workbench";
	};
	LogEntry={};
	GuideText="Talk to Stephanie to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	AddRequirements={
		{Type="MissionCompleted"; Value={9};};
	};
	StartRequirements={
		Level = 13;
	};
	
};


-- MARK: 16 - A Good Deal
MissionLibrary.New{
	MissionId=16;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="A Good Deal";
	From="Jesse";
	Description="Jesse needs to restock some components in the shop, he thinks you're capable enough to help him.";
	Persistent=true;
	World="TheWarehouse";
	Objectives={
		["IgniterSearch"]={Index=1; Description="Find $Amount Igniters for Jesse"; Type="RequireItem"; ItemId="igniter"; Amount=2;};
	};
	ObjectivesCompleteText="Return to Jesse with the igniters";
	LogEntry={};
	GuideText="Talk to Jesse to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 9;
	};
	
};


-- MARK: 17 - Restock
MissionLibrary.New{
	MissionId=17;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Restock";
	Description="Jesse needs to restock some components in the shop.";
	Timer=BOARD_TIME_LIMIT; 
	Persistent=true;
	World="TheWarehouse";
	Objectives={
		["Search"]={Index=1; Description="Find $Amount $ItemName for Jesse"; Type="RequireItem"; ItemIdOptions={"metalpipes"; "igniter"; "gastank"}; AmountRange={Min=1; Max=3};};
	};
	ObjectivesCompleteText="Return to Jesse with the $ItemName";
	GuideText="Talk to Jesse to start";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Item"; ItemId="deagleparts"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"wolf"; "rat"};};
	};
	AddRequirements={
		{Type="Mission"; Id=16};
	};
	
};


-- MARK: 18 - A New Community
MissionLibrary.New{
	MissionId = 18;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "A New Community";
	From = "Jane";
	Description = "Jane receives radio signals coming from the sewers. She wants you to find the source of the message.";
	Persistent = true;
	World = {"TheWarehouse"; "TheUnderground"};
	Checkpoint = {
		{Text="Ask Robert to join you";};
		{Text="Enter the sewers";};
		{Text="Look for the survivors in the sewers";};
		{Text="Follow Robert";};
		{Text="Enter the Underbridge safehouse";};

		{Text="Talk to the survivors";};
		{Text="Give or heal Carlson with a medkit";};
		{Text="Talk to Robert";};
		{Text="Talk to Carlson";};
	};
	LogEntry = {};
	GuideText = "Talk to Jane to start";
	LinkNextMission = 24;
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=22};
		{Type="Mission"; Id=23};
		{Type="Mission"; Id=24};
	};
	StartRequirements = {
		Level = 10;
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheWarehouse"; Label="TheUnderground"; Target="TheUnderground"; Type=modMarkers.MarkerTypes.Travel;};
		[3]={World="TheUnderground"; Label="Search"; Target=Vector3.new(-69.526, 11.136, 158.6); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheUnderground"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[5]={World="TheUnderground"; Label="Enter"; Target=Vector3.new(-53.4, 10.715, 279.5); Type=modMarkers.MarkerTypes.Waypoint;};
		
		[7]={World="TheUnderground"; Label="Carlson"; Target="Carlson"; Type=modMarkers.MarkerTypes.Npc;};
		[8]={World="TheUnderground"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[9]={World="TheUnderground"; Label="Carlson"; Target="Carlson"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 19 - Ticking Mess
MissionLibrary.New{
	MissionId=19;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Ticking Mess";
	From="Wilson";
	Description="Wilson hates the ticks, they remind him of war. Wilson needs you to get rid of them.";
	Persistent=true;
	World="TheWarehouse";
	Progression={
		"Kill $Kills ticks zombies";
		"Return to Wilson";
	};
	SaveData={Kills=50;};
	GuideText="Talk to Wilson to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 17;
	};
	AddRequirements={
		{Type="MissionCompleted"; Value={13}};
	};
	
};


-- MARK: 20 - Eight Legs
MissionLibrary.New{
	MissionId=20;
	MissionType = MissionLibrary.MissionTypes.Premium;
	Name="Eight Legs";
	From="Erik";
	Description="Erik can't sleep because of the sounds of the Zpider in the cave across..";
	Persistent=true;
	World="TheUnderground";
	Progression={
		"Kill a Zpider";
		"Return to Erik";
	};
	SaveData={Kills=1;};
	GuideText="Talk to Erik to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Premium=true;
		Level = 11;
	};
	
};


-- MARK: 21 - Spring Killing
MissionLibrary.New{
	MissionId=21;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Spring Killing";
	Description="Jane wants you to clear out all the bosses in W.D. Warehouse.";
	From = "Jane";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	World="TheWarehouse";
	Objectives={
		["The Prisoner"]={Index=1; Description="Kill The Prisoner"; Type="Kill";};
		["Tanker"]={Index=2; Description="Kill Tanker"; Type="Kill";};
		["Fumes"]={Index=3; Description="Kill Fumes"; Type="Kill";};
	};
	ObjectivesCompleteText="Return to Jane";
	GuideText="Talk to Jane to start";
	Tier="Easy";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="EventFlag"; Id="SafePage4"};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"wolf"; "zombie"};};
	};
	AddRequirements={
		{Type="Level"; Value=10};
		{Type="Mission"; Id=7};
	};
	
};


-- MARK: 22 - The Backup Plan
MissionLibrary.New{
	MissionId = 22;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "The Backup Plan";
	From = "Carlson";
	Description = "Carlson hid something somewhere as backup for emergency situations, he needs someone to help him get that item.";
	Persistent = true;
	World = "TheUnderground";
	Progression = {
		"Search for a key in the break room";
		"Enter the maintenance room";
		"Search the wooden crate";
		"Return to Carlson with the items";
	};
	GuideText = "Talk to Carlson to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=28};
	};
	StartRequirements = {
		Level = 19;
	};
	Markers = {
		[1]={World="TheUnderground"; Label="Search"; Target=Vector3.new(-220.035, 16.43, 128.225); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheUnderground"; Label="Maintenance Room"; Target=Vector3.new(-128.612, 18.274, -73.399); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheUnderground"; Label="Wooden Crate"; Target=Vector3.new(-155.686, 19.493, -92.027); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheUnderground"; Label="Carlson"; Target="Carlson"; Type=modMarkers.MarkerTypes.Npc;};
	};
	
};


-- MARK: 23 - Sniper's Nest
MissionLibrary.New{
	MissionId=23;
	MissionType = MissionLibrary.MissionTypes.Premium;
	Name="Sniper's Nest";
	From="Lennon";
	Description="Snipe some zombies for Lennon.";
	Persistent=true;
	World="TheUnderground";
	Progression={
		"Snipe $Kills zombies in the end of the tunnel";
		"Return back to Lennon";
	};
	SaveData={Kills=25;};
	GuideText="Talk to Lennon to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Item"; ItemId="sniperfocusrate";  Quantity=1;};
	};
	StartRequirements={
		Premium=true;
		Level = 21;
	};
	Markers={
		[1]={World="TheUnderground"; Label="Targets"; Target=Vector3.new(-278.695, 22.56, -1.19); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheUnderground"; Label="Lennon"; Target="Lennon"; Type=modMarkers.MarkerTypes.Npc;};
	};
	
};


-- MARK: 24 - Missing In Action
MissionLibrary.New{
	MissionId = 24;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Missing In Action";
	From = "Jane";
	Description = "Robert went missing after leaving the Underbridge safehouse, you need to help search for him.";
	Persistent = true;
	World = "TheUnderground";
	Checkpoint = {
		{Text="Talk to Lennon in the sewers to ask about Robert";};
		{Text="Search for clues in the sewers";};
		{Text="Talk to Carlson about Robert";};
		{Text="Enter the cave";};
		{Text="Kill the Bandit Zombie";};

		{Text="Return to Jane";};
	};
	GuideText = "Talk to Jane to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=13};
		{Type="Mission"; Id=29};
		{Type="Mission"; Id=30};
		{Type="Mission"; Id=20};
		{Type="Mission"; Id=95};
	};
	LinkNextMission = 30;
	StartRequirements = {
		Level = 12;
	};
	Markers = {
		[1]={World="TheUnderground"; Label="Lennon"; Target="Lennon"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheUnderground"; Label="Search The Area"; Target=Vector3.new(-80.663, 14.29, -54.408); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheUnderground"; Label="Carlson"; Target="Carlson"; Type=modMarkers.MarkerTypes.Npc;};
		[4]={World="TheUnderground"; Label="Cave"; Target=Vector3.new(138.553329, 12.2096834, 87.6066055); Type=modMarkers.MarkerTypes.Waypoint;};
		[6]={World="TheWarehouse"; Label="Jane"; Target="Jane"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 25 - Christmas Rampage
MissionLibrary.New{
	MissionId=25;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Christmas Rampage";
	From="Mr. Klaws";
	Description="Kill a bunch of enemies wearing a Santa hat.";
	Persistent=true;
	Progression={
		"Kill $Kills enemies wearing a Santa hat";
		"Return to Mr. Klaws";
	};
	SaveData={Kills=30;};
	GuideText="Talk to Mr. Klaws";
	RewardText="Rewarded +20 Perks and Christmas Skins Pack";
	AddRequirements={
		{Type="SpecialEvent"; Value="Christmas"};
	};
	LinkNextMission=57;
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=57};
	};
	
};


-- MARK: 26 - Blueprint Demands
MissionLibrary.New{
	MissionId=26;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Blueprint Demands";
	Description="Diana is almost out of blueprints in the shop and needs you to get some more.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	World="TheUnderground";
	Objectives={
		["Search"]={Index=1; Description="Find a $ItemName for Diana"; Type="RequireItem"; ItemIdOptions={"m4a4bp", "awpbp", "minigunbp"}; Amount=1;};
	};
	ObjectivesCompleteText="Return to Diana with the $ItemName";
	GuideText="Talk to Diana to start";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Item"; ItemId="deagleparts"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"rat"; "zombie"};};
	};
	AddRequirements={
		{Type="Level"; Value=10};
		{Type="Mission"; Id=18};
	};
	
};


-- MARK: 27 - Focus Levels
MissionLibrary.New{
	MissionId = 27;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Focus Levels";
	From = "Mason";
	Description = "Mason teaches you which zombies you should focus on killing.";
	Persistent = true;
	World = "TheWarehouse";
	Checkpoint = {
		{Text="Open your Social Menu by pressing [G]";};
		{Text="Kill zombies according to your focus levels to earn a perk";};
	};
	GuideText = "Talk to Mason";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	CanRedo = {};
	
};


-- MARK: 28 - Safety Safehouse
MissionLibrary.New{
	MissionId=28;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Safety Safehouse";
	From="Carlson";
	Description="Carlson needs your help in reinforcing the safehouse.";
	Persistent=true;
	World="TheUnderground";
	Objectives={
		["addDoorway"]={Index=1; Description="Build a door way";};
		["addWall1"]={Index=1; Description="Build a metal wall";};
		["addWall2"]={Index=2; Description="Build a metal wall";};
		["addWall3"]={Index=3; Description="Build a metal wall";};
		["addWall4"]={Index=4; Description="Build a metal wall";};
	};
	ObjectivesCompleteText="Return to Carlson";
	GuideText="Talk to Carlson to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 31;
	};
	Markers={
		["addDoorway"]={World="TheUnderground"; Label="Build Doorway"; Target=Vector3.new(-54.939, 27.972, 304.291); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall1"]={World="TheUnderground"; Label="Build A Wall"; Target=Vector3.new(-55.146, 27.972, 313.509); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall2"]={World="TheUnderground"; Label="Build A Wall"; Target=Vector3.new(-55.146, 27.972, 279.524); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall3"]={World="TheUnderground"; Label="Build A Wall"; Target=Vector3.new(-55.146, 27.972, 272.869); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall4"]={World="TheUnderground"; Label="Build A Wall"; Target=Vector3.new(-55.646, 27.972, 265.289); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 29 - Lab Assistant
MissionLibrary.New{
	MissionId=29;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Lab Assistant";
	From="Hilbert";
	Description="You found a dead scientist with a blue note.";
	Persistent=true;
	World="TheUnderground";
	Checkpoint={
		{Text="Ask Lennon to see if he knew Hilbert";};
		{Text="Ask Dr. Deniski about the note";};
	};
	GuideText="Search the dead body to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 31;
	};
	Markers={
		[1]={World="TheUnderground"; Label="Lennon"; Target="Lennon"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheWarehouse"; Label="Dr. Deniski"; Target="Dr. Deniski"; Type=modMarkers.MarkerTypes.Npc;};
	};
	
};


-- MARK: 30 - Poke The Bear
MissionLibrary.New{
	MissionId = 30;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Poke The Bear";
	From = "Stan";
	Description = "You encounter another scavenger, he seems to live nearby, he might know something about what happened to Robert.";
	Persistent = true;
	World = {"TheUnderground", "TheMall"};
	Checkpoint = {
		{Text="Follow Stan";};
		{Text="Talk to Stan";};
		{Text="Travel to Wrighton Dale Mall";};
		{Text="Talk to Stan";};
		{Text="Follow Stan to the Bandit Camp";};

		{Text="Let Stan talk to Patrick";};
		{Text="Reason with Patrick";};
		{Text="Bribe Patrick with some Canned Beans";};
		{Text="Talk to Stan";};
		{Text="Follow Stan";};
	};
	GuideText = "Explore the Train Station";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=33};
		{Type="Mission"; Id=40;};
	};
	LinkNextMission = 33;
	StartRequirements = {
		Level = 14;
	};
	Markers = {
		[1]={World="TheUnderground"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheUnderground"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
		[3]={World="TheUnderground"; Label="TheMall"; Target="TheMall"; Type=modMarkers.MarkerTypes.Travel;};
		[4]={World="TheMall"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
		[5]={World="TheMall"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
		
		[7]={World="TheMall"; Label="Patrick"; Target="Patrick"; Type=modMarkers.MarkerTypes.Npc;};
		[8]={World="TheMall"; Label="Patrick"; Target="Patrick"; Type=modMarkers.MarkerTypes.Npc;};
		[9]={World="TheMall"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 31 - Bunny Man's Eggs
MissionLibrary.New{
	MissionId=31;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Bunny Man's Eggs";
	From="Bunny Man";
	Description="Find 3 Easter Eggs for Bunny Man.";
	Persistent=true;
	Objectives={
		["EggHunt"]={Index=1; Description="Bunny Man wants $Amount Easter Eggs"; Type="RequireItem"; ItemId="easteregg2023"; Amount=3;};
	};
	ObjectivesCompleteText="Return the $ItemName to Bunny Man";
	GuideText="Talk to Bunny Man";
	AddRequirements={
		{Type="SpecialEvent"; Value="Easter"};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Item"; ItemId="bunnymanhead";  Quantity=1;};
		{Type="Mission"; Id=32};
	};
	
};


-- MARK: 32 - Easter Butchery
MissionLibrary.New{
	MissionId=32;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Easter Butchery";
	From="Bunny Man";
	Description="Complete Bunny Man's challenge.";
	Persistent=true;
	Progression={
		"Talk to Bunny Man to travel";
		"Complete Bunny Man's challenge";
		"Talk to Bunny Man";
	};
	GuideText="Talk to Bunny Man";
	AddRequirements={
		{Type="SpecialEvent"; Value="Easter"};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=50};
	};
	
};


-- MARK: 33 - Awoken The Bear
MissionLibrary.New{
	MissionId = 33;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Awoken The Bear";
	From = "Stan";
	Description = "Patrick tells you about how to enter the Bandit Camp.";
	Persistent = true;
	World = {"TheMall", "AwokenTheBear", "BanditOutpost"};
	Checkpoint = {
		{Text="Follow Stan";};
		{Text="Talk to Patrick";};
		{Text="Enter the secret door and climb into the vent";}; --3
		{Text="Head to the top floor";};
		{Text="Follow Stan into the room";};

		{Text="Walk towards Zark";};
		{Text="Talk to Zark";};
		{Text="Talk to Zark";};
		{Text="Talk to Zark";};
		{Text="Talk to Zark";};

		{Text="Talk to Zark";};
		{Text="Unconscious";};
		{Text="Talk to Patrick";}; -- 13
		{Text="Escape the Bandit Outpost";};
	};
	GuideText = "Talk to Stan";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=54};
		{Type="Mission"; Id=38};
		{Type="Mission"; Id=47};
	};
	LinkNextMission = 38;
	StartRequirements = {
		Level = 16;
	};
	Markers = {
		[1]={World="TheMall"; Label="Stan"; Target="Stan"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheMall"; Label="Patrick"; Target="Patrick"; Type=modMarkers.MarkerTypes.Npc;};
		[3]={World="TheMall"; Label="Enter the secret room"; Target=Vector3.new(834.101, 101.01, -713.806); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="AwokenTheBear"; Label="Top Floor"; Target=Vector3.new(-143.957703, 194.634598, -65.9168854); Type=modMarkers.MarkerTypes.Waypoint;};
		
		[6]={World="AwokenTheBear"; Label="Walk"; Target=Vector3.new(-99.4085159, 194.909668, -36.03228); Type=modMarkers.MarkerTypes.Waypoint;};
		[14]={World="BanditOutpost"; Label="Exit"; Target=Vector3.new(-20.444, 5.115, 30.344); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	CanRedo = {};
	
};


-- MARK: 34 - Escort
MissionLibrary.New{
	MissionId = 34;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Escort";
	Description = "Molly wants you to escort a stranger to a location. Protect them at all costs.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	SaveData = {
		Location=(function()
			local list = {"Mall Safehouse", "Train Station Safehouse", "Community Safehouse"};
			return list[math.fmod(getDayNumber(), #list) +1];
		end);
		Seed=(function()
			return math.random(1, 100000);
		end)
	};
	Progression = {
		"Talk to Molly in the Clinic Safehouse for escorting the stranger";
		"Bring the stranger to, $Location";
		"Return back to Molly";
	};
	LogEntry = {
	};
	GuideText = "Talk to Molly to start";
	Tier = "Hard";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Hard};
		{Type="Card"; Amount=NumberRange.new(2, 2); Types={"boar"; "rabbit"; "lion"};};
	};
	AddRequirements = {
		{Type="Mission"; Id=7};
		{Type="Level"; Value=10};
	};
	CanFastTravelWhenActive = {2};
	BoardPickFreq = 5;
	
};


-- MARK: 35 - Food Airdrop
MissionLibrary.New{
	MissionId = 35;
	MissionType = MissionLibrary.MissionTypes.Faction;
	ExpireTime = FACTION_MISSION_EXPIRE_TIME;
	Name = "Food Airdrop";
	From = "Faction";
	Description = "Collect food airdrop to increase to your faction's Food supply.";
	Persistent = true;
	SaveData = {
		Location=function()
			local list = {"Office"; "BanditOutpost"; "Tombs"; "Railways";};
			return list[math.fmod(getDayNumber(), #list) +1];
		end;
	};
	Checkpoint = {
		{Text="Head to (Raid: $Location) to collect the food package";};
		{Text="Other factions has been alerted about the airdrop";};
		{Text="Extract the food package";};
	};
	GuideText = "Start by faction";
	FactionCosts = {
		{Type="Resource"; Per="Player"; Id="Ammo"; Value=0.375;};
	};
	FactionRewards = {
		{Type="Resource"; Id="Food"; Value=30;};
		{Type="Score"; Value=1;};
		{Type="Money"; Value=8000;};
		{Type="SetFlag"; FlagKey="DistUnlocked_juggernog"; NewValue=true; Desc="Unlock Juggernog Distribution"};
	};
	FactionSuccessCriteria = {
		SuccessfulAgents=1;
	};
	QuotaLimit = 16;
	PrintNote = function(missionPacket)
		local noteText = "";

		local shortestTime = math.huge;
		local mvpUsers = {};
		for userId, playerData in pairs(missionPacket.Players) do
			if playerData.Name == nil then continue end;
			local missionData = playerData.MissionData;
			if missionData == nil then continue end;

			local timeLapsed = missionData.Timelapsed or math.huge;
			if timeLapsed == shortestTime then
				table.insert(mvpUsers, playerData.Name);
			end
		end
		
		if #mvpUsers == 1 then
			noteText = mvpUsers[1].." is this mission's MVP for completing it within ".. modSyncTime.ToString(shortestTime) .."!";
			
		elseif #mvpUsers > 1 then
			noteText = table.concat(mvpUsers, ", ") .." are this mission's MVPs for completing it within ".. modSyncTime.ToString(shortestTime) .."!";
		end

		return noteText;
	end;
	
};


-- MARK: 36 - Calming Tunes
MissionLibrary.New{
	MissionId = 36;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Calming Tunes";
	From = "Erik";
	Description = "Help Erik from losing his sanity.";
	Persistent = true;
	World = "TheUnderground";
	Objectives = {
		["Musicbox"]={Index=1; Description="Build a music box by killing Zpider for the blueprint"; Type="RequireItem"; ItemId="musicbox"; Amount=1;};
	};
	ObjectivesCompleteText = "Return to Erik in the Underbridge Safehouse with the music box";
	SaveData = {};
	GuideText = "Talk to Erik to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements = {
		Level = 33;
	};
	
};


-- MARK: 37 - Joseph's Lettuce
MissionLibrary.New{
	MissionId = 37;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Joseph's Lettuce";
	From = "Joseph";
	Description = "Help Joseph water his planters.";
	Persistent = true;
	World = "TheResidentials";
	Objectives = {
		["wateringcan"]={Index=1; Description="Make a watering can";};
		["jlLettuce1"]={Index=2; Description="Water a planter";};
		["jlLettuce2"]={Index=3; Description="Water a planter";};
		["jlLettuce3"]={Index=4; Description="Water a planter";};
	};
	ObjectivesCompleteText = "Return to Joseph";
	SaveData = {};
	LogEntry = {
	};
	GuideText = "Talk to Joseph to start";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements = {
		Level = 41;
	};
	Markers = {
		["wateringcan"]={World="TheResidentials"; Label="Make Watering Can"; Target=Vector3.new(1146.179, 57.015, -93.945); Type=modMarkers.MarkerTypes.Waypoint;};
		["jlLettuce1"]={World="TheResidentials"; Label="Planters"; Target=Vector3.new(1258.381, 54.393, -64.507); Type=modMarkers.MarkerTypes.Waypoint;};
		["jlLettuce2"]={World="TheResidentials"; Label="Planters"; Target=Vector3.new(1258.381, 54.393, -64.507); Type=modMarkers.MarkerTypes.Waypoint;};
		["jlLettuce3"]={World="TheResidentials"; Label="Planters"; Target=Vector3.new(1258.381, 54.393, -64.507); Type=modMarkers.MarkerTypes.Waypoint;};
	};
};


-- MARK: 38 - Something's Not Right
MissionLibrary.New{
	MissionId = 38;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Something's Not Right";
	From = "Patrick";
	Description = "You have unfinished business after what happened at the Bandit Camp.";
	Persistent = true;
	World = {"TheMall", "TheUnderground", "TheResidentials"};
	Checkpoint = {
		{Text="Head to the train station safehouse to talk to Rachel";};
		{Text="You hear a familar noise outside, investigate outside";};
		{Text="Follow Robert";};
		{Text="Head to the residentials";};
		{Text="Look for Robert";};

		{Text="Talk to Robert";};
		{Text="Talk to Robert";};
	};
	GuideText = "Talk to Patrick";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=36};
		{Type="Mission"; Id=39};
		{Type="Mission"; Id=52};
	};
	LinkNextMission = 52;
	StartRequirements = {
		Level = 18;
	};
	Markers = {
		[1]={World="TheUnderground"; Label="Rachel"; Target="Rachel"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheUnderground"; Label="Investigate"; Target=Vector3.new(345.241, 9.125, -16.083); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheUnderground"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[4]={World="TheUnderground"; Label="Head to Residentials"; Target=Vector3.new(387.866, -21.482, 121.672); Type=modMarkers.MarkerTypes.Waypoint;};
		[5]={World="TheResidentials"; Label="Find Robert"; Target=Vector3.new(1126.97, 59.165, -179.74); Type=modMarkers.MarkerTypes.Waypoint;};
		[6]={World="TheResidentials"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};

		[7]={World="TheResidentials"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 39 - Spiking Up
MissionLibrary.New{
	MissionId=39;
	MissionType=MissionLibrary.MissionTypes.Side;
	Name="Spiking Up";
	From="Danny";
	Description="Danny is annoyed by the noise of the zombies banging on the store gate.";
	Persistent=true;
	World="TheMall";
	Objectives={
		["addWall1"]={Index=1; Description="Build a spiked fence";};
		["addWall2"]={Index=2; Description="Build a spiked fence";};
		["addWall3"]={Index=3; Description="Build a spiked fence";};
		["addWall4"]={Index=4; Description="Build a spiked fence";};
		["addWall5"]={Index=5; Description="Build a spiked fence";};
	};
	ObjectivesCompleteText = "Return to Danny";
	GuideText="Talk to Danny to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 37;
	};
	Markers={
		["addWall1"]={World="TheMall"; Label="Build A Spiked Fence"; Target=Vector3.new(724.63, 95.551, -703.974); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall2"]={World="TheMall"; Label="Build A Spiked Fence"; Target=Vector3.new(746.29, 95.551, -703.974); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall3"]={World="TheMall"; Label="Build A Spiked Fence"; Target=Vector3.new(775.345, 95.551, -703.974); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall4"]={World="TheMall"; Label="Build A Spiked Fence"; Target=Vector3.new(796.555, 99.391, -693.789); Type=modMarkers.MarkerTypes.Waypoint;};
		["addWall5"]={World="TheMall"; Label="Build A Spiked Fence"; Target=Vector3.new(796.555, 99.391, -672.399); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 40 - Vindictive Treasure 1
MissionLibrary.New{
	MissionId=40;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Vindictive Treasure 1";
	From="Victor";
	Description="Victor needs your help with something.";
	Persistent=true;
	World={"TheWarehouse"; "Tombs"};
	Progression={
		"Kill Zricera";
		"Kill Zricera";
		"Push the statue";
		"Jump into the hole";
		"Complete the Tombs raid";
		
		"Pick up the Nekron Mask";
		"Return to Victor";
	};
	SaveData={};
	GuideText="Talk to Victor to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=41};
	};
	LinkNextMission=41;
	StartRequirements={
		Level = 23;
	};
	Markers={
		[1]={World="TheWarehouse"; Label="Kill Zricera"; Target=Vector3.new(352.02, 60.4, 225.46); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheWarehouse"; Label="Push"; Target=Vector3.new(352.495, -30.669, 1908.559); Type=modMarkers.MarkerTypes.Waypoint;};
		[5]={World="TheWarehouse"; Label="Tombs Raid"; Target=Vector3.new(453.381, 69.863, 225.211); Type=modMarkers.MarkerTypes.Waypoint;};
		[6]={World="Tombs"; Label="Pick up"; Target=Vector3.new(-89.549, 115.93, -64.867); Type=modMarkers.MarkerTypes.Waypoint;};
		[7]={World="TheWarehouse"; Label="Victor"; Target="Victor"; Type=modMarkers.MarkerTypes.Npc;};
	};
	EventFlags={
		{Id="takeNekronMask"; Clear=true};
	};
	
};


-- MARK: 41 - Vindictive Treasure 2
MissionLibrary.New{
	MissionId=41;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Vindictive Treasure 2";
	From="Victor";
	Description="The cultists are hunting you down for what you have taken from them.";
	Persistent=true;
	Progression={
		"You are hunted by cultists";
		"Pick up the note from the cultist";
		"Talk to Victor";
		"Look for a cultist";
		"Pick up the cultist hood";
	};
	SaveData={Kills=5;};
	GuideText="You stole something from the cultists, watch out for them!";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=42};
	};
	LinkNextMission=42;
	StartRequirements={
		MissionCompleted={40};
	};
	Markers={};
	
};


-- MARK: 42 - Vindictive Treasure 3
MissionLibrary.New{
	MissionId=42;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Vindictive Treasure 3";
	From="Victor";
	Description="Victor needs your help with something in the tombs.";
	Persistent=true;
	World={"TheWarehouse"; "VindictiveTreasure"};
	Progression={
		"Talk to Victor when you are ready";
		"Talk to Victor";
		"Follow Victor";
		"Fight off the zombies";
		"Look for a weak spot in the walls";
		
		"Look for Victor";
		"Talk to Victor";
		"Pick up the Tactical Bow Blueprint";
	};
	SaveData={SaveVictor=0};
	LogEntry={
	};
	GuideText="Talk to Victor to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		MissionCompleted={41};
	};
	Markers={
		[8]={World="VindictiveTreasure3"; Label="Pick up"; Target=Vector3.new(-123.952, 278.229, 482.405); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	EventFlags={
		{Id="mission42Bp"; Clear=true};
		{Id="mission42Bp2"; Clear=true};
	};
	
};


-- MARK: 43 - Missing Body 1
MissionLibrary.New{
	MissionId = 43;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name = "Missing Body 1";
	From = "Jack Reap";
	Description = "A mysterious man needs your help searching for something..";
	Persistent = true;
	Progression = {
		"Complete the office raid";
		"Talk to Jack Reap";
		"Head to the mall";
		"Go to the marker and find a way in";
		"Kill Jack the zombie";
	};
	World = {"TheWarehouse"; "TheMall"; "Office"};
	SaveData = {};
	GuideText = "Talk to Jack Reap";
	AddRequirements = {
		{Type="SpecialEvent"; Value="Halloween"};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=44};
	};
	LinkNextMission = 44;
	Markers = {
		[1]={World="TheWarehouse"; Label="The Office Raid"; Target=Vector3.new(643.575, 60.15, 276.25); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheMall"; Label="Marker"; Target=Vector3.new(443.31, 95.481, -660.39); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 44 - Missing Body 2 TODO
MissionLibrary.New{
	MissionId = 44;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name = "Missing Body 2";
	From = "Jack Reap";
	Description = "Did you see a ghost?! Investigate further.";
	Persistent = true;
	Progression = {
		"Follow the footsteps";
		"Investigate the area";
		"A mysterious green gas fills the room";
		"Escape";
	};
	World = {"TheWarehouse"; "TheResidentials"; "WitherweenBasement";};
	SaveData = {};
	GuideText = "Go to the office and read the note";
	AddRequirements = {
		{Type="SpecialEvent"; Value="Halloween"};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="TweakPoints"; Amount=10};
	};
	Markers = {
	};
	
};


-- MARK: 45 - Mike's Lucky Coin
MissionLibrary.New{
	MissionId=45;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Mike's Lucky Coin";
	From="Mike";
	Description="Mike left his lucky coin in the prison that he escape, help him find it.";
	Persistent=true;
	Progression={
		"Talk to Mike to travel to Wrighton Dale Prison";
		"Reach Wave 5 in Survival: The Prison";
		"Search for the lucky coin in every jail cells";
		"Bring it back to Mike";
	};
	World={"Prison";};
	SaveData={};
	GuideText="Talk to Mike";
	AddRequirements={
		{Type="Mission"; Id=38};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Level = 27;
	};
	Markers={
		[3]={World="Prison"; Label="Marker"; Target=Vector3.new(36.91, -9.045, 45.03); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 46 - Warming Up
MissionLibrary.New{
	MissionId=46;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Warming Up";
	From="Mr. Klaws";
	Description="Help warm up the safehouses by starting the fireplace.";
	Persistent=true;
	Progression={
		"Collect coal from zombies and add coal to the fireplace";
		"Set the fireplace on fire";
		"Talk to Mr. Klaws";
	};
	SaveData={};
	GuideText="Talk to Mr. Klaws";
	AddRequirements={
		{Type="SpecialEvent"; Value="Christmas"};
	};
	LinkNextMission=25;
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Mission"; Id=25;};
	};
	
};


-- MARK: 47 - Sound of Music
MissionLibrary.New{
	MissionId=47;
	MissionType = MissionLibrary.MissionTypes.Premium;
	Name="Sound of Music";
	From="Carlos";
	Description="Carlos wants people to be hopeful in this apocalypses by sharing his music knowledge with others.";
	Persistent=true;
	World="TheWarehouse";
	Progression={
		"Talk to Carlos to obtain a flute";
		"Play the tune in near Carlos, C, C, G, F, D#, D, D, D, F, D#, D, C, C, D#, D, D#, D, D#";
		"Talk to Carlos";
	};
	SaveData={};
	GuideText="Talk to Carlos to start";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Premium=true;
		Level = 37;
	};
	Markers={
	};
	
};


-- MARK: 48 - Coming To The Rescue
MissionLibrary.New{
	MissionId=48;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Coming To The Rescue";
	Description="A stranger is trapped somewhere in W.D. Mall and needs your help.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	SaveData={
		Id=(function()
			local list = {1;2;3;};
			return list[math.fmod(getDayNumber(), #list) +1];
		end);
		Seed=(function()
			return math.random(1, 100000);
		end)
	};
	Progression={
		"Find the stranded Stranger somewhere in W.D. Mall";
		"Bring the Stranger back to a safehouse";
	};
	GuideText="Help the Stranger break out";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"boar"; "bear"; "lion"};};
	};
	AddRequirements={
		{Type="Level"; Value=60};
	};
	NpcWorld="TheMall";
	Markers={
		[2]={World="TheMall"; Label="Stranger"; Target="Stranger"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanFastTravelWhenActive={2};
	
};


-- MARK: 49 - Navigation
MissionLibrary.New{
	MissionId=49;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Navigation";
	From="Mason";
	Description="Mason needs help searching for a book.";
	Persistent=true;
	World="TheWarehouse";
	Checkpoint={
		{Text="Purchase a GPS from the shop";};
		{Text="Equip the GPS and click ▼ to add a marker to the Office";};
		{Text="Go to the office so you can unlock it on the GPS";};
		{Text="Pick up the Vehicle Repair Manual";};
		{Text="Give the manual to Mason";};
	};
	GuideText="Talk to Mason";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Money"; Amount=(MoneyReward.Side+1000)};
	};
	Markers={
		[4]={World="TheWarehouse"; Label="Book"; Target=Vector3.new(641.77, 61.36, 243.15); Type=modMarkers.MarkerTypes.Waypoint;};
		[5]={World="TheWarehouse"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo={};
	
};


-- MARK: 50 - Easter Butchery 2
MissionLibrary.New{
	MissionId=50;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Easter Butchery 2";
	From="Bunny Man";
	Description="Bunny Man gives player another job.";
	World="EasterButchery";
	Persistent=true;
	Progression={
		"Talk to Bunny Man";
		"Talk to Bunny Man";
		"Enter the door";
		"Follow Bunny Man";
		"Ignite the fire barrel";
		
		"Wait";
		"Fight off the cultists";
		"Talk to Bunny Man";
	};
	GuideText="Talk to Bunny Man";
	AddRequirements={
		{Type="SpecialEvent"; Value="Easter"};
	};
	StartRequirements={
		MissionCompleted={32};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	
};


-- MARK: 51 - Quarantine Assessment
MissionLibrary.New{
	MissionId=51;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name="Quarantine Assessment";
	From="Wilson";
	Description="Wilson recieves a radio broadcast from the military saying that they are sending in an inspector squad into the quarantine zone to assess the situation.";
	World={"TheUnderground"; "TheResidentials"};
	Persistent=true;
	Progression={
		"Make contact using the military radio in the Underbridge Community";
		"Head to the radio station in The Residentials";
		"Use the radio";
		"Talk to Wilson";
	};
	SaveData={};
	GuideText="Talk to Wilson";
	AddRequirements={
		{Type="Mission"; Id=19};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Item"; ItemId="militarybootsdesert"; Quantity=1;};
		{Type="Mission"; Id=53};
	};
	StartRequirements={
		Level = 61;
	};
	Markers={
		[1]={World="TheUnderground"; Label="Radio"; Target=Vector3.new(-76.697, 15.002, 259.405); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheResidentials"; Label="Radio Station"; Target=Vector3.new(1139.761, 76.133, -442.368); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheResidentials"; Label="Radio"; Target=Vector3.new(1092.714, 130.857, -508.18); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheResidentials"; Label="Radio"; Target=Vector3.new(1092.714, 130.857, -508.18); Type=modMarkers.MarkerTypes.Waypoint;};
		[5]={World="TheResidentials"; Label="Radio"; Target=Vector3.new(1092.714, 130.857, -508.18); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 52 - The Investigation
MissionLibrary.New{
	MissionId = 52;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "The Investigation";
	From = "Joseph";
	Description = "After finding Robert, something seems to be off about him. Investigate and find out what's going on.";
	Persistent = true;
	World = {"TheResidentials"; "TheInvestigation"; "TheMall"};
	Progression = {
		"Talk to Nate";
		"Talk to Robert";
		"Lure Robert into the basement to trap him";
		"Talk to Nate";
		"Investigating Robert";
		
		"Investigating Robert";
		"Listen to Nate";
		"Zark arrives";
		"Help Joseph";
		"Find something to stop the bleeding";
		
		"Patch Joseph up";
		"Wake up Nate";
		"Talk to Nate";
		"Help Joseph to the clinic";
		"Head to the clinic safehouse";
		
		"Convince Molly to help Joseph";
		"Give Molly an Advance Medkit"; --17
		"Molly heals Joseph";
		"Talk to Joseph";
	};
	GuideText = "Talk to Joseph";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=37};
		{Type="Mission"; Id=45};
		{Type="Mission"; Id=51};
		{Type="Mission"; Id=56};
	};
	LinkNextMission = 56;
	StartRequirements = {
		Level = 20;
	};
	Markers = {
		[1]={World="TheResidentials"; Label="Nate"; Target="Nate"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="TheResidentials"; Label="Robert"; Target="Robert"; Type=modMarkers.MarkerTypes.Npc;};
		[3]={World="TheResidentials"; Label="Basement"; Target=Vector3.new(1169.292, 50.515, -137.749); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheInvestigation"; Label="Nate"; Target="Nate"; Type=modMarkers.MarkerTypes.Npc;};
		[15]={World="TheMall"; Label="HA Clinic"; Target=Vector3.new(525.705, 99.735, -1102.795); Type=modMarkers.MarkerTypes.Waypoint;};
		[16]={World="TheMall"; Label="Molly"; Target="Molly"; Type=modMarkers.MarkerTypes.Npc;};
		[17]={World="TheMall"; Label="Molly"; Target="Molly"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	
};


-- MARK: 53 - Quarantine Assessment 2
MissionLibrary.New{
	MissionId=53;
	MissionType = MissionLibrary.MissionTypes.Premium;
	Name="Quarantine Assessment 2";
	From="Wilson";
	Description="The quarantine inspectors are arriving.";
	World={"TheWarehouse";};
	Persistent=true;
	Checkpoint={
		{Text="Head to the roof";};
		{Text="Wait for Wilson";};
		{Text="Talk to Walter";};
		{Text="Acquire and equip a Entity Leash from the store";};
		{Text="Use the Entity Leash on a Zombie";};
		
		{Text="Bring the zombie to Walter";};
		{Text="Talk to Michael";};
		{Text="Bring the zombie to Walter";};
		{Text="Talk to Wilson";};
	};
	SaveData={};
	GuideText="Talk to Wilson";
	AddRequirements={
		{Type="Mission"; Id=51};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	StartRequirements={
		Premium=true;
	};
	Markers={};
	
};


-- MARK: 54 - Home Sweet Home
MissionLibrary.New{
	MissionId=54;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name="Home Sweet Home";
	From="Mason";
	Description="Mason found a place and needs your help scavenging it.";
	World={"Safehome";};
	Persistent=true;
	Checkpoint={
		{Text="Talk to Mason to head out";};
		{Text="Talk to Mason";};
		{Text="Follow Mason";};
		{Text="Fight off the zombies";};
		{Text="Talk to Mason";};
	};
	SaveData={};
	GuideText="Talk to Mason";
	AddRequirements={
		{Type="Mission"; Id=12};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=96};
	};
	Markers={
		[1]={World="Safehome"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[2]={World="Safehome"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
		[5]={World="Safehome"; Label="Mason"; Target="Mason"; Type=modMarkers.MarkerTypes.Npc;};
	};
	
};


-- MARK: 55 - Another Survivor
MissionLibrary.New{
	MissionId=55;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Another Survivor";
	Description="A survivor has arrive at your safehome.";
	World={"Safehome";};
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	Progression={
		"Talk to the survivor";
	};
	SaveData={};
	GuideText="Go to your Safehome";
	AddRequirements={
		{Type="Mission"; Id=38};
		{Type="Mission"; Id=54};
		{Type="SafehomeNpcLimit";};
		{Type="Cooldown"; Value=(3600 * 4)};
	};
	Tier="Easy";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"rat"; "snake";};};
	};
	Markers={
	};
	BoardPickFreq=6;
	SkipDestroyIfAddRequirementsNotMet=true;
	
};


-- MARK: 56 - End Of The Line
MissionLibrary.New{
	MissionId = 56;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "End Of The Line";
	From = "Joseph";
	Description = "Ah, here we go again.. Chasing after Robert.";
	Persistent = true;
	World = {"TheResidentials"; "Genesis"};
	Checkpoint = {
		{Text="Go back to the basement";};
		{Text="Figure out where Robert went";};
		{Text="Enter Genesis";};
		{Text="Hunt Robert down in Genesis";};
		{Text="Kill Robert"; Notify=true;};
		
		{Text="Complete Genesis";};
	};
	GuideText = "Talk to Joseph";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=58};
		{Type="Mission"; Id=77};
		{Type="Mission"; Id=97};
	};
	LinkNextMission = 58;
	StartRequirements = {
		Level = 22;
	};
	Markers = {
		[1]={World="TheResidentials"; Label="Basement"; Target=Vector3.new(1169.292, 50.515, -137.749); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheResidentials"; Label="Enter"; Target=Vector3.new(1060.251, -20.875, -126.729); Type=modMarkers.MarkerTypes.Waypoint;};
		
	};
	CanRedo = {};
	
};


-- MARK: 57 - Mr. Klaw's Workshop
MissionLibrary.New{
	MissionId=57;
	MissionType = MissionLibrary.MissionTypes.Event;
	Name="Mr. Klaw's Workshop";
	From="Mr. Klaws";
	Description="Mr. Klaws needs you to get something from his workshop.";
	Persistent=true;
	Progression={
		"Use Mr. Klaw's Workshop Map to travel to the workshop";
		"Retrieve Mr. Klaw's Journal";
		"Return the book back to Mr. Klaws";
	};
	SaveData={};
	GuideText="Talk to Mr. Klaws";
	AddRequirements={
		{Type="SpecialEvent"; Value="Christmas"};
	};
	Rewards={
		{Type="Perks"; Amount=PerksReward.Side};
	};
	Markers={
		[2]={World="KlawsWorkshop"; Label="Mr. Klaw's Journal"; Target=Vector3.new(-19.151, 103.838, -224.87); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 58 - Double Cross
MissionLibrary.New{
	MissionId = 58;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Double Cross";
	From = "Patrick";
	Description = "Patrick has some bad news";
	Persistent = true;
	World = {"TheHarbor"; "DoubleCross"; "Safehome"};
	Checkpoint = {
		{Text="Talk to Caitlin in The Harbor";};
		{Text="Waiting for Revas's Response";};
		{Text="Talk to Caitlin";};
		{Text="Head to Revas's office";};
		{Text="Talk to Revas";};

		{Text="Take the letter";};
		{Text="Talk to Patrick";};
		{Text="Talk to Patrick";};
		{Text="Talk to Revas";};	--World Double Cross
		{Text="Get into the crate";};

		{Text="Stay hidden";};
		{Text="Get out of the crate";};
		{Text="Keep an eye out";};
		{Text="Do you want to pull the lever?"; Notify=true;};
		{Text="Rescue Patrick";};

		{Text="Find the escape boat";};
		{Text="Talk to Patrick";};	--World Safehome
		{Text="Give or heal Patrick with a medkit";};
		{Text="Talk to Patrick";}; --19
	};
	StartRequirements = {
		MissionCompleted = {56};
		Level = 24;
	};
	GuideText = "Talk to Patrick";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
		{Type="Mission"; Id=62};
		{Type="Mission"; Id=63};
		{Type="Mission"; Id=75};
		{Type="Mission"; Id=81};
	};
	Markers = {
		[1]={World="TheHarbor"; Label="Caitlin"; Target="Caitlin"; Type=modMarkers.MarkerTypes.Npc;};
		[4]={World="TheHarbor"; Label="Revas's Office"; Target=Vector3.new(-290.606, 107.853, 243.741); Type=modMarkers.MarkerTypes.Waypoint;};
		[16]={World="DoubleCross"; Label="Escape Dinghy"; Target=Vector3.new(-43.618, 12.253, -62.908); Type=modMarkers.MarkerTypes.Waypoint;};
		[17]={World="Safehome"; Label="Patrick"; Target="Patrick"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	StorylineSplit = {
		{Storyline="Rat"; NextId=62; Hint="You chose to pull the lever."; Icon="rbxassetid://18930113603"; Title="Rat"; Color=Color3.fromRGB(67, 58, 84);};
		{Storyline="Bandit"; NextId=63; Hint="You chose not to pull the lever."; Icon="rbxassetid://18930113293"; Title="Bandit"; Color=Color3.fromRGB(84, 58, 40);};
	};
	LinkNextMission = 81;
}


-- MARK: 59 - Horde Clearance
MissionLibrary.New{
	MissionId = 59;
	MissionType = MissionLibrary.MissionTypes.Faction;
	ExpireTime = FACTION_MISSION_EXPIRE_TIME;
	Timer = 300;
	Name = "Horde Clearance";
	From = "Faction";
	Description = "A horde appears to be heading towards our compound, clear them out and increase your faction's Material supply.";
	Persistent = true;
	SaveData = {Kills=function() return 300; end;};
	Checkpoint = {
		{Text="Kill $Kills zombies";};
	};
	GuideText = "Start by faction";
	FactionCosts = {
		{Type="Resource"; Per="Player"; Id="Food"; Value=0.4;};
		{Type="Resource"; Per="Player"; Id="Comfort"; Value=0.375;};
		{Type="Resource"; Per="Player"; Id="Ammo"; Value=0.1;};
	};
	FactionRewards = {
		{Type="Resource"; Id="Material"; Value=30;};
		{Type="Score"; Value=1;};
		{Type="Money"; Value=6000;};
	};
	FactionSuccessCriteria = {
		SuccessfulAgents=1;
	};
	QuotaLimit = 16;
	
};


-- MARK: 60 - Reconnaissance Duty
MissionLibrary.New{
	MissionId = 60;
	MissionType = MissionLibrary.MissionTypes.Faction;
	ExpireTime = FACTION_MISSION_EXPIRE_TIME;
	Name = "Reconnaissance Duty";
	From = "Faction";
	Description = "Keep your faction informed as to the on goings around and promote your faction to increase faction's Comfort level.";
	Persistent = true;
	SaveData = {
		Location = function(mission)
			local list = {};

			if RunService:IsStudio() then
				mission.SaveData.WorldId = "BioXResearch";
				return "BioXResearch Lab";
			end
			
			local modGpsLibrary = shared.require(game.ReplicatedStorage.Library.GpsLibrary);
			for _, lib in pairs(modGpsLibrary:ListByKeyValue("FactionBanner", true)) do
				table.insert(list, lib);
			end
			
			local pickLib = list[math.fmod(getDayNumber(), #list) +1];
			mission.SaveData.WorldId = pickLib.WorldName;
			
			return pickLib.Name;
		end;
		RepairItemId = function()
			local list = {"metal"; "wood"; "cloth"};
			return list[math.fmod(getDayNumber(), #list) +1];
		end;
		RepairCost = function()
			local list = {math.random(100, 150); math.random(20,35); math.random(150, 200);};
			return list[math.fmod(getDayNumber(), #list) +1];
		end;
	};
	Checkpoint = {
		{Text="Check on your faction's banner located in $Location";};
		{Text="An enemy faction banner is located somewhere in $WorldId, find and destroy it";};
	};
	GuideText = "Start by faction";
	FactionCosts = {
		{Type="Resource"; Per="Player"; Id="Food"; Value=0.2;};
		{Type="Resource"; Per="Player"; Id="Material"; Value=0.2;};
	};
	FactionRewards = {
		{Type="Resource"; Id="Comfort"; Value=60;};
		{Type="Score"; Value=1;};
		{Type="Money"; Value=7500;};
	};
	FactionSuccessCriteria = {
		SuccessfulAgents=1;
	};
	QuotaLimit = 16;
	CanFastTravelWhenActive = {2};
	
};


-- MARK: 61 - Ammo Manufacturing
MissionLibrary.New{
	MissionId = 61;
	MissionType = MissionLibrary.MissionTypes.Faction;
	ExpireTime = FACTION_MISSION_EXPIRE_TIME;
	Timer = 600;
	Name = "Ammo Manufacturing";
	From = "Faction";
	Description = "Use some material to manufacture ammunition to increase faction's Ammo supply.";
	Persistent = true;
	Checkpoint = {
		{Text="Craft Patrick an Ammo Box. Check Bandit's Market for Ammo Box Blueprint.";};
	};
	SaveData = {};
	GuideText = "Start by faction";
	FactionCosts = {
		{Type="Resource"; Per="Player"; Id="Food"; Value=0.1;};
		{Type="Resource"; Per="Player"; Id="Material"; Value=0.2;};
	};
	FactionRewards = {
		{Type="Resource"; Id="Ammo"; Value=60;};
		{Type="Score"; Value=1;};
		{Type="Money"; Value=4500;};
		{Type="SetFlag"; FlagKey="DistUnlocked_ammobox"; NewValue=true; Desc="Unlock Ammobox Distribution"};
	};
	FactionSuccessCriteria = {
		SuccessfulAgents=1;
	};
	QuotaLimit = 16;
	
};


-- MARK: 62 - Rats Recruitment
MissionLibrary.New{
	MissionId = 62;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Rats Recruitment";
	Storyline = StoryLineEnum.Rat;
	From = "Patrick";
	Description = "After the cargo ship disaster, you check up on Patrick to see what's up.";
	Persistent = true;
	World = {"TheHarbor"; "SectorE"; "SectorF"};
	Checkpoint = {
		{Text="Talk to Revas";};
		{Text="Talk to Revas to travel";};
		{Text="Talk to Revas";};
		{Text="Follow Revas";};
		{Text="Pay attention";};
		
		{Text="Inspect around";};
		{Text="Talk to Stan";};
		{Text="Use the terminal";};
		{Text="Talk to Stan";};
		{Text="Act natural";};

		{Text="Talk to Revas";};
		{Text="Head to Sector F";}; -- 12
		{Text="Search for some research papers";};
		{Text="Return to Revas";};
		{Text="Eugene needs these items"; CompleteText="Give the cache to Eugene in Sector E"; Objectives={"Objective1"};};
	};
	Objectives = {
		["Objective1"]={Index=1; Description="$Amount Nekron Particulate Cache"; Type="RequireItem"; ItemId="nekronparticulatecache"; Amount=2;};
	};
	StartRequirements = {
		MissionCompleted = {58};
	};
	GuideText = "Talk to Patrick in the Safehome";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
	};
	SkipDestroyIfAddRequirementsNotMet = true;
	AddRequirements = {
		{Type="MissionCompleted"; Value={58;}};
		{Type="EventFlag"; Key="mission58choice"; 
			Value=function(eventObj)
				return eventObj.Rats == true;
			end;
			FailMsg="You needed to helped the rats during Mission: Double Cross."
		};
	};
	Markers = { 
		[1]={World="TheHarbor"; Label="Revas"; Target="Revas"; Type=modMarkers.MarkerTypes.Npc;};
		[8]={World="SectorE"; Label="Terminal"; Target=Vector3.new(144.3, -7, -80.4); Type=modMarkers.MarkerTypes.Waypoint;};
		[15]={World="SectorE"; Label="Eugene"; Target="Eugene"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanRedo = {};
	AddCache = {
		RatsAllied = true;
	};
	LinkNextMission = 80;
};


-- MARK: 63 - Bandits Recruitment
MissionLibrary.New{
	MissionId = 63;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Bandits Recruitment";
	Storyline = StoryLineEnum.Bandit;
	From = "Patrick";
	Description = "After the cargo ship disaster, you check up on Patrick to see what's up.";
	Persistent = true;
	World = {"TheMall"; "BanditsRecruitment"; };
	Checkpoint = {
		{Text="Head to the Bandit Camp";};
		{Text="Talk to the bandit again when you are ready to travel";};
		{Text="Follow the bandit's orders";};
		{Text="Wait";};
		{Text="Talk to Loran to de-escalate";};

		{Text="Wait";};
		{Text="Get off the helicopter";};
		{Text="Follow the other recruits";};
		{Text="Talk to Zark";};
		{Text="Wait";};

		{Text="Talk to Zark";};
		{Text="Bandits needs these items"; CompleteText="Give the cache to Loran in Mall Bandit Camp"; Objectives={"Objective1"};};
	};
	Objectives = {
		["Objective1"]={Index=1; Description="$Amount Nekron Particulate Cache"; Type="RequireItem"; ItemId="nekronparticulatecache"; Amount=2;};
	};
	StartRequirements = {
		MissionCompleted={58};
	};
	GuideText = "Talk to Patrick";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Money"; Amount=MoneyReward.Core};
	};
	Markers = {
		[1]={World="TheMall"; Label="Bandit"; Target=Vector3.new(798.55481, 162.668854, -728.297119); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheMall"; Label="Bandit"; Target=Vector3.new(798.55481, 162.668854, -728.297119); Type=modMarkers.MarkerTypes.Waypoint;};
		[12]={World="TheMall"; Label="Loran"; Target="Loran"; Type=modMarkers.MarkerTypes.Npc;};
	};
	SkipDestroyIfAddRequirementsNotMet = true;
	AddRequirements = {
		{Type="MissionCompleted"; Value={58;}};
		{Type="EventFlag"; Key="mission58choice"; 
			Value=function(eventObj)
				return eventObj.Bandits == true;
			end; 
			FailMsg="You needed to helped the bandits during Mission: Double Cross."
		};
	};
	CanRedo = {};
	AddCache = {
		BanditsAllied=true;
	};
	
};


-- MARK: 64 - Joseph's Crossbow
MissionLibrary.New{
	MissionId = 64;
	MissionType = MissionLibrary.MissionTypes.Secret;
	Name = "Joseph's Crossbow";
	From = "Joseph";
	Description = "You showed Joseph your crossbow..";
	Persistent = true;
	World = {"TheResidentials";};
	Checkpoint = {
		{Text="Figure out how to build Joseph's Crossbow";};
	};
	StartRequirements = {
		Level = 101;
	};
	GuideText = "Talk to Joseph";
	RewardText = "Received a Arelshift Cross Antique Skin-Perm";
	Rewards = {
		{Type="Item"; ItemId="arelshiftcrossantique"; Quantity=1;};
	};
	Markers = {};
	AddRequirements = {};
	
};


-- MARK: 65 - Eternal Inferno
MissionLibrary.New{
	MissionId = 65;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Eternal Inferno";
	Description = "Joseph wants to see the effects of killing zombies with fire.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	World = "TheResidentials";
	Checkpoint = {
		{Text="Kill $Kills zombies with Fire Damage";};
	};
	SaveData = {Kills=100;};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"zombie"; "rabbit";};};
	};
	AddRequirements = {
		{Type="Level"; Value=30};
	};
	
};


-- MARK: 66 - Monorail
MissionLibrary.New{
	MissionId=66;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Monorail";
	Description="Nate has been going to Sector D but he needs help with the monorail inside.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	Checkpoint={
		{Text="Objectives"; CompleteText="Well done"; Objectives={"CompleteSurvival", "ActivateMonorail"};};
	};
	Objectives={
		["CompleteSurvival"]={Index=1; Description="Reach Wave 5 in Sector: D";};
		["ActivateMonorail"]={Index=2; Description="Activate the Monorail";};
	};
	CompleteAfterObjectives=true; -- complete if all objectives are done.
	SaveData={};
	GuideText="";
	Tier="Hard";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Hard};
		{Type="Card"; Amount=NumberRange.new(2, 2); Types={"rabbit"; "bear";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	BoardPickFreq=8;
	
};


-- MARK: 67 - Capital Gains
MissionLibrary.New{
	MissionId=67;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Capital Gains";
	Description="Help Lewis stabilize the economy by selling some things.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	World="TheResidentials";
	Checkpoint={
		{Text="Sell items in the shop: $$Money/$$MaxMoney";};
	};
	SaveData={Money=0; MaxMoney=10000;};
	GuideText="";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"wolf"; "rat";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	
};


-- MARK: 68 - Sunken Salvages
MissionLibrary.New{
	MissionId=68;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Sunken Salvages";
	Description="Some cargo has been loss during the shipping, Cooper needs you to look for them in the sea.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	World="TheHarbor";
	Checkpoint={
		{Text="Search for $SalvagesLeft more sunken salvages in W.D Harbor.";};
	};
	SaveData={SalvagesLeft=3;};
	GuideText="";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"bear"; "snake";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	
};


-- MARK: 69 - Reserved Weapons
MissionLibrary.New{
	MissionId=69;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Reserved Weapons";
	Description="Get an amount of zombie kills with a type of weapon";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	Checkpoint={
		{Text="Kill $Kills zombies with a $WeaponType";};
	};
	SaveData = {
		Kills = 50;
		WeaponType = function()
			local list = {"Pistol"; "Rifle"; "Submachine Gun"; "Shotgun"; "Sniper";};
			return list[math.fmod(getDayNumber()*getHourNumber(), #list) +1];
		end;
	};
	GuideText="";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"boar"; "lion";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	
};


-- MARK: 70 - Anti Immunity
MissionLibrary.New{
	MissionId = 70;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Anti Immunity";
	Description = "Kill zombies that have immunity with a melee weapon";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Kill $Kills zombies with damage resistance with melee";};
	};
	SaveData = {
		Kills=10;
	};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"boar"; "zombie";};};
	};
	AddRequirements = {
		{Type="Level"; Value=30};
	};
};


-- MARK: 71 - High Value Package
MissionLibrary.New{
	MissionId=71;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="High Value Package";
	Description="Help deliver a high value package.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	Checkpoint={
		{Text="Pick up the package from Greg near the Harbor Docks.";};
		{Text="Bring the package to $TargetPlace.";};
	};
	SaveData={
		TargetPlace=function()
			local list = {"Frank in Sunday's Safehouse"; "Diana in Underbridge Safehouse"};
			return list[math.fmod(getDayNumber() * getHourNumber(), #list) +1];
		end;
	};
	GuideText="";
	Tier="Hard";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Hard};
		{Type="Item"; ItemId="deagleparts"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(2, 2); Types={"wolf"; "bear";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	SetMissionCheckpointOnStart=1;
	CanFastTravelWhenActive={2};
	
};


-- MARK: 72 - Making Weapons
MissionLibrary.New{
	MissionId = 72;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Making Weapons";
	From = "Mason";
	Description = "Mason teaches you how to make a weapon.";
	Persistent = true;
	Checkpoint = {
		{Text="Purchase a CZ75-Auto Pistol Blueprint from the shop";};
		{Text="Use the Workbench to build the CZ75-Auto Pistol"};
		{Text="Wait for the CZ75-Auto Pistol to build and collect it"};
		{Text="Collect the CZ75 pistol from the workbench"; Notify=true;};
	};
	GuideText = "Talk to Mason";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	Markers = {
		[2]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[3]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheWarehouse"; Label="Workbench"; Target=Vector3.new(29.8, 60.5, -40.5); Type=modMarkers.MarkerTypes.Waypoint;};
	};
};


-- MARK: 73 - Deadly Zeniths Strike
MissionLibrary.New{
	MissionId = 73;
	MissionType = MissionLibrary.MissionTypes.Faction;
	ExpireTime = FACTION_MISSION_EXPIRE_TIME;
	Name = "Deadly Zeniths Strike";
	From = "Faction";
	Description = "A zenith boss is approaching your faction headquarters. Call up faction members to take down the boss together.";
	Persistent = true;
	OneAtATime = true;
	World = {"Safehome"; "BioXResearch"};
	SaveData = {};
	Checkpoint = {
		{Text="Talk to Patrick";};
		{Text="Kill Zenith $BossName";};
	};
	GuideText = "Start by faction";
	FactionCosts = {
		{Type="Resource"; Per="Player"; Id="Food"; Value=8;};
		{Type="Resource"; Per="Player"; Id="Comfort"; Value=8;};
		{Type="Resource"; Per="Player"; Id="Ammo"; Value=8;};
	};
	FactionRewards = {
		{Type="Resource"; Id="Food"; Value=30;};
		{Type="Resource"; Id="Material"; Value=30;};
		{Type="Score"; Value=10;};
		{Type="Money"; Value=12000;};
	};
	FactionSuccessCriteria = {
		SuccessfulAgents = 4;
	};
	QuotaLimit = 10;
	
};


-- MARK: 74 - Breach by the Dead
MissionLibrary.New{
	MissionId=74;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Breach by the Dead";
	Description="Help defend a safehouse from a breach.";
	Timer=BOARD_TIME_LIMIT;
	Persistent=true;
	Checkpoint={
		{Text="Look for a safehouse which is getting breached right now, there may or may not be one right now.";};
		{Text="Keep killing zombies and barricade walls until the safehouse breach is over.";};
	};
	SaveData={};
	GuideText="";
	Tier="Hard";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Hard};
		{Type="Card"; Amount=NumberRange.new(2, 2); Types={"wolf"; "boar";};};
	};
	AddRequirements={
		{Type="Level"; Value=30};
	};
	
};


-- MARK: 75 - Medical Breakthrough
MissionLibrary.New{
	MissionId = 75;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Medical Breakthrough";
	From = "Rachel";
	Description = "Rachel has an epiphany about Stan and the possibility of his blood.";
	Persistent = true;
	Checkpoint = {
		{Text="Talk to Rachel to pick up the blood samples";};
		{Text="Head to W.D. Mall's Clinic Safehouse without destroying the blood samples"; Notify=true;};
		{Text="Find the laboratory in the Clinic Safehouse";};
		{Text="Look for fuel for the generator";};
		{Text="Activate the generator";};

		{Text="Figure out how to test the samples";}; -- 6
		{Text="Test the second sample";};
		{Text="Wait for the scan";};
		{Text="Talk to the patrol bandit";};
		--
		{Text="Fight off the bandits and finish testing the samples";};
		--
		
		{Text="Finish testing all the samples";}; -- 11
		{Text="Return to Rachel with the 4 sample reports";};
		
		{Text="Talk to Dr. Deniski in Warehouse Safehouse";};
		{Text="Return to Rachel with Dr. Deniski's insights";};
	};
	StartRequirements = {
		MissionCompleted={8;};
	};
	GuideText = "Talk to Rachel";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	Markers = {
		[3]={World="TheMall"; Label="Laboratory Entrance"; Target=Vector3.new(498.5, 116.2, -1196.8); Type=modMarkers.MarkerTypes.Waypoint;};
	};
	
};


-- MARK: 76 - Ziphoning Serum
MissionLibrary.New{
	MissionId=76;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name="Ziphoning Serum";
	Description="Rachel requires some items to create some Ziphoning Serum.";
	Timer=BOARD_TIME_LIMIT; 
	Persistent=true;
	Checkpoint={
		{Text="Objectives"; CompleteText="Trade the items with Rachel"; Objectives={"Item1"; "Item2"};};
	};
	Objectives={
		["Item1"]={Index=1; Description="$Amount Nekron Scales"; Type="RequireItem"; ItemId="nekronscales"; Amount=8;};
		["Item2"]={Index=2; Description="$Amount Nekron Particulate"; Type="RequireItem"; ItemId="nekronparticulate"; Amount=3;};
	};
	GuideText="Talk to Rachel to start";
	Tier="Normal";
	Rewards={
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"zombie"; "rabbit";};};
	};
	AddRequirements={
		{Type="MissionCompleted"; Value={75}};
	};
	
};


-- MARK: 77 - Belly of the Beast
MissionLibrary.New{
	MissionId = 77;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Belly of the Beast";
	From = "Mysterious Engineer";
	Description = "You found a piece of blueprint from the SunkenShip Chest, ask the Mysterious Engineer about it.";
	Persistent = true;
	Checkpoint = {
		{Text="Get eaten by Elder Vexeron";};
		{Text="Search for the missing blueprint pieces $PieceFound/2";};
		{Text="Exit Elder Vexeron at the end";};
		{Text="Talk to the Mysterious Engineer about the last piece";};
		{Text="Do the \"Sunken Salvages\" board mission when available";};

		{Text="Bring the final piece back to the Mysterious Engineer";};
	};
	StartRequirements = {
	};
	SaveData = {PieceFound=0;};
	GuideText = "Talk to Mysterious Engineer";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
	};
	Markers = {};
	
};


-- MARK: 78 - The Killer Hues
MissionLibrary.New{
	MissionId = 78;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "The Killer Hues";
	From = "Lydia";
	Description = "Lydia wants to shoot some zombies but she doesn't have a gun.";
	Persistent = true;
	Checkpoint = {
		{Text = "Talk to Lydia and give her a weapon";};
		{Text = "Look out for zombies breaching your safehome";};
		{Text = "Kill $PlayerKills zombies while Lydia watches you kill them";};
		{Text = "Let Lydia kill $LydiaKills zombies";};
		{Text = "Kill the rest of the zombies";};
		
		{Text = "Talk to Lydia";};
	};
	StartRequirements = {
	};
	SaveData = {
		PlayerKills = 5;
		LydiaKills = 10;
	};
	GuideText = "Talk to Lydia";
	Rewards = {
		{Type = "Perks"; Amount = PerksReward.Side};
	};
	AddRequirements = {
		{Type="Mission"; Id=54};
	};
	Markers = {};
	
};


-- MARK: 79 - Javelineer Prodigy
MissionLibrary.New{
	MissionId = 79;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Javelineer Prodigy"; 
	Description = "Kill enemies with throwing weapons.";
	Timer = BOARD_TIME_LIMIT; 
	Persistent = true;
	Checkpoint = {
		{Text = "Get $Kills Kills with a throwing weapon excluding explosives and flammables";};
	};
	SaveData = {
		Kills = 20;
	};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"bear"; "lion";};};
	};
	AddRequirements = {
		{Type="Level"; Value=30};
	};
};


-- MARK: 80 - Cargo Ship Enroute
-- MissionLibrary.New{
-- 	MissionId=80;
-- 	MissionType = MissionLibrary.MissionTypes.Core;
-- 	Name="Cargo Ship Enroute";
-- 	Storyline=StoryLineEnum.Rat;
-- 	From="Revas";
-- 	Description="Another cargo ship disaster.";
-- 	Persistent=true;
-- 	Checkpoint={
-- 		{Text="Talk to Revas";};
-- 	};
-- 	StartRequirements={
-- 		MissionCompleted={62};
-- 	};
-- 	GuideText="Talk to Revas";
-- 	Rewards={
-- 		{Type="Perks"; Amount=PerksReward.Core};
-- 	};
-- 	AddRequirements={};
-- 	Markers={
-- 	};
-- 	CanRedo={};
	
-- };


-- MARK: 81 - Fall of the Living
MissionLibrary.New{
	MissionId = 81;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Fall of the Living";
	From = "Joseph";
	Description = "Joseph made a deal with the Rats for walkie talkies, but they didn't deliver.";
	Persistent = true;
	Checkpoint = {
		{Text="Talk to Rats at The Harbor";};
		{Text="Talk to David to learn how to play Fall of the Living";};
		{Text="Win David in Fall of the Living";};
		{Text="Win Cooper in Fall of the Living";};
		{Text="Talk to Cooper";};

		{Text="Open the Emote menu to dance";};
		{Text="Talk to Cooper";};
		{Text="Talk to Cooper";};
		{Text="Talk to David";};
		{Text="Talk to Joseph";};
	};
	StartRequirements = {
		MissionCompleted={58};
		Level = 26;
	};
	LinkNextMission = 87;
	SaveData = {
		Flags = 0;
		CooperRematch = 0;
	};
	GuideText = "Talk to Joseph";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Mission"; Id=87};
	};
	AddRequirements = {};
	Markers = {
	};
	CanRedo = {};
	
};


-- MARK: 82 - Candy Hoarder
-- MissionLibrary.New{
-- 	MissionId=82;
-- 	MissionType = MissionLibrary.MissionTypes.Board;
-- 	Name="Candy Hoarder";
-- 	Description="Complete a Slaughterfest round with at least 500 candies.";
-- 	Timer=BOARD_TIME_LIMIT;
-- 	Persistent=true;
-- 	Checkpoint={
-- 		{Text="Complete a Slaughterfest round with at least 500 candies";};
-- 		{Text="Click Complete on mission menu";};
-- 	};
-- 	SaveData={};
-- 	GuideText="";
-- 	Tier="Halloween";
-- 	Rewards={
-- 		{Type="Perks"; Amount=PerksReward.Normal};
-- 		{Type="Item"; ItemId="slaughterfestcandybag"; Quantity=1;};
-- 	};
-- 	AddRequirements={
-- 		{Type="SpecialEvent"; Value="Halloween"};
-- 		{Type="Level"; Value=30};
-- 	};
-- };


-- MARK: 83 - Mass Slaughterer
-- MissionLibrary.New{
-- 	MissionId=83;
-- 	MissionType = MissionLibrary.MissionTypes.Board;
-- 	Name="Mass Slaughterer";
-- 	Description="Complete a Slaughterfest round and get 10 player kills.";
-- 	Timer=BOARD_TIME_LIMIT;
-- 	Persistent=true;
-- 	Checkpoint={
-- 		{Text="Objectives"; CompleteText="Complete a Slaughterfest round"; Objectives={"Objective1";};};
-- 	};
-- 	Objectives={
-- 		["Objective1"]={Index=1; Description="Get $Kills kills in Slaughterfest"; Type="SaveData"; Key="Kills"; CheckFunc=function(m, k, v)
-- 			return (k == "Kills" and v <= 0);
-- 		end};
-- 	};
-- 	SaveData={Kills=10;};
-- 	GuideText="";
-- 	Tier="Halloween";
-- 	Rewards={
-- 		{Type="Perks"; Amount=PerksReward.Normal};
-- 		{Type="Item"; ItemId="slaughterfestcandybag"; Quantity=1;};
-- 	};
-- 	AddRequirements={
-- 		{Type="SpecialEvent"; Value="Halloween"};
-- 		{Type="Level"; Value=30};
-- 	};
-- };


-- MARK: 84 - Jack of all Slaughter
-- MissionLibrary.New{
-- 	MissionId=84;
-- 	MissionType = MissionLibrary.MissionTypes.Board;
-- 	Name="Jack of all Slaughter";
-- 	Description="Complete a Slaughterfest round with different weapon kills.";
-- 	Timer=BOARD_TIME_LIMIT;
-- 	Persistent=true;
-- 	Checkpoint={
-- 		{Text="Objectives"; CompleteText="Complete a Slaughterfest round"; Objectives={"ItemA"; "ItemB"; "ItemC";};};
-- 	};
-- 	Objectives={
-- 		["ItemA"]={Index=1; Description="Get a kill with a $ItemA";};
-- 		["ItemB"]={Index=1; Description="Get a kill with a $ItemB";};
-- 		["ItemC"]={Index=1; Description="Get a kill with a $ItemC";};
-- 	};
-- 	SaveData={
-- 		ItemA=(function()
-- 			local list = {"minigun"; "p250"; "tacticalbow"};
-- 			return list[math.fmod(math.random(1, 999), #list) +1];
-- 		end);
-- 		ItemB=(function()
-- 			local list = {"survivalknife"; "machete"; "spikedbat";};
-- 			return list[math.fmod(math.random(1, 999), #list) +1];
-- 		end);
-- 		ItemC=(function()
-- 			local list = {"sledgehammer"; "shovel"; "broomspear";};
-- 			return list[math.fmod(math.random(1, 999), #list) +1];
-- 		end);
-- 	};
-- 	GuideText="";
-- 	Tier="Halloween";
-- 	Rewards={
-- 		{Type="Perks"; Amount=PerksReward.Normal};
-- 		{Type="Item"; ItemId="slaughterfestcandybag"; Quantity=1;};
-- 	};
-- 	AddRequirements={
-- 		{Type="SpecialEvent"; Value="Halloween"};
-- 		{Type="Level"; Value=30};
-- 	};
-- };


-- MARK: 85 - Whos that Survivor
MissionLibrary.New{
	MissionId = 85;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Whos that Survivor";
	Description = "Figure out which survivor to talk to.";
	Timer = BOARD_TIME_LIMIT; 
	Persistent = true;
	Checkpoint = {
		{Text="Talk to $NpcDesc";};
	};
	SaveData = {
		NpcName = (function(mission)
			local modNpcProfileLibrary = shared.require(game.ReplicatedStorage.Library.NpcProfileLibrary);
			local survivorsList = modNpcProfileLibrary:ListByMatchFunc(function(libItem)
				if libItem.Class == "Survivor" and libItem.Id ~= "Stan" and libItem.Id ~= "Robert" then
					return true;
				end
				return false;
			end);
			
			local npcProfileLib = survivorsList[math.random(1, #survivorsList)];
			local npcName = npcProfileLib.Id;

			mission.SaveData.NpcDesc = npcName;

			local DescTypes = {
				{Str=`a $Gender with $Hair`; Keys={"Gender"; "Hair"}; Gender={["M"]="guy"; ["F"]="gal"};};
				{Str=`some $Role $Gender`; Keys={"Gender"; "Role"}; Gender={["M"]="gentleman"; ["F"]="lady"};};
				{Str=`a $Gender wearing $Clothing`; Keys={"Gender"; "Clothing"}; Gender={["M"]="man"; ["F"]="woman"};};
				{Str=`someone with $Hair wearing $Clothing`; Keys={"Hair"; "Clothing"}};
				{Str=`someone with $Hair and $Beard`; Keys={"Hair"; "Beard"}};
				{Str=`a person with a $Item`; Keys={"Item";}};
			};
			for b=#DescTypes, 1, -1 do
				local missingKey = false;
				for c=1, #DescTypes[b].Keys do
					if npcProfileLib.Descriptors == nil or npcProfileLib.Descriptors[DescTypes[b].Keys[c]] == nil then
						missingKey = true;
					end
				end
				if missingKey then
					table.remove(DescTypes, b);
				end
			end

			local pickDesc = DescTypes[math.random(1, #DescTypes)];
			
			for b=1, #pickDesc.Keys do
				local key = pickDesc.Keys[b];
				local val = npcProfileLib.Descriptors[key];
				if key == "Gender" then
					if pickDesc[key] then
						pickDesc.Str = string.gsub(pickDesc.Str, `${key}`, pickDesc[key][val]);
					else
						pickDesc.Str = string.gsub(pickDesc.Str, `${key}`, val);
					end
				else
					if typeof(val) == "table" then
						pickDesc.Str = string.gsub(pickDesc.Str, `${key}`, val[math.random(1, #val)]);
					else
						pickDesc.Str = string.gsub(pickDesc.Str, `${key}`, val);
					end
				end
			end

			mission.SaveData.NpcDesc = pickDesc.Str;

			return npcName;
		end);
	};
	GuideText = "";
	Tier = "Easy";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"snake"; "rat";};};
	};
	AddRequirements = {
		{Type="Level"; Value=30};
	};
};


-- MARK: 86 - Candy Devourer
-- MissionLibrary.New{
-- 	MissionId=86;
-- 	MissionType = MissionLibrary.MissionTypes.Board;
-- 	Name="Candy Devourer";
-- 	Description="Complete a Slaughterfest round after eating different candies.";
-- 	Timer=BOARD_TIME_LIMIT;
-- 	Persistent=true;
-- 	Checkpoint={
-- 		{Text="Objectives"; CompleteText="Complete a Slaughterfest round"; Objectives={"ItemA"; "ItemB"; "ItemC";};};
-- 	};
-- 	Objectives={
-- 		["ItemA"]={Index=1; Description="Find and eat a $ItemA";};
-- 		["ItemB"]={Index=1; Description="Find and eat a $ItemB";};
-- 		["ItemC"]={Index=1; Description="Find and eat a $ItemC";};
-- 	};
-- 	SaveData={
-- 		List=(function(mission)
-- 			local candyTypes = {"wickedtaffy"; "cherrybloodbar"; "spookmallow"; "eyeballgummies"; "zombiejello"};

-- 			mission.SaveData.ItemA = table.remove(candyTypes, math.random(1, #candyTypes));
-- 			mission.SaveData.ItemB = table.remove(candyTypes, math.random(1, #candyTypes));
-- 			mission.SaveData.ItemC = table.remove(candyTypes, math.random(1, #candyTypes));

-- 			return {mission.SaveData.ItemA; mission.SaveData.ItemB; mission.SaveData.ItemC};
-- 		end)
-- 	};
-- 	GuideText="";
-- 	Tier="Halloween";
-- 	Rewards={
-- 		{Type="Perks"; Amount=PerksReward.Normal};
-- 		{Type="Item"; ItemId="slaughterfestcandybag"; Quantity=1;};
-- 	};
-- 	AddRequirements={
-- 		{Type="SpecialEvent"; Value="Halloween"};
-- 		{Type="Level"; Value=30};
-- 	};
-- };

-- MARK: 87 - Buyer's Remorse
MissionLibrary.New{
	MissionId = 87;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Buyer's Remorse";
	From = "Joseph";
	Description = "Frustrated with the missing deliveries from the Rats, Joseph has decided to take matters into his own hands.";
	Persistent = true;
	Checkpoint = {
		{Text="Talk to Joseph when you are ready";};
		{Text="Follow and defend Joseph";};
		{Text="Look for the walkies";};
		{Text="Talk to Caitlin";};
		{Text="Talk to Joseph";};

		{Text="Talk to Caitlin";};
		{Text="Talk to Joseph waiting at the Rat's Headquarters";};
		{Text="Head to The Residentials safehouse with Joseph and Caitlin";}; --8
		{Text="Talk to Caitlin waiting at the Community Safehouse";};
		{Text="Talk to Caitlin when you are ready to go";}; --10

		{Text="Follow Caitlin";};
		{Text="Objectives"; CompleteText="Talk to Caitlin"; Objectives={"PaperBox1"; "PaperBox2"; "PaperBox3";};}; --12
		{Text="Wait for Caitlin";};
		{Text="Enter the library backroom";};
		{Text="Open the box";};

		{Text="Wait for Joseph";};
		{Text="Leave the library backroom";};
		{Text="Head back to the Residentials Safehouse";}; --18
		{Text="Talk to Caitlin";};
		{Text="Talk to Caitlin";};
		
		{Text="Talk to Caitlin";};
	};
	Objectives={
		["PaperBox1"]={Index=1; Description="Open the first box";};
		["PaperBox2"]={Index=2; Description="Open the second box";};
		["PaperBox3"]={Index=3; Description="Open the third box";};
	};
	LogEntry = {
	};
	StartRequirements = {
		MissionCompleted={81};
		Level = 28;
	};
	LinkNextMission=88;
	SaveData = {};
	GuideText = "Talk to Joseph";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
		{Type="Mission"; Id=100};
		{Type="Mission"; Id=88; TestOnly=true;};
	};
	Markers = {
		[2]={Label="Joseph"; Target="Joseph"; Type=modMarkers.MarkerTypes.Npc;};
		[10]={World="TheResidentials"; Label="Caitlin"; Target="Caitlin"; Type=modMarkers.MarkerTypes.Npc;};
	};
	CanFastTravelWhenActive = {2;3;8;18;};
};

-- MARK: 88 - Shadows of Trust
MissionLibrary.New{
	MissionId = 88;
	MissionType = MissionLibrary.MissionTypes.Core;
	Name = "Shadows of Trust";
	From = "Joseph";
	Description = "Caitlin urgently needs Joseph's help, but he doesn't trusts her.";
	Persistent = true;
	Checkpoint = {
		{Text="Talk to Caitlin";};
		{Text="Wait for Caitlin";};
		{Text="Talk to Caitlin when you are ready to go";};
		{Text="Talk to Caitlin";};
		{Text="Enter the door";};
		
		{Text="Talk to Leo";};
		{Text="Talk to Shaw";};
		{Text="Talk to Leo";};
		{Text="Talk to Caitlin";};
		{Text="Head to the embassy north of the W.D. Mall";};

		{Text="Complete the Raid: North Star Embassy";};
		{Text="Return to Leo";};
	};
	LogEntry = {
	};
	StartRequirements = {
		MissionCompleted={87};
	};
	SaveData = {};
	GuideText = "Talk to Joseph";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Core};
	};
	Markers = {
		[1]={World="TheResidentials"; Label="Caitlin"; Target="Caitlin"; Type=modMarkers.MarkerTypes.Npc;};
		[9]={World="TheResidentials"; Label="Caitlin"; Target="Caitlin"; Type=modMarkers.MarkerTypes.Npc;};
		[10]={World="TheMall"; Label="Embassy"; Target=Vector3.new(1319.616, 98.465, -620.718); Type=modMarkers.MarkerTypes.Waypoint;};
		[11]={World="TheMall"; Label="Embassy"; Target=Vector3.new(1319.616, 98.465, -620.718); Type=modMarkers.MarkerTypes.Waypoint;};
		[12]={World="RadioStation"; Label="Leo"; Target="Leo"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 89 - AB: Shadow Basement
MissionLibrary.New{
	MissionId = 89;
	MissionType = MissionLibrary.MissionTypes.Mini;
	Name = "AB: Shadow Basement";
	Description = "Find and activate all the levers before the room is filled with toxic gas.";
	SaveData = {
		TitleText = "Raid: Abandoned Bunker";
	};
	Checkpoint = {
		{Text = "Find and activate all the levers";};
		{Text = "Find and activate $Count/$Total levers"};
		{Text = "Loot the locked room"};
	};
};

-- MARK: 90 - The Sunken Catalysts
MissionLibrary.New{
	MissionId = 90;
	MissionType = MissionLibrary.MissionTypes.Mini;
	Name = "The Sunken Catalysts";
	Description = "Salvage the items from the sunken ship.";
	SaveData = {
		Count = 0;
		Total = 3;
	};
	Checkpoint = {
		{Text = "Find a way into the sunken ship";};
		{Text = "Find a way to get rid of the Elder Vexeron"};
		{Text = "Enter the sunken ship"};
		{Text = "Talk to the Mysterious Engineer"};
		{Text = "Find and activate $Count/$Total levers"};

		{Text = "Find and salvage the Nekron Particulate tubes"};
		{Text = "Leave before the Elder Vexeron comes back"};
	};
};

-- MARK: 91 - Trimming the Corruption
MissionLibrary.New{
	MissionId = 91;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Trimming the Corruption";
	Description = "Over growth of the corruption is spreading everywhere, kill them.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Find and kill $Kills overgrown veins";};
	};
	SaveData = {Kills=20;};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="EventFlag"; Id="SafePage5"};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"wolf"; "rabbit"; "bear"};};
	};
	AddRequirements = {
		{Type="Level"; Value=150};
	};
	
};

-- MARK: 92 - Eerie Reflection
MissionLibrary.New{
	MissionId = 92;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Eerie Reflection";
	Description = "Safehouse survivors said they saw you outside while you were still in the safehouse, investigate what that could be.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Investigate $Area";};
		{Text="Kill Pathoroth";};
	};
	SaveData = {
		Area = function()
			local list = {
				"outside W.D. Warehouse: Office";
				"outside W.D. Warehouse: Sundays";
				"inside W.D. Warehouse: Bloxmart";
				"outside Underbridge Safehouse";
				"outside Train Station Safehouse";
				"above Train Station Safehouse";
				"outside W.D. Mall Safehouse";
				"near W.D. Mall Epic Cakery";
				"outside W.D. Mall";
				"outside Radio Station";
				"inside Fin's Automobile";
				"outside Hazelnut Cafe";
			};
			return list[math.random(1, #list)];
		end;
	};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="EventFlag"; Id="SafePage6"};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"lion"; "rabbit";};};
	};
	AddRequirements = {
		{Type="Level"; Value=200};
	};
	
};

--MARK: 93 - Parameters Secured
MissionLibrary.New{
	MissionId = 93;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Parameters Secured";
	Description = "Safehouse survivors needs some areas secured so that they can scavenge safely.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Secure the area $Area";};
	};
	SaveData = {
		Area = function()
			local list = shared.WorldName == "BioXResearch" and {"BioXResearch";} 
			or {
				"outside Sector F near Sewer Exit to W.D. Warehouse";
				"inside the Train Station near W.D. Mall entrance";
				"outside Radio Station near W.D. Mall";
				"in Bunker Inc. near Residentials Safehouse";
				"outside the Harbor Substation near the Golden Bridge";
			};
			return list[math.random(1, #list)];
		end;
	};
	GuideText = "";
	Tier = "Normal";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Normal};
		{Type="Card"; Amount=NumberRange.new(1, 2); Types={"snake";};};
	};
	AddRequirements = {
		{Type="Level"; Value=200};
	};
	
};

--MARK: 94 - Priority Raid
MissionLibrary.New{
	MissionId = 94;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Priority Raid";
	Description = "A large horde has been spotted to be infesting a facility!";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Complete Raid: $Raid";};
	};
	SaveData = {
		Raid = function()
			local list = { -- Raids unlocked by default.
				"Office";
				"BanditOutpost";
				"Tombs";
				"Railways";
				"Abandoned Bunker";
			};
			return list[math.random(1, #list)];
		end;
	};
	GuideText = "";
	Tier = "Hard";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Hard};
		{Type="Card"; Amount=NumberRange.new(2, 2); Types={"snake"; "lion"};};
	};
	AddRequirements = {
		{Type="Level"; Value=20};
	};
	
};

-- MARK: 95 - Basic Gun Component
MissionLibrary.New{
	MissionId = 95;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Basic Gun Component";
	From = "Russell";
	Description = "Mason says Russell knows how more advanced weapons work, go talk to him.";
	Persistent = true;
	World = {"TheWarehouse"; "TheMall";};
	Checkpoint = {
		{Text="Travel to W.D. Mall";};
		{Text="Defeat Zomborg until you obtain a Basic Gun Component Blueprint"; Objectives={"Blueprint"}; CompleteText="Build a Basic Gun Component";};
		{Text="Build a Basic Gun Component at the Workbench"; Objectives={"Component"}; CompleteText="Give Russell the Basic Gun Component";};
		{Text="Give Russell the Basic Gun Component";};
	};
	Objectives = {
		["Blueprint"]={Index=1; Description="Basic Gun Component Blueprint"; Type="RequireItem"; RememberCompleted=true; ItemId="basicgunpartbp";};
		["Component"]={Index=1; Description="Basic Gun Component"; Type="RequireItem"; RememberCompleted=true; ItemId="basicgunpart";};
	};
	GuideText = "Talk to Russell";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Money"; Amount=MoneyReward.Side};
		{Type="Item"; ItemId="metalpipes"; Quantity=3;};
		{Type="Mission"; Id=96};
	};
	Markers = {
		[1]={World="TheMall"; Label="W.D. Mall"; Target=Vector3.new(690.355, 64.16, -859.45); Type=modMarkers.MarkerTypes.Waypoint;};
		[2]={World="TheMall"; Label="W.D. Mall"; Target=Vector3.new(690.355, 64.16, -859.45); Type=modMarkers.MarkerTypes.Waypoint;};
		[4]={World="TheWarehouse"; Label="Russell"; Target="Russell"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 96 - Prime Gun Component
MissionLibrary.New{
	MissionId = 96;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Prime Gun Component";
	From = "Wilson";
	Description = "Wilson says his walkie talkie signal is too weak. Help him out.";
	Persistent = true;
	World = {"TheWarehouse";};
	Checkpoint = {
		{Text="Obtain a Walkie Talkie Blueprint"; Objectives={"Blueprint"}; CompleteText="Give Wilson the Walkie Talkie Blueprint"};
	};
	Objectives = {
		["Blueprint"]={Index=1; Description="Walkie Talkie Blueprint"; Type="RequireItem"; ItemId="walkietalkiebp";};
	};
	GuideText = "Talk to Wilson";
	AddRequirements = {
		{Type="Mission"; Id=95};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Money"; Amount=MoneyReward.Side};
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Wilson"; Target="Wilson"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 97 - Advance Gun Component
MissionLibrary.New{
	MissionId = 97;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Advance Gun Component";
	From = "Nate";
	Description = "Nate wants to upgrade his weapon and he needs something he can't get on his own.";
	Persistent = true;
	World = {"TheResidentials";};
	Checkpoint = {
		{Text="Buy an Advance Gun Component Blueprint from the Rats or the Bandits"; Objectives={"Blueprint"}; CompleteText="Give Nate the Advance Gun Component Blueprint";};
	};
	Objectives = {
		["Blueprint"]={Index=1; Description="Advance Gun Component Blueprint"; Type="RequireItem"; ItemId="advgunpartbp";};
	};
	GuideText = "Talk to Nate";
	AddRequirements = {
		{Type="Mission"; Id=96};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Side};
		{Type="Money"; Amount=MoneyReward.Side+6000};
		{Type="Mission"; Id=100};
	};
	Markers = {
		[1]={World="TheResidentials"; Label="Nate"; Target="Nate"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 98 - Basic to Prime Gun Component
MissionLibrary.New{
	MissionId = 98;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Basic to Prime Gun Component";
	From = "Russell";
	Description = "Russell offers to upgrade your Basic Gun Components.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	World = {"TheWarehouse";};
	Checkpoint = {
		{Text="Bring Russell the 2 Basic Gun Components"; Objectives={"Components"}; CompleteText="Exchange 2 Basic Gun Components for a Prime Gun Component";};
	};
	Objectives = {
		["Components"]={Index=1; Description="2 Basic Gun Components"; Type="RequireItem"; ItemId="basicgunpart"; Amount=2;};
	};
	GuideText = "Talk to Russell";
	AddRequirements = {
		{Type="Mission"; Id=96};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="Item"; ItemId="primegunpart"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"boar"; "rabbit"};};
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Russell"; Target="Russell"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 99 - Prime To Advance
MissionLibrary.New{
	MissionId = 99;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "Prime to Advance";
	From = "Wilson";
	Description = "Wilson's gear is damaged and he needs Prime Gun Components.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	World = {"TheWarehouse";};
	Checkpoint = {
		{Text="Bring Wilson the 2 Prime Gun Components"; Objectives={"Components"}; CompleteText="Exchange 2 Prime Gun Components for an Advance Gun Component";};
	};
	Objectives = {
		["Components"]={Index=1; Description="2 Prime Gun Components"; Type="RequireItem"; ItemId="primegunpart"; Amount=2;};
	};
	GuideText = "Talk to Wilson";
	AddRequirements = {
		{Type="Mission"; Id=97};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="Item"; ItemId="advgunpart"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"lion"; "wolf"};};
	};
	Markers = {
		[1]={World="TheWarehouse"; Label="Wilson"; Target="Wilson"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

-- MARK: 100 - Advance to Elite
-- temp, elitebp to be unlocked in later missions from military faction
MissionLibrary.New{
	MissionId = 100;
	MissionType = MissionLibrary.MissionTypes.Side;
	Name = "Advance to Elite";
	From = "Caitlin";
	Description = "Caitlin wants to help repair some things in the residentials. Help her out.";
	Persistent = true;
	World = {"TheResidentials";};
	Checkpoint = {
		{Text="Caitlin needs 3 Circuit Boards"; Objectives={"CircuitBoards"}; CompleteText="Give Caitlin the 3 Circuit Boards";};
	};
	Objectives = {
		["CircuitBoards"]={Index=1; Description="3 Circuit Boards"; Type="RequireItem"; ItemId="circuitboards"; Amount=3;};
	};
	GuideText = "Talk to Caitlin";
	AddRequirements = {
		{Type="Mission"; Id=87};
		{Type="Mission"; Id=97};
	};
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Easy};
		{Type="Item"; ItemId="elitegunpart"; Quantity=1;};
		{Type="Card"; Amount=NumberRange.new(1, 1); Types={"rat"; "lion"};};
	};
	Markers = {
		[1]={World="TheResidentials"; Label="Caitlin"; Target="Caitlin"; Type=modMarkers.MarkerTypes.Npc;};
	};
};

--MARK: 101 - The Undetectable
MissionLibrary.New{
	MissionId = 101;
	MissionType = MissionLibrary.MissionTypes.Board;
	Name = "The Undetectable";
	Description = "Complete a Raid without alerting the enemy backups.";
	Timer = BOARD_TIME_LIMIT;
	Persistent = true;
	Checkpoint = {
		{Text="Start Raid: $Raid";};
		{Text="Complete Raid: $Raid without alerting the enemy backups";};
	};
	SaveData = {
		Raid = function()
			local list = {
				"North Star Embassy";
			};
			return list[math.random(1, #list)];
		end;
	};
	GuideText = "";
	Tier = "Extreme";
	Rewards = {
		{Type="Perks"; Amount=PerksReward.Extreme};
		{Type="Card"; Amount=NumberRange.new(2, 3); Types={"snake"; "boar"; "lion"};};
	};
	AddRequirements = {
		{Type="Level"; Value=20};
		{Type="Mission"; Id=88};
	};
	BoardPickFreq=10;
};

return MissionLibrary;
