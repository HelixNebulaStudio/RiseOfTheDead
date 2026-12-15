local modItemsLibrary = shared.require(game.ReplicatedStorage.Library.ItemsLibrary);
--==
local modRewardsLibrary = shared.require(game.ReplicatedStorage.Library.RewardsLibrary);
local modBattlePassLibrary = shared.require(game.ReplicatedStorage.Library.BattlePassLibrary);
local modDropRateCalculator = shared.require(game.ReplicatedStorage.Library.DropRateCalculator);

local modConfigurations = shared.require(game.ReplicatedStorage.Library.Configurations);
local modRichFormatter = shared.require(game.ReplicatedStorage.Library.UI.RichFormatter);

--==
local function new(b, d) b.__index=b; modItemsLibrary:Add(setmetatable(d, b)); end;

function modItemsLibrary.onRequire()
    modColorPicker = shared.require(game.ReplicatedStorage.Library.UI.ColorPicker);

    --==========================================================[[ RESOURCE ]]==========================================================--
    local resourceBase = {
        Type = modItemsLibrary.Types.Resource;
        Tradable = modItemsLibrary.Tradable.Nontradable;
        Stackable = 200;
    };

    -- Common
    new(resourceBase, {Id="money"; Name="Money"; Icon="rbxassetid://86537766971763"; Stackable=10000; Description="$$$"; Sources={"Obtained by selling commodities, killing bosses, doing missions and more.";};});
    
    new(resourceBase, {Id="metal"; Name="Metal Scraps"; ThrowingJunk=true; Icon="rbxassetid://1551792125"; Description="Metallic scraps used in crafting metal objects.";});
    new(resourceBase, {Id="glass"; Name="Glass Shards"; Icon="rbxassetid://1551792117"; Description="Glass shards and pieces used in crafting glass objects.";});
    new(resourceBase, {Id="wood"; Name="Wooden Parts"; Icon="rbxassetid://1551280660"; Description="Wooden parts used in crafting wooden objects.";});
    new(resourceBase, {Id="cloth"; Name="Cloth"; Icon="rbxassetid://3580309486"; Description="Cloth used in crafting clothing or medical supplies.";});
    new(resourceBase, {Id="screws"; Name="Screws & Nails"; ThrowingJunk=true; Icon="rbxassetid://16520368724"; Description="Screws & Nails used in crafting structures.";});
    new(resourceBase, {Id="adhesive"; Name="Sticky Adhesive"; Icon="rbxassetid://16816518567"; Description="Sticky adhesive is a strong binding glue used in sticking objects together.";});

    new(resourceBase, {Id="steelfragments"; Name="Steel Fragments"; Icon="rbxassetid://8815170269"; Description="Steel Fragments used in crafting high quality items."; Sources={"Obtainable from <b>Lewis in the Rat Harbor Safehouse</b>";};});
    new(resourceBase, {Id="nekronparticulate"; Name="Nekron Particulate"; Icon="rbxassetid://11121659627"; Description="A tube of synthesized Nekron Particulate."; Sources={"Obtainable from <b>Coop: Sunken Ship</b>";};});

    new(resourceBase, {Id="coal"; Name="Coal"; Icon="rbxassetid://6117038530"; Description="A low grade fire fuel source."; Sources={"Obtained from <b>The Underground Cave</b>";} });
    new(resourceBase, {Id="sulfur"; Name="Sulfur"; Icon="rbxassetid://12122140942"; Description="Used in crafting gun powder and explosives."; Sources={"Obtained from <b>The Harbor Caves</b>";} });
    new(resourceBase, {Id="gunpowder"; Name="Gun Powder"; Icon="rbxassetid://12122129617"; Description="Used in crafting ammunition.";});

    new(resourceBase, {Id="nekronscales"; Name="Nekron Scales"; Icon="rbxassetid://14479314520"; Description="Dead and dried scales of Nekron."; Sources={"Obtainable from <b>Elder Vexeron's Tumours</b>"; "Obtainable from <b>Tendrils</b>"; "Mined from <b>Sector F</b>";};});


    --MARK: COMPONENTS
    --=========================================================[[ COMPONENTS ]]==========================================================--
    local componentsBase = {
        Type = modItemsLibrary.Types.Component;
        Tradable = modItemsLibrary.Tradable.PremiumOnly;
        Stackable = 10;
        NonPremiumTax = 5;
    };

    new(componentsBase, {Id="metalpipes"; Name="Metal Pipes"; Icon="rbxassetid://3238326135"; Description="Useful for transfering liquid or gas.";});
    new(componentsBase, {Id="igniter"; Name="Igniter"; Icon="rbxassetid://3238394477"; Description="Creates a spark when used, useful for igniting something.";});
    new(componentsBase, {Id="gastank"; Name="Gas Tank"; Icon="rbxassetid://3238394723"; Description="Useful for storing liquid or gas.";});
    new(componentsBase, {Id="battery"; Name="Battery"; Icon="rbxassetid://3592076927"; Description="Useful for storing electricity."; BaseValues={Power=100}; StackMatch={"Power"}});
    new(componentsBase, {Id="wires"; Name="Wires"; Icon="rbxassetid://3592663953"; Description="Useful for transfering electricity.";});
    new(componentsBase, {Id="motor"; Name="Electric Motor"; Icon="rbxassetid://3621925030"; Description="Useful for making things spin or generating electricity.";});
    new(componentsBase, {Id="circuitboards"; Name="Circuit Boards"; Icon="rbxassetid://4327228467"; Description="Useful for making electronic devices.";});
    new(componentsBase, {Id="lightbulb"; Name="Light Bulb"; Icon="rbxassetid://4578932663"; Description="Useful for lighting up the place.";});
    new(componentsBase, {Id="radiator"; Name="Radiator"; Icon="rbxassetid://4697683304"; Description="Useful to removing thermal energy.";});
    new(componentsBase, {Id="toxiccontainer"; Name="Toxic Waste Container"; Icon="rbxassetid://4819059189"; Description="Contains 1 kilogram of securely contained toxic waste.";});
    new(componentsBase, {Id="gears"; Name="Gears"; Icon="rbxassetid://10964927455"; Description="Useful for functional mechanisms.";});
    new(componentsBase, {Id="rope"; Name="Rope"; Icon="rbxassetid://13265271329"; Description="Useful for tying things together.";});
    new(componentsBase, {Id="tires"; Name="Tires"; Icon="rbxassetid://16836806362"; Description="Sturdy looking tires..";});
    new(componentsBase, {Id="lens"; Name="Clear Lens"; Icon="rbxassetid://79648787461338"; Description="Clear lens that can be used to magnify or minify.";});
    new(componentsBase, {Id="liquidmetalpolish"; Name="Liquid Metal Polish"; Icon="rbxassetid://12784244819"; Description="Useful for polishing tools and weapons.";});
    
    -- new(componentsBase, {Id="tier2augment"; Name="Tier 2 Augment"; TradingTax = 50; Icon="rbxassetid://16903224330"; Description="An augment to upgrade mods to tier 2."; });
    -- new(componentsBase, {Id="tier3augment"; Name="Tier 3 Augment"; TradingTax = 100; Icon="rbxassetid://16903249001"; Description="An augment to upgrade mods to tier 3."; });
    -- new(componentsBase, {Id="tier4augment"; Name="Tier 4 Augment"; TradingTax = 200; Icon="rbxassetid://16910121022"; Description="An augment to upgrade mods to tier 4."; });


    --MARK: WEAPONS
    --==========================================================[[ WEAPONS ]]==========================================================--
    local gunBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.PremiumOnly;
        Tags = {"Gun"; "Weapon"; "Skinnable";};
        SkinWear = true;
        NonPremiumTax = 1000;
    };

    local PASSIVE_WEAK_POINT_SENSE = `<b>[Passive] Weak Point Sense:</b> Shooting enemies reveals weak points, shooting them deals an additional 25% <b>PreModDamage</b>.`;
    local PASSIVE_CRITICAL_HIT = `<b>[Passive] Critical Hit:</b> Has a chance to do a crit which increases damage by a multiplier.`;
    local PASSIVE_DAMAGE_REV = `<b>[Passive] Damage Rev:</b> Does more damage the less ammo you have in your magazine.`
    local PASSIVE_DUAL_FOCUS = `<b>[Passive] Dual Focus:</b> When in focus, you instinctively aim each gun at an enemy closest to the center of your screen.`;

    new(gunBase, {Id="p250"; Name="P250"; Icon="rbxassetid://17007248915"; Tags={"Pistol"; "Secondary Weapon";}; Description=`A handy pistol.\n\n{PASSIVE_WEAK_POINT_SENSE}`; Sources={"Obtained from <b>Mason in The Beginning</b>";};});
    new(gunBase, {Id="cz75"; Name="CZ75-Auto"; Icon="rbxassetid://17007239643"; Tags={"Pistol"; "Secondary Weapon";}; Description=`High fire-rate automatic pistol.\n\n{PASSIVE_DAMAGE_REV}`;});
    new(gunBase, {Id="tec9"; Name="Tec-9"; Icon="rbxassetid://17007237750"; Tags={"Pistol"; "Secondary Weapon";}; Description="High power, high firerate pistol.\n\n<b>[Passive] Auto Trigger:</b> Sets the firing mode to automatic.";});
    new(gunBase, {Id="dualp250"; Name="Dual P250"; Icon="rbxassetid://17007236263"; Tags={"Pistol"; "Secondary Weapon";}; Description=`Two handy pistols.\n\n{PASSIVE_WEAK_POINT_SENSE}`;});
    new(gunBase, {Id="m9legacy"; Name="M9 Legacy"; Icon="rbxassetid://3296446616"; Tags={"Pistol"; "Secondary Weapon";}; NonPremiumTax=0; Description="A handy legacy pistol.";});
    new(gunBase, {Id="revolver454"; Name="Revolver 454"; Icon="rbxassetid://2009719243"; Tags={"Pistol"; "Secondary Weapon";}; Description="Also known as the Raging Bull 454, high power, high fire-rate revolver.";});
    new(gunBase, {Id="deagle"; Name="Desert Eagle"; Icon="rbxassetid://16238188322"; Tags={"Pistol"; "Secondary Weapon";}; Description="The hand cannon.\n\n<b>[Passive] Focus Charge:</b> Does more damage if you charge your focus by aiming down sights.";});

    new(gunBase, {Id="xm1014"; Name="XM1014"; Icon="rbxassetid://6523762932"; Tags={"Shotgun"; "Primary Weapon";}; Description="Quick fire-rate long barrel shotgun."; Sources={"Obtained from Warehouse for killing 100 Zombies";};});
    new(gunBase, {Id="sawedoff"; Name="Sawed-Off"; Icon="rbxassetid://17007247358"; Tags={"Shotgun"; "Primary Weapon";}; Description="Close range head remover with high multishot.";});
    new(gunBase, {Id="mariner590"; Name="Mariner 590"; Icon="rbxassetid://17007243924"; Tags={"Shotgun"; "Primary Weapon";}; Description="Quick and high damage tactical shotgun.";});
    new(gunBase, {Id="rusty48"; Name="Rusty 48"; Icon="rbxassetid://10390716871"; Tags={"Shotgun"; "Primary Weapon";}; TradingTax = 4900; Description=`Crudely made but powerful shotgun.\n\n{PASSIVE_CRITICAL_HIT}`;});
    new(gunBase, {Id="rechamber1216"; Name="Rechamber 1216"; Icon="rbxassetid://92627722665597"; Tags={"Shotgun"; "Primary Weapon";}; TradingTax = 9900; Description="Military grade mag based shotgun.\n\n<b>[Passive] Knockout Trigger:</b> Knocks out enemies on headshots for 2 seconds.";});

    new(gunBase, {Id="mp5"; Name="MP5"; Icon="rbxassetid://9960159062"; Tags={"Submachine Gun"; "Primary Weapon";}; Description="Quick fire-rate sub-machine gun."; Sources={"Obtained from Sundays for reaching Mastery Level 20";};});
    new(gunBase, {Id="mp7"; Name="MP7"; Icon="rbxassetid://9960161355"; Tags={"Submachine Gun"; "Primary Weapon";}; Description="Good accuracy and damage sub-machine gun.";});
    new(gunBase, {Id="czevo3"; Name="CZ-Scorpion EVO 3"; Icon="rbxassetid://4814129724"; Tags={"Submachine Gun"; "Primary Weapon";}; Description=`Extremely tactical sub-machine gun with a high base damage.\n\n{PASSIVE_DAMAGE_REV}`;});
    new(gunBase, {Id="vectorx"; Name="Vector X"; Icon="rbxassetid://8527896764"; Tags={"Submachine Gun"; "Primary Weapon";}; TradingTax = 4900; Description=`Elite sub-machine gun with built-in suppressor.\n\n{PASSIVE_CRITICAL_HIT}`;});
    new(gunBase, {Id="dualuzi"; Name="Dual Uzi"; Icon="rbxassetid://70941686222281"; Tags={"Submachine Gun"; "Primary Weapon";}; TradingTax = 9900; Description=`Light and versatile dual-wielded smgs.\n\n{PASSIVE_DUAL_FOCUS}`;});

    new(gunBase, {Id="m4a4"; Name="M4A4"; Icon="rbxassetid://5166150878"; Tags={"Rifle"; "Primary Weapon";}; Description="Military grade M4 rifle capable of high damage and long range shooting.";});
    new(gunBase, {Id="ak47"; Name="AK-47"; Icon="rbxassetid://5166397129"; Tags={"Rifle"; "Primary Weapon";}; Description="High damage, high magazine capacity, and great fire-rate. Quite a noise maker.";});
    new(gunBase, {Id="fnfal"; Name="FN FAL"; Icon="rbxassetid://17007249959"; Tags={"Rifle"; "Primary Weapon";}; Description="The FN FAL is a high damage rifle with a very high fire rate.";});
    new(gunBase, {Id="sr308"; Name="SR-308"; Icon="rbxassetid://16570523670"; Tags={"Rifle"; "Primary Weapon";}; Description=`Ergonomic Russian battle rifle.\n\n{PASSIVE_CRITICAL_HIT}`;});

    new(gunBase, {Id="awp"; Name="AWP"; Icon="rbxassetid://5166454078"; Tags={"Sniper"; "Primary Weapon";}; Description="High Damage, high recoil and long ranged rifle.";});
    new(gunBase, {Id="rec21"; Name="Rec-21"; Icon="rbxassetid://6532745901"; Tags={"Sniper"; "Primary Weapon";}; Description="High power, light weight tactical sniper rifle.";});
    new(gunBase, {Id="grandgarand"; Name="Grand Garand"; Icon="rbxassetid://118201286435452"; Tags={"Sniper"; "Primary Weapon";}; TradingTax = 9900; Description="The good ol' battle tested semi-automatic m1 garand.\n\n<b>[Passive] Ricochet Rifling:</b> Shots will ricochet to nearby enemies.";});

    new(gunBase, {Id="minigun"; Name="Minigun"; Icon="rbxassetid://5175211604"; Tags={"Heavy machine gun"; "Primary Weapon";}; Description="It weighs fifty seven kilograms and fires two hundred dollar, custom-tooled cartridges at ten thousand rounds per minute. It costs four hundred thousand dollars to fire this weapon... for twelve seconds.";});
    new(gunBase, {Id="desolatorheavy"; Name="Desolator Heavy"; Icon="rbxassetid://6244386293"; Tags={"Heavy machine gun"; "Primary Weapon";}; Description="Heavy machine gun that desolates your enemies. Design inspired by the negev LMG, the Desolator Heavy is a high power concentrated machine gun firing heavy rounds.\n\n<b>[Passive] Rapid Fire:</b> Weapon fire rate and accuracy will increase as the weapon warms up from firing.";});

    new(gunBase, {Id="flamethrower"; Name="Flamethrower"; Icon="rbxassetid://17005466120"; Tags={"Incendiary"; "Launcher"}; Description="Burn zombies, burn!\n\n<b>[Passive] Liquid Flame:</b> Ignites enemies and do burn damage over time.";});

    new(gunBase, {Id="grenadelauncher"; Name="Grenade Launcher"; Icon="rbxassetid://17005464588"; Tags={"Explosive"; "Launcher"}; Description="Explosion does area-of-effect damage, meaning the damage is divided by the amount of enemies in the area and overall an amazing killing machine.";});
    new(gunBase, {Id="at4"; Name="AT4 Rocket Launcher"; Icon="rbxassetid://6436980949"; Tags={"Explosive"; "Launcher"}; Description="Perfectly designed to annihilate hordes and hordes of zombies.";});

    new(gunBase, {Id="tacticalbow"; Name="Tactical Bow"; Icon="rbxassetid://5456918610"; Tags={"Bow"}; Description="High damage tactical bow.";});
    new(gunBase, {Id="arelshiftcross"; Name="Arelshift Cross"; Icon="rbxassetid://13161587904"; Tags={"Bow";}; TradingTax = 4900; Description="A scoped semi-automatic crossbow.";});


    local meleeBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.PremiumOnly;
        Tags = {"Melee"; "Weapon"; "Skinnable";};
        SkinWear = true;
        NonPremiumTax = 500;
    };
    new(meleeBase, {Id="survivalknife"; Name="Survival Knife"; Icon="rbxassetid://3681185617"; Tags={"Edged Melee"}; Description="Knife designed to be used in survival situations.";});
    new(meleeBase, {Id="machete"; Name="Machete"; Icon="rbxassetid://4469866502"; Tags={"Edged Melee"}; Description="A heavy duty zombie killer, can't get far without it."; Sources={"Obtained from Sundays for killing 5 Bosses";};});
    new(meleeBase, {Id="jacksscythe"; Name="Jack's Scythe"; Icon="rbxassetid://5816459861"; Tags={"Edged Melee"}; Description="Jack's very own scythe.";});
    new(meleeBase, {Id="chainsaw"; Name="Chainsaw"; Icon="rbxassetid://7319587982"; Tags={"Edged Melee"}; Description="Cutting through zombies has never been easier.";});
    new(meleeBase, {Id="fireaxe"; Name="Fire Axe"; Icon="rbxassetid://12865194088"; Tags={"Edged Melee"}; Description="Not exactly an axe on fire.\n<b>[Passive] Axe of Fire:</b> Ignite enemies for 4 seconds dealing PreModDamage x number of stacks. Each hit doubles the stacks, but does not refresh debuff duration.";});
    new(meleeBase, {Id="megaswitchblade"; Name="Mega Switchblade"; Icon="rbxassetid://111485795155248"; Tags={"Edged Melee"; "Blunt Melee";}; Description="Just a very big switchblade. <b>Active:</b> Switch between <b>Edged Melee</b> and <b>Blunt Melee</b>.";});
    new(meleeBase, {Id="icepicks"; Name="Ice Picks"; Icon="rbxassetid://118479926752948"; Tags={"Edged Melee"; "Unobtainable"}; Description="Two picks for ice picking.\n<b>[Passive] Frozen Tip:</b> Enemies hit are affected with a 1s Frostbitten debuff. Cooldown: 2 seconds\n\n<b>[Passive] Peak Reacher:</b> Focusing while in air lets you mount onto walls with an ice pick.\n\n<b>[Passive] Chained Attack:</b>Has built-in auto swing.";});

    new(meleeBase, {Id="spikedbat"; Name="Spiked Bat"; Icon="rbxassetid://4600968105"; Tags={"Blunt Melee"}; Description="Time to hit some home runs on these zombies.";});
    new(meleeBase, {Id="crowbar"; Name="Crowbar"; Icon="rbxassetid://4843541333"; Tags={"Blunt Melee"}; Description="A handy tool to break free.";});
    new(meleeBase, {Id="sledgehammer"; Name="Sledgehammer"; Icon="rbxassetid://5175332306"; Tags={"Blunt Melee"}; Description="A construction grade sledgehammer.\n<b>[Passive] Spinning Destruction: Every 3rd attack performs a spin attack.</b>";});
    new(meleeBase, {Id="naughtycane"; Name="Naughty Cane"; Icon="rbxassetid://5966504204"; Tags={"Blunt Melee"}; Description="Bad zombie! *bonk*";});
    new(meleeBase, {Id="shovel"; Name="Shovel"; Icon="rbxassetid://8814526891"; Tags={"Blunt Melee"}; Description="A gardener's trusty shovel. Good for digging graves and maybe sand on the seabed.";});

    new(meleeBase, {Id="pickaxe"; Name="Pickaxe"; Icon="rbxassetid://5175332073"; Tags={"Pointed Melee"; "Throwable"}; Description="A construction grade pickaxe.";});
    new(meleeBase, {Id="broomspear"; Name="Broom Spear"; Icon="rbxassetid://5120882769"; Tags={"Pointed Melee"; "Throwable"}; Description="Chipped out from a broom stick.";});
    new(meleeBase, {Id="boomerang"; Name="Boomerang"; Icon="rbxassetid://17763515915"; Tags={"Pointed Melee"; "Throwable"}; Description="A light weight sharp tip boomerang. Has built-in ricochet when thrown.";});

    new(meleeBase, {Id="inquisitorssword"; Name="The Inquisitor's Sword"; Icon="rbxassetid://12163013682"; Tradable=modItemsLibrary.Tradable.Nontradable; Tags={"Edged Melee"; "Unobtainable"}; Description="The Inquisitor's Sword, earned by contributing to the inquisition of bugs and testing in Rise of the Dead.";});
    new(meleeBase, {Id="tankerrebar"; Name="Tanker's Rebar"; Icon="rbxassetid://16798723165"; Tradable=modItemsLibrary.Tradable.Nontradable; Tags={"Blunt Melee"; "Unobtainable"}; Description="Rebar with a slab of concrete stuck to its end. Used by the Tanker.";});


    --MARK: THROWABLES
    --==========================================================[[ THROWABLES ]]==========================================================--
    local throwableBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Throwable"; "Weapon"};
        Stackable = 10;
    }

    new(throwableBase, {Id="mk2grenade"; Name="Mk2 Grenade"; Icon="rbxassetid://5018436895"; Tags={"Explosive"}; Description="Throwable explosive thingy. Does 5% of the enemies' max health on explode, minimal damage is 100.";});
    new(throwableBase, {Id="stickygrenade"; Name="Sticky Grenade"; Icon="rbxassetid://5106343976"; Tags={"Explosive"}; Description="Sticks to surfaces thrown on. Does 10% of the enemies' max health on explode, minimal damage is 200.";});
    new(throwableBase, {Id="explosives"; Name="Explosives"; Icon="rbxassetid://7304930076"; Tags={"Explosive"}; Description="Does 10% of the enemies' max health when thrown, minimal damage is 50.";});

    new(throwableBase, {Id="molotov"; Name="Molotov"; Icon="rbxassetid://5088295501"; Tags={"Incendiary"}; Description="Ignites surrounding area on fire on impact, does 1% (Min: 25 damage) of the enemies' max health every 0.5 seconds.";});

    new(throwableBase, {Id="snowballs"; Name="Snowballs"; Icon="rbxassetid://11464691441"; Stackable=false; Tags={"Frostivus"}; Description="Who wants a snowball fight? Does special damage to Winter Treelums.";});
    new(throwableBase, {Id="throwablejunk"; Name="Throwable Junk"; Icon="rbxassetid://1551792125"; Stackable=false; Tags={"Unobtainable"}; Description="Throwable junk, good for distracting enemies.";});


    --MARK: CLOTHING
    --==========================================================[[ CLOTHING ]]==========================================================--
    local clothingBase = {
        Type = modItemsLibrary.Types.Clothing;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {};
        
        OnInstantiate=function(storageItem, itemData)
            if not modItemsLibrary:HasTag(storageItem.ItemId, "Head") then return end;
            
            local rawItemValues = itemData and itemData.Values;
            if rawItemValues and rawItemValues.Seed then return end;
            
            storageItem:SetValues("Seed", math.random(1, 999));
        end;
    }

    -- Head
    new(clothingBase, {Id="cowboyhat"; Name="Cowboy Hat"; Icon="rbxassetid://4994923375"; Tags={"Head"}; Description="I will be the one yeeee-haw-ing around here.\n\n<b>[Passive] Gunslinger Lock-In:</b> Removes damage distance fall off for equipped pistol.";});
    new(clothingBase, {Id="gasmask"; Name="Gas Mask"; Icon="rbxassetid://6971981402"; Tags={"Head"}; Description="Hudda hudda huuh! Reduce effects and damage from gas clouds and toxic damages.";});
    new(clothingBase, {Id="nekronmask"; Name="Nekron Mask"; Icon="rbxassetid://5419783427"; Tags={"Head"}; DestroyOnExpire=true; Description="Once you put it on, the mask will start consuming itself and some zombies will start looking like you.. (It will continue to consume even if you take the mask off.)"; Sources={"Obtained in <b>Mission: Vindictive Treasure</b>";};  });
    new(clothingBase, {Id="cultisthood"; Name="Cultist Hood"; Icon="rbxassetid://5550425398"; Tags={"Head"}; Description="Live in the shadows and pull the strings..\n\n<b>[Passive] Hoods Pact:</b> When damaged by a zombie, a Cultist will spawn to help you kill the zombie. (Cooldown: 15s)"; Sources={"Obtained in <b>Mission: Vindictive Treasure</b>";};  });
    new(clothingBase, {Id="onyxhoodiehood"; Name="OnyxHound Hoodie's Hood"; Icon="rbxassetid://71050005269381"; Tags={"Head"}; Description="Ultra Rare OnyxHound Hood.";});
    new(clothingBase, {Id="disguisekit"; Name="Disguise Kit"; Icon="rbxassetid://5783987908"; Tags={"Head"}; Usable="Disguise"; Description="Disguise yourself as anything available. Right-click to open disguse menu. To unlock new disguises, get kills in order to unlock. Unlock progress only saves on this item, so deleting this item will lose your disguise progression. Trading this item will also lose all kills saved in this item.\n\nDisguises affect how Npcs behave.";});
    new(clothingBase, {Id="nvg"; Name="Night Vision Goggles"; Icon="rbxassetid://108723648769674"; Tags={"Head"}; Description="Night vision goggles.\n\n<b>[Passive] Nights Light:</b> Enhances visibility in the dark.";});
    new(clothingBase, {Id="strawhat"; Name="Straw Hat"; Icon="rbxassetid://6416330399"; Tags={"Head"}; Description="It ain't much, but it's honest hard work.";});
    new(clothingBase, {Id="zriceraskull"; Name="Zricera Skull"; Icon="rbxassetid://6806306800"; Tags={"Head"}; Description="Strength of a beast and shield of the skull.";});
    new(clothingBase, {Id="hazmathood"; Name="Hazmat Hood"; Icon="rbxassetid://7021892111"; Tags={"Head"}; Description="Hazmat hood part of the hazmat suit.";});
    new(clothingBase, {Id="tophat"; Name="Top Hat"; Icon="rbxassetid://7558620967"; Tags={"Head"; "Slaughterfest";}; Description="Just like Jack Reap's top hat.";});
    new(clothingBase, {Id="clownmask"; Name="Clown Mask"; Icon="rbxassetid://7558621997"; Tags={"Head"; "Slaughterfest";}; Description="Creepy clown mask.";});
    new(clothingBase, {Id="divinggoggles"; Name="Diving Goggles"; Icon="rbxassetid://10332700358"; Tags={"Head"; "Diving Gear"}; Description="Improves underwater visibility.";});
    new(clothingBase, {Id="balaclava"; Name="Balaclava"; Icon="rbxassetid://8596749820"; Tags={"Head"}; Description="Balaclava just looks funny.\n\n<b>[Passive] Sneaky Beaky:</b> Noise alert range reduced by half.";});
    new(clothingBase, {Id="skullmask"; Name="Skull Mask"; Icon="rbxassetid://11235442025"; Tags={"Head"; "Slaughterfest";}; Description="Spooky, scary skeletons. Send shivers down your spine..";});
    new(clothingBase, {Id="maraudersmask"; Name="Marauder's Mask"; Icon="rbxassetid://11269436198"; Tags={"Head"; "Slaughterfest";}; Description="The silent marauder stalks it's prey at night.";});
    new(clothingBase, {Id="clothbagmask"; Name="Cloth Bag Mask"; Icon="rbxassetid://13985462066"; Tags={"Head";}; Description="Cloth bag mask, great for covering hostages' head and limit vision.";});
    new(clothingBase, {Id="hardhat"; Name="Hard Hat"; Icon="rbxassetid://12439223859"; Tags={"Head";}; Description="A construction hard hat, provides light to the surrounding.";});
    new(clothingBase, {Id="fedora"; Name="Fedora"; Icon="rbxassetid://14235302470"; Tags={"Head";}; Description="*Tips Fedora*";});
    new(clothingBase, {Id="santahat"; Name="Santa Hat"; Tradable=modItemsLibrary.Tradable.Tradable; Icon="rbxassetid://6108356239"; Tags={"Head"; "Christmas"; "Frostivus"}; Description="Merry Christmas, ho ho ho!\n\n<b>[Passive] Colored Gifts:</b> Increases the drop rate of specific colored <b>Frostivus</b> gifts based on your hat color. (Default: Red)";});
    new(clothingBase, {Id="greensantahat"; Name="Green Santa Hat"; Tradable=modItemsLibrary.Tradable.Tradable; Icon="rbxassetid://6122942270"; Tags={"Head"; "Christmas"; "Frostivus"}; Description="Merry Christmas, ho ho ho!\n\n<b>[Passive] Colored Gifts:</b> Increases the drop rate of green <b>Frostivus</b> gifts based on your hat color.";});
    new(clothingBase, {Id="bunnymanhead"; Name="Bunny Man's Head"; Icon="rbxassetid://4845183167"; Tags={"Head"; "Easter"}; Description="Bunny Man's Headwear.\n\n<b>[Passive] Dead Bunny:</b>  Normal environmental Zombies will ignore you during the Easter event.\nEvent-Active: "..tostring(modConfigurations.SpecialEvent.Easter); Sources={"Obtained from <b>The Bunny Man in Mission: Bunny Man's Eggs</b>";};});
    new(clothingBase, {Id="jackolantern"; Name="Jack o' Lantern"; Icon="rbxassetid://14951707178"; Tags={"Head"; "Slaughterfest";}; Description="Where Jack watches through the jacks o lanterns.";});
    new(clothingBase, {Id="ninjashroud"; Name="Ninja Shroud"; Icon="rbxassetid://88409858365523"; Tags={"Head";}; Description="Comfortable cloth shroud.\n\n<b>[Passive] Ninja Fleet:</b> Sprint button is now a dash button. You automatically sprint when you haven't taken damage to your health for an amount of time. Your base move speed is reduced but sprint speed is increased.";});
    new(clothingBase, {Id="knightshelmet"; Name="Knight's Helmet"; Icon="rbxassetid://134453328061975"; Tags={"Head";}; Description="The helmet of ser Duncan the big.\n\n<b>[Passive] Helm Overwhelm:</b> When you take armor damage and not wounded, you heal 10% damage of the damage taken.";});

    -- Chest
    new(clothingBase, {Id="greytshirt"; Name="T-Shirt"; Icon="rbxassetid://5756503297"; Tags={"Chest"}; Description="Comfy T-Shirt. Gives you <b>1 Armor Point</b> for protection.";});
    new(clothingBase, {Id="xmassweater"; Name="Xmas Sweater"; Tradable=modItemsLibrary.Tradable.Tradable; Icon="rbxassetid://6126020940"; Tags={"Chest"; "Christmas"; "Frostivus"}; Description="Xmas Sweater.";});
    new(clothingBase, {Id="prisonshirt"; Name="Prisoner's Shirt"; Icon="rbxassetid://5627570767"; Tags={"Chest"}; Description="The Prisoner's Shirt.";});
    new(clothingBase, {Id="onyxhoodie"; Name="OnyxHound Hoodie"; Icon="rbxassetid://139334359114467"; Tags={"Chest"}; Description="Rare OnyxHound Hoodie.";});
    new(clothingBase, {Id="labcoat"; Name="Lab Coat"; Icon="rbxassetid://4978200934"; Tags={"Chest"}; Description="Protects you from chemicals and gases.\n\n<b>[Passive] Lab Safety:</b> Gain 100 damage protection only for toxic gas damage. Recharge delay 10s, Recharge rate 5/s.";});
    new(clothingBase, {Id="plankarmor"; Name="Plank Armor"; Icon="rbxassetid://5765969051"; Tags={"Chest"}; Description="Makeshift wooden plank armor, providing <b>Armor Points</b> and <b>Bullet Protection</b>.";});
    new(clothingBase, {Id="scraparmor"; Name="Scrap Armor"; Icon="rbxassetid://6996766551"; Tags={"Chest"}; Description="Makeshift metal scrap armor, providing <b>Armor Points</b> and <b>Bullet Protection</b>.";});
    new(clothingBase, {Id="highvisjacket"; Name="High Visibility Jacket"; Icon="rbxassetid://8488333823"; Tags={"Chest"}; Description="The high visibility jacket providing <b>Warmth</b> and <b>Armor Points</b>.";});
    new(clothingBase, {Id="nekrostrench"; Name="Nekros Trench Coat"; Icon="rbxassetid://14423236705"; Tags={"Chest"}; Description="Trench coat covered in dried Nekron leather, scales and veins.\n\n<b>[Passive] Nekrosis Heal:</b> +2HP/s, The passive will be disabled for 15s if you take any damage.";});
    new(clothingBase, {Id="tirearmor"; Name="Tire Armor"; Icon="rbxassetid://16791518600"; Tags={"Chest"}; Description="Tire armor, made with tires.\n\n<b>[Passive] Melee Dampening:</b> When equipping a melee, grants a chance to block damage from melee attacks. Reduced damage minimum capped at 1.";});
    new(clothingBase, {Id="apron"; Name="Apron"; Icon="rbxassetid://17381982100"; Tags={"Chest"}; Description="The butcher's apron.\n\n<b>[Passive] Splash Reflect:</b> Splash effects from enemies are reflected by 200%, Ticks' detonation does twice the damage and stun duration to surrounding enemies.";});
    new(clothingBase, {Id="ninjacloak"; Name="Ninja Cloak"; Icon="rbxassetid://134341247648095"; Tags={"Chest"}; Description="Light and resistent, feels a lot more flexible to move in.\n\n<b>[Passive] Ninja Agility:</b> Adds the ability to climb wall ledges and perform an air jump.";});
    new(clothingBase, {Id="pouchvest"; Name="Pouch Vest"; Icon="rbxassetid://92390159961036"; Tags={"Chest"}; Description="Lightweight militant pouch vest.\n\n<b>[Passive] Bullet Recouper:</b> Hitscan shots that missed have a 50% chance to be recouped.";});
    new(clothingBase, {Id="eodvest"; Name="EOD Vest"; Icon="rbxassetid://134438687891209"; Tags={"Chest"}; Description="Explosive Ordnance Disposal vest for bomb removal.";});

    -- Pants
    new(clothingBase, {Id="prisonpants"; Name="Prisoner's Pants"; Icon="rbxassetid://5627737032"; Tags={"Legs"}; Description="The Prisoner's Pants.";});


    -- Gloves
    new(clothingBase, {Id="leathergloves"; Name="Leather Gloves"; Icon="rbxassetid://16988021003"; Tags={"Gloves"}; Description="Helps reduce pressure on your grips, providing additional 30 max stamina.";});
    new(clothingBase, {Id="armwraps"; Name="Arm Wraps"; Icon="rbxassetid://7068678585"; Tags={"Gloves"}; Description="Everybody was kung fu fightin'.";});
    new(clothingBase, {Id="vexgloves"; Name="Vexeron Gloves"; Icon="rbxassetid://7181328504"; Tags={"Gloves"}; Description="Gloves made with Vexeron skin, providing additional 50 max stamina.";});
    new(clothingBase, {Id="militarygloves"; Name="Military Gloves"; Icon="rbxassetid://104251726752152"; Tags={"Gloves"}; Description="Standard digital camouflage gloves, handy for holding guns.\n\n<b>[Passive] Instinctive Bullseye:</b> When landing a shot on an enemy, the first hitscan will be redirected at the enemies' head if they have one.";});

    -- Shoes
    new(clothingBase, {Id="brownleatherboots"; Name="Leather Boots"; Icon="rbxassetid://89716224000012"; Tags={"Shoes"}; Description="These look great on you.\n\n<b>[Passive] Bull Leaping:</b> Slide jumping adds 10 units/sec launch speed.";});
    new(clothingBase, {Id="militaryboots"; Name="Military Boots"; Icon="rbxassetid://17022087037"; Tags={"Shoes"}; Description="Military grade boots.\n\n<b>[Passive] Firm Footing:</b> Reduces movement impairment debuffs by 20%.";});
    new(clothingBase, {Id="divingfins"; Name="Diving Fins"; Icon="rbxassetid://10334749462"; Tags={"Shoes"; "Diving Gear"}; Description="Swim like a fish.\n\n<b>[Passive] Dolphin Stride:</b> Improves underwater mobility.";});
    new(clothingBase, {Id="greavesandsabatons"; Name="Greaves and Sabatons"; Icon="rbxassetid://101266147153196"; Tags={"Shoes";}; Description="Polished metal plating wrapped around your legs and feet. <b>[Passive] Chivalrous Kick:</b> Sliding allows you to go through enemies and knocks them away.";});

    -- Misc Wear
    new(clothingBase, {Id="brownbelt"; Name="Tactical Belt"; Icon="rbxassetid://4789684750"; Tags={"Belt"; "Utility Wear";}; Description="A tactical belt. Adds an extra hot bar slot.";});
    new(clothingBase, {Id="watch"; Name="Watch"; Icon="rbxassetid://6306934431"; Tags={"Utility Wear";}; Description="Tick-tock-tick-tock. Tells the time on your hud.";});
    new(clothingBase, {Id="divingsuit"; Name="Diving Suit"; Icon="rbxassetid://10342826622"; Tags={"FullBody"; "Diving Gear"; "Utility Wear";}; Description="Reduces oxygen cost while being underwater and increases oxygen restore rate.";});
    new(clothingBase, {Id="inflatablebuoy"; Name="Inflatable Buoy"; Icon="rbxassetid://10393385339"; Tags={"Utility Wear";}; Description="Helps you float to the top when swimming.";});
    new(clothingBase, {Id="mercskneepads"; Name="Merc's Knee Pads"; Icon="rbxassetid://11026588384"; Tags={"Utility Wear"}; Description="A mercenary's favourite holster and knee pads, tactical holster reducing <b>Equip Time</b>.";});
    new(clothingBase, {Id="portableautoturret"; TradingTax=9900; Usable="Configure"; CanVanity=false; Name="Portable Auto Turret"; StoragePresetId="portableautoturret"; Icon="rbxassetid://139796387934890"; Tags={"Utility Wear"}; Description="A wearable portable auto turret designed by the Mysterious Engineer. Requires batteries to run. Configure to equipped your weapon onto the arm and fine tune the P.A.T. to how you want it to function, but due to it's crude nature, the arm's aim accuracy can be underwhelming and reload times are 3x as slow."; Sources={"Obtained in <b>Mission: Belly of the Beast</b>";}; });
    new(clothingBase, {Id="snowsledge"; Name="Snow Sledge"; Icon="rbxassetid://81677686649543"; Tags={"Utility Wear"}; Description="A home-made wooden sledge.\n\n<b>[Passive] Sledding:</b>Start sledding when you slide, sledding performs a slide with less friction.";});
    new(clothingBase, {Id="ammopouch"; Name="Ammo Pouch"; Icon="rbxassetid://122023406947488"; Usable="Use"; Tags={"Utility Wear"}; Description="A pouch to contain extra ammo refills for your weapons. Refill charges can be restored in the shop."; });
    new(clothingBase, {Id="skateboard"; Name="Skateboard"; Icon="rbxassetid://83138700799703"; Tags={"Utility Wear"}; Description="Time to get smooving.\n\n<b>[Passive] Skateboarding:</b>Replaces sprinting with mounting skateboarding, crouch to dismount."; Sources={"Obtained from Warehouse for completing 10 missions";};});
    

    local storageBase = {
        Type = modItemsLibrary.Types.Clothing;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Storage"};
        Usable = "Open";
        Description = "Portable storage with 15 max slots. Deleting this item will not lose your items. Right-click to open storage and to upgrade.";
        SlotColor = Color3.fromRGB(73, 75, 50);
    }

    new(storageBase, {Id="dufflebag"; Name="Duffle Bag"; StoragePresetId="dufflebag"; Icon="rbxassetid://8827967921";});
    new(storageBase, {Id="survivorsbackpack"; Name="Survivor's Backpack"; StoragePresetId="dufflebag"; Icon="rbxassetid://8948320931";});

    --MARK: CRATES
    --==========================================================[[ CRATES ]]==========================================================--
    local crateBase = {
        Type = modItemsLibrary.Types.Structure;
        Tradable = modItemsLibrary.Tradable.Tradable;
        TradingTax = 20;
        Stackable = 10;
        Description = "Open it to see what you got from the crate.";
        Tags = {"Crate"};
        OnAdd = function(data)
            local gameModeData = data.GameMode;
            if gameModeData then
                data.Name = (gameModeData.HardPrefix and `<font color="rgb(136, 105, 191)">{gameModeData.HardPrefix}</font>`.." " or "")..gameModeData.Stage.." "..(gameModeData.CrateSynonym or "Crate");
                data.Description = `Open it to see what you got from {gameModeData.Mode}: {gameModeData.Stage}.`
            end
        end;
    };

    new(crateBase, {Id="factorycrate"; Icon="rbxassetid://14312691944"; GameMode={Mode="Raid"; Stage="Factory"}});
    new(crateBase, {Id="officecrate"; Icon="rbxassetid://14312329063"; GameMode={Mode="Raid"; Stage="Office"}});
    new(crateBase, {Id="sectorfcrate"; Icon="rbxassetid://4818954646"; GameMode={Mode="Survival"; Stage="Sector F"}});
    new(crateBase, {Id="ucsectorfcrate"; Icon="rbxassetid://4873382562"; GameMode={Mode="Survival"; Stage="Sector F"; HardPrefix="Unclassified"}});
    new(crateBase, {Id="tombschest"; Icon="rbxassetid://5520269296"; GameMode={Mode="Raid"; Stage="Tombs"}});
    new(crateBase, {Id="banditcrate"; Icon="rbxassetid://5766579781"; GameMode={Mode="Raid"; Stage="BanditOutpost"}});
    new(crateBase, {Id="hbanditcrate"; Icon="rbxassetid://7050600251"; GameMode={Mode="Raid"; Stage="BanditOutpost"; HardPrefix="Murderous"}});
    new(crateBase, {Id="prisoncrate"; Icon="rbxassetid://6254312214"; GameMode={Mode="Survival"; Stage="Prison"}});
    new(crateBase, {Id="nprisoncrate"; Icon="rbxassetid://6254312507"; GameMode={Mode="Survival"; Stage="Prison"; HardPrefix="Notorious"}});
    new(crateBase, {Id="railwayscrate"; Icon="rbxassetid://6503604137"; GameMode={Mode="Raid"; Stage="Railways"}});
    new(crateBase, {Id="sectordcrate"; Icon="rbxassetid://7180738901"; GameMode={Mode="Survival"; Stage="Sector D"}});
    new(crateBase, {Id="ucsectordcrate"; Icon="rbxassetid://7180739567"; GameMode={Mode="Survival"; Stage="Sector D"; HardPrefix="Unclassified"}});
    new(crateBase, {Id="genesiscrate"; Icon="rbxassetid://7432376696"; GameMode={Mode="Coop"; Stage="Genesis"}});
    new(crateBase, {Id="ggenesiscrate"; Icon="rbxassetid://16791016380"; GameMode={Mode="Coop"; Stage="Genesis"; HardPrefix="Golden";}});
    new(crateBase, {Id="sunkenchest"; Icon="rbxassetid://10971583849"; GameMode={Mode="Coop"; Stage="SunkenShip"; CrateSynonym="Chest";}});
    new(crateBase, {Id="abandonedbunkercrate"; Icon="rbxassetid://13495111655"; GameMode={Mode="Raid"; Stage="Abandoned Bunker"}});
    new(crateBase, {Id="mangrovecrate"; Icon="rbxassetid://89583678864591"; GameMode={Mode="Survival"; Stage="Swamplands"}});
    new(crateBase, {Id="dmangrovecrate"; Icon="rbxassetid://71675901045992"; GameMode={Mode="Survival"; Stage="Swamplands"; HardPrefix="Deadly"}});
    new(crateBase, {Id="northstarcrate"; Icon="rbxassetid://82042790727715"; GameMode={Mode="Raid"; Stage="North Star Embassy"}});

    -- Corrupted
    local corruptedCrateBase = table.clone(crateBase);
    corruptedCrateBase.Stackable = false;
    corruptedCrateBase.TradingTax = 100;
    corruptedCrateBase.OnAdd = function(data)
        local gameModeData = data.GameMode;
        if gameModeData then
            data.Name = (gameModeData.HardPrefix and `<font color='#ff3c3c'>{gameModeData.HardPrefix}</font>`.." " or "")..gameModeData.Stage.." "..(gameModeData.CrateSynonym or "Crate");
            data.Description = "Open it to see what you got from <b><font color='#ff3c3c'>Corrupted</font> "..gameModeData.Mode..": "..gameModeData.Stage.."</b>."
        end
    end;
    new(corruptedCrateBase, {Id="corruptedsectorfcrate"; Icon="rbxassetid://117966024050544"; GameMode={Mode="Survival"; Stage="Sector F"; HardPrefix="Corrupted"}});
    new(corruptedCrateBase, {Id="corruptedprisoncrate"; Icon="rbxassetid://113661509633295"; GameMode={Mode="Survival"; Stage="Prison"; HardPrefix="Corrupted"}});
    new(corruptedCrateBase, {Id="corruptedsectordcrate"; Icon="rbxassetid://127485210608206"; GameMode={Mode="Survival"; Stage="Sector D"; HardPrefix="Corrupted"}});
    new(corruptedCrateBase, {Id="corruptedmangrovecrate"; Icon="rbxassetid://100179290715472"; GameMode={Mode="Survival"; Stage="Swamplands"; HardPrefix="Corrupted"}});

        
    -- Misc;
    new(crateBase, {Id="communitycrate"; Name="Community Crate: Alpha"; Icon="rbxassetid://13967718753"; Description="Obtained from community made maps, check gold shop for maps. Open and see what you get!";});
    new(crateBase, {Id="communitycrate2"; Name="Community Crate: Beta"; Icon="rbxassetid://13967726501"; Description="Obtained from community made maps, check gold shop for maps. Open and see what you get!";});


    --MARK: RESOURCE PACKAGES
    --==========================================================[[ RESOURCE PACKAGES ]]==========================================================--
    local resourcePackageBase = {
        Type = modItemsLibrary.Types.Structure;
        Tradable = modItemsLibrary.Tradable.Tradable;
        TradingTax = 20;
        Stackable = 2;
        Description = "Open it to retrieve a stack of resource.";
        Tags = {"ResourcePackage"; "Crate";};
        OnAdd = function(data)
            local resourceItemId = data.ResourceItemId;
            local itemLib = modItemsLibrary:Find(resourceItemId);
            
            if itemLib then
                local stackable = tonumber(itemLib.Stackable) or 1;
                
                data.Name = itemLib.Name .." Package";
                data.Description = "Open it to retrieve <b>".. stackable .." ".. itemLib.Name .."</b>.";
            end
        end;
    };
    new(resourcePackageBase, {Id="metalpackage"; Icon="rbxassetid://11809270023"; ResourceItemId="metal";});
    new(resourcePackageBase, {Id="glasspackage"; Icon="rbxassetid://11809444229"; ResourceItemId="glass";});
    new(resourcePackageBase, {Id="woodpackage"; Icon="rbxassetid://11809443142"; ResourceItemId="wood";});
    new(resourcePackageBase, {Id="clothpackage"; Icon="rbxassetid://11809442095"; ResourceItemId="cloth";});


    --MARK: COMMODITY
    --=========================================================[[ COMMODITY ]]==========================================================--
    local commodityBase = {
        Type = modItemsLibrary.Types.Commodity;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 10;
    };

    new(commodityBase, {Id="fotlcardgame"; Name="Fall of the Living: Card Game"; Tags={"Tool";}; Icon="rbxassetid://10862651147"; Equippable=true; Stackable=false; Tradable=modItemsLibrary.Tradable.PremiumOnly; Description="Card game called Fall of the Living.. Play safe by not bluffing or take risks and bluff to gain an advantage.\n\n<b>Actions:</b>\nScavenging might yield 0-2 resources.\nAttacking with 10 resources is unblockable. \n\n<b>Card:</b>\n<font color='#8c5252'>Rouge</font>: Attack using 4 resources\n<font color='#78476f'>Rat</font>: Scavenge 3 resources\n<font color='#634335'>Bear</font>: Raid others for 2 resources\n<font color='#31564c'>Rabbit</font>: Pick 2 random card and switch cards\n<font color='#52622a'>Zombie</font>: Blocks rouge attacks.\n\nPlayers starts with 2 cards, if they have a card, they can perform the card's action legitimately. If they don't have the card, they can bluff their actions.";});
    new(commodityBase, {Id="purplelemon"; Name="Purple Lemon"; Icon="rbxassetid://7188572954"; Stackable=3; Tradable=modItemsLibrary.Tradable.PremiumOnly; Description="Purple colored lemons..?";});
    new(commodityBase, {Id="gps"; Name="GPS"; Tags={"Tool";}; Icon="rbxassetid://5932231243"; Stackable=false; Usable="Use"; Equippable=true; Description="The item to get you home. Global Positioning System. Used to guide and fast travel to different locations by paying R.A.T. members. Press [E] to select a location.";});
    new(commodityBase, {Id="wateringcan"; Name="Watering Can"; BaseValues={Water=100}; Tags={"Tool";}; Icon="rbxassetid://5191385023"; Stackable=false; Equippable=true; Description="Used for watering plants.";});
    new(commodityBase, {Id="rcetablet"; Name="RCE Tablet"; Tags={"Tool";}; Icon="rbxassetid://14405843549"; Stackable=false; Equippable=true; Tradable=modItemsLibrary.Tradable.PremiumOnly; Description="Revive Command Executor tablet, a portable computer that has built in capabilities to hack other devices.";});
    new(commodityBase, {Id="lantern"; Name="Lantern"; Icon="rbxassetid://3681206568"; Stackable=false; Equippable=true; Description="It is used to light up the dark.";});
    new(commodityBase, {Id="walkietalkie"; Name="Walkie Talkie"; Icon="rbxassetid://4578978755"; Stackable=false; Equippable=true; Description="Long distance communication.";});
    new(commodityBase, {Id="spotlight"; Name="Spotlight"; Icon="rbxassetid://4578977602"; Stackable=false; Equippable=true; Description="A strong beam of light useful for spoting in the dark.";});
    new(commodityBase, {Id="musicbox"; Name="Music Box"; Icon="rbxassetid://4706460063"; Stackable=false; Equippable=true; Description="Something to help with sanity.";});
    new(commodityBase, {Id="binoculars"; Name="Binoculars"; Tags={"Tool";}; Icon="rbxassetid://4730982114"; Stackable=false; Equippable=true; Description="Essential for spotting long range objects.";});
    new(commodityBase, {Id="boombox"; Name="Boombox"; Tags={"Tool";}; Icon="rbxassetid://4997111675"; Stackable=false; Equippable=true; BaseValues={Power=100}; Description="Used to annoy your neighbors. Press [E] to add custom tracks.";});
    
    --MARK: MANUFACTURING
    new(commodityBase, {Id="charger"; Name="Charger"; Icon="rbxassetid://131629225855443"; Description="<b>Tier 3 Commodity</b>\nIt is useful for charging electrical devices.";});
    new(commodityBase, {Id="portablestove"; Name="Portable Stove"; Icon="rbxassetid://123389561214760"; Stackable=false; Equippable=true; Description="<b>Tier 3 Commodity</b>\nIt is useful for cooking outdoors.";});
    new(commodityBase, {Id="handgenerator"; Name="Hand Crank Generator"; Icon="rbxassetid://72027025737751"; Description="<b>Tier 3 Commodity</b>\nYou can generate electricity using this by kinetic motion. Crank that.. generator.";});
    new(commodityBase, {Id="solarconcentrator"; Name="Solar Concentrator"; Icon="rbxassetid://72709422273931"; Description="<b>Tier 3 Commodity</b>\nA dish that concentrates sun light into a point.";});
    new(commodityBase, {Id="fermentationvat"; Name="Fermentation Vat"; Icon="rbxassetid://140360171734937"; Description="<b>Tier 3 Commodity</b>\nA vat for fermentation.";});
    new(commodityBase, {Id="hydroponiccapsule"; Name="Hydroponic Capsule"; Icon="rbxassetid://106591639695833"; Description="<b>Tier 3 Commodity</b>\nHydroponic capsule useful for farming without soil.";});
    new(commodityBase, {Id="pulleymechanics"; Name="Pulley Mechanics"; Icon="rbxassetid://79582560675154"; Description="<b>Tier 3 Commodity</b>\nA mechanic to leverage physics to excert calculated push and pull forces.";});
    
    new(commodityBase, {Id="biocharkiln"; Name="Biochar Kiln"; Icon="rbxassetid://83584229658080"; Description="<b>Tier 4 Commodity</b>\nA system that turns organic waste into biochar, a charcoal alternative, by heating it in high heat.";});
    new(commodityBase, {Id="bicyclepoweredgenerator"; Name="Bicycle Powered Generator"; Icon="rbxassetid://123653056685971"; Description="<b>Tier 4 Commodity</b>\nGenerates electricity by peddling..";});
    new(commodityBase, {Id="solarwaterstill"; Name="Solar Water Still"; Icon="rbxassetid://137792789461517"; Description="<b>Tier 4 Commodity</b>\nA water purifier that uses the sun's energy to evaporate dirty water into clean water.";});
    new(commodityBase, {Id="floodlights"; Name="Flood Lights"; Icon="rbxassetid://99988201302336"; Description="<b>Tier 4 Commodity</b>\nA powerful spot light for emergencies.";});

    --MARK: STRUCTURE
    --=========================================================[[ STRUCTURE ]]==========================================================--
    local structureBase = {
        Type = modItemsLibrary.Types.Structure;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 4;
        Tags = {"Deployable";};
    };

    new(structureBase, {Id="metalbarricade"; Name="Metal Barricade"; Icon="rbxassetid://4379884129"; Description="Placable metal barricades.";});
    new(structureBase, {Id="scarecrow"; Name="Scarecrow"; Icon="rbxassetid://4493547734"; Description="Place-able scarecrows that baits the zombies with in a 64 unit radius. Not realistic enough to fool bosses though.";});
    new(structureBase, {Id="gastankied"; Name="Gas Tank IED"; Icon="rbxassetid://4494205256"; Description="A Improvised Explosive Device made with circuit boards, wires and some gas tanks. Does 24% Max Health (Max 100k damage) as damage and has an explosion stun of 10s.";});
    new(structureBase, {Id="barbedwooden"; Name="Barbed Wooden Fence"; Icon="rbxassetid://5803776520"; Description="Placable barbed wooden fence that does 1% damage per second to enemies and slows them to 4 units/s when touched.";});
    new(structureBase, {Id="snowman"; Name="Snowman"; Icon="rbxassetid://6122031351"; Description="Place-able snowman that baits the zombies with in a 64 unit radius. Not realistic enough to fool bosses though.";});
    new(structureBase, {Id="ticksnaretrap"; Name="Tick Snare Trap"; Icon="rbxassetid://16334398743"; Description="A snare trap that leashes a Tick that runs over it. It can leash up to 5 Ticks before it is used up.";});
    new(structureBase, {Id="barbedmetal"; Name="Barbed Metal Fence"; Icon="rbxassetid://16521233112"; Description="Placable barbed metal fence that does 1% damage per second to enemies and slows them to 2 units/s when touched.";});


    --MARK: MEDICAL
    --==========================================================[[ MEDICAL ]]==========================================================--
    local medicalBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 3;
        Tags = {"Heal";};
    };

    new(medicalBase, {Id="medkit"; Name="Medkit"; Icon="rbxassetid://109464224050637"; Stackable=5; Description="Heals you for 35 health.";});
    new(medicalBase, {Id="largemedkit"; Name="Large Medkit"; Icon="rbxassetid://508762791"; Description="Heals you for 50 health.";});
    new(medicalBase, {Id="advmedkit"; Name="Advance Medkit"; Icon="rbxassetid://5008764919"; Description="Heals you for 75 health.";});


    --MARK: TOOLS
    --==========================================================[[ TOOLS ]]==========================================================--
    local toolBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
    }

    new(toolBase, {Id="generic"; Name="Generic"; Icon=shared.Const.PlaceholderIcon; Tags={"Unobtainable"}; Description="A generic tool for custom purposes.";});
    
    new(toolBase, {Id="carryitem"; Name="CarryItem"; Icon=shared.Const.PlaceholderIcon; Tags={"Unobtainable"}; Description="A generic tool for carryable items.";});

    new(toolBase, {Id="fireworks"; Name="Fireworks"; Icon="rbxassetid://6235855080"; Stackable=5; Description="Fireworks lighting up the skies for the new year!";});
    new(toolBase, {Id="matchbox"; Name="Matchbox"; Icon="rbxassetid://6269033605"; Stackable=10; Description="Can be used to ignite up flammable liquids or fuses.";});
    new(toolBase, {Id="jerrycan"; Name="Jerrycan"; Icon="rbxassetid://5886813198"; BaseValues={Fuel=100}; Description="Steel-pressed container that holds highly flammable fuel. Ignited fuel will deal 1% of max health as damage (Min: 10).";});
    new(toolBase, {Id="entityleash"; Name="Entity Leash"; Icon="rbxassetid://6984027457"; Description="Used to leash an entity. It hooks on to a target and lock it's limbs with electrical signals.";});
    new(toolBase, {Id="ladder"; Name="Ladder"; Icon="rbxassetid://8423066485"; Description="Handy portable ladder.";});
    new(toolBase, {Id="lasso"; Name="Lasso"; Icon="rbxassetid://4988081716"; Description="\"Y'all need to start running!\" - Hector Shot";});
    new(toolBase, {Id="poster"; Name="Poster"; Icon="rbxassetid://9242720986"; Description="A poster to post decals in the world.";});
    new(toolBase, {Id="envelope"; Name="Envelope"; Icon="rbxassetid://9650288008"; Tags={"Unobtainable"}; Description="A envelope.";});
    new(toolBase, {Id="ammobox"; Name="Ammobox"; Icon="rbxassetid://12513100692"; Description="A box of ammo, can be placed down to refill ammo.";})

    new(toolBase, {Id="wantedposter"; Name="Wanted Poster"; Icon="rbxassetid://12804897977"; Description="A poster for when you are looking for someone specific. This item can be given to Patrick to guarantee the next survivor in \"Another Survivor\".";
        OnInstantiate=function(storageItem)
            local values = storageItem.Values;
            if values.WantedNpc then return end;

            local rewardsList = modRewardsLibrary:Find("safehomeNpcs");
            local rewards = modDropRateCalculator.RollDrop(rewardsList);
            
            values.WantedNpc = rewards[1].Name;
        end;
    });

    new(toolBase, {Id="newspaper"; Name="Newspaper"; Icon="rbxassetid://13067267435"; Description="Wrighton Dale Daily, the newspaper.";});
    new(toolBase, {Id="blacklightstick"; Name="Blacklight Stick"; Icon="rbxassetid://13629470305"; Description="Reveals forbidden messages.";});
    new(toolBase, {Id="engineersplanner"; Name="Engineer's Planner"; Icon="rbxassetid://8894342011"; Description="Used to quickly build structures. Unlock structure plans with their respective blueprints to place plans. Interact with the plans to build with the required resources.";});


    --MARK: FOOD
    --==========================================================[[ FOOD ]]==========================================================--
    local foodBase = {
        Type = modItemsLibrary.Types.Food;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 10;
    }

    new(foodBase, {Id="cannedbeans"; Name="Canned Beans"; Icon="rbxassetid://4466508636"; Description="Gives you 2 health per second for 30 seconds.";});
    new(foodBase, {Id="bloxycola"; Name="Bloxy Cola"; Icon="rbxassetid://5094119246"; Description="Gives you a <b>Bloxy Rush</b> buff for 120 seconds. Increases sprint speed, melee stamina regen and reduce regen delay.";});
    new(foodBase, {Id="energydrink"; Name="Xp Energy Drink"; Icon="rbxassetid://5627435285"; TradingTax=20; NonPremiumTax=80; Tradable=modItemsLibrary.Tradable.PremiumOnly; Description="Enaaargy! The energy drink to double your experience gain for the next hour.";});
    new(foodBase, {Id="chocobar"; Name="Chocolate Bar"; Icon="rbxassetid://5795159539"; Description="Edible happiness.";});
    new(foodBase, {Id="gumball"; Name="Gumball"; Icon="rbxassetid://6122669744"; Description="Chewy Gumball from the gumball machine. Gives you a random buff.";});
    new(foodBase, {Id="cannedfish"; Name="Canned Sardines"; Icon="rbxassetid://6961233944"; Description="Gives you 30% debuff resistance for 60 seconds.";});
    new(foodBase, {Id="annihilationsoda"; Name="Annihilation Soda"; Icon="rbxassetid://10368377851"; Description="Gives you an additional 10% crit chance for 2 minutes, even for weapons without crit chance. Crit multiplier for weapons without crit is x1.5 damage.";});
    new(foodBase, {Id="perkscupcake"; Name="Perks Cupcake"; Icon="rbxassetid://12806349482"; Tags={"Unobtainable";}; Description="Gives you 1000 perks.";});
    new(foodBase, {Id="sandwich"; Name="Sandwich"; Icon="rbxassetid://14880936365"; Description="Gives you 7.5 health per second for 10 seconds.";});
    new(foodBase, {Id="ziphoningserum"; Name="Ziphoning Serum"; Icon="rbxassetid://17816751372"; NonPremiumTax = 10; Description="Cleanse cleansable debuffs and gives you the Ziphoning buff for <b>3 minutes</b>.\nThe Ziphoning buff gives you <b>+1 hp/s</b> <i>(Increasable by Nekrosis Amplifier)</i> consumed from the ziphon health pool, the ziphon health pool only fills up when you do damage to enemies.";});
    new(foodBase, {Id="juggernog"; Name="Juggernog"; Icon="rbxassetid://118774277308416"; Description="Gives you an additional 100 max health for 10 minutes.";});
        

    --MARK: MISSION
    --==========================================================[[ MISSION ]]==========================================================--
    local missionBase = {
        Type = modItemsLibrary.Types.Mission;
        CanBeRenamed=false;
    };

    new(missionBase, {Id="oddbluebook"; Name="Odd-looking Blue Book"; MissionIds={3}; Icon="rbxassetid://289066042"; Description="An odd looking blue book, I wonder what's it about."; Sources={"Obtained in <b>Mission: Stephanie's Book</b>";};  });
    new(missionBase, {Id="zombiearm"; Name="Zombie Arm"; MissionIds={4}; Icon="rbxassetid://2751766625"; Description="Dr. Deniski needs it."; Sources={"Obtained in <b>Mission: Lend A Hand</b> when killing zombies";};  });
    new(missionBase, {Id="antibiotics"; Name="Antibiotics"; MissionIds={10}; Icon="rbxassetid://1551829670"; Description="Jefferson needs it."; Sources={"Obtained from a secret mission";};  });
    new(missionBase, {Id="sewerskey1"; Name="Sewers Maintenance Key"; MissionIds={22}; Icon="rbxassetid://4366400646"; Description="Maintenance key used to unlock the maintenance room in the sewers."; Sources={"Obtained from <b>Carlson in Mission: The Backup Plan</b>";};  });
    new(missionBase, {Id="cultistnote1"; Name="Cultist Note"; MissionIds={40}; Icon="rbxassetid://5538983878"; Description="\"A hireling of the venator has stolen the mask. They do not have any clue what they are messing with. Eradicate and retrieve the mask immediately before they unleash hellfire upon everyone.\" ~S.F."; Sources={"Obtained in <b>Mission: Vindictive Treasure</b>";};  });
    new(missionBase, {Id="researchpapers"; Name="Research Papers"; MissionIds={62}; Icon="rbxassetid://11617421144"; Description="\"BioX Nekrosis Osmosis Research Paper\", by Eugene Baileys, Sven Førre, Joseph Mahma"; Sources={"Obtained in <b>Mission: Rats Recruitment</b>";};  });
    new(missionBase, {Id="highvaluepackage"; Name="High Value Package"; MissionIds={71}; Icon="rbxassetid://14889119970"; Description="A package container of high value."; });
    new(missionBase, {Id="bloodsample"; Equippable=true; MissionIds={75}; StorageIncludeList={"Inventory"}; Name="Blood Sample"; Icon="rbxassetid://15845539438"; Description="Test tubes containing blood samples."; });
    new(missionBase, {Id="samplereport"; Name="Sample Report"; MissionIds={75}; StorageIncludeList={"Inventory"}; Icon="rbxassetid://15904123699"; Description="Sample's unintelligible result report."; });
    new(missionBase, {Id="blueprintpiece"; Name="Blueprint Piece"; MissionIds={77}; StorageIncludeList={"Inventory"}; Icon="rbxassetid://16537824817"; Description="A piece of torn up blueprint."; });


    --MARK: USABLE
    --==========================================================[[ USABLE ]]==========================================================--
    local customizationPack = {
        Type = modItemsLibrary.Types.Usable;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 10;
        OnAdd = function(data)
            local packData = data.UnlockPack;
            if packData then
                data.Name = (packData.Id.. " " ..packData.Type.." Pack");
                data.Description = "Unlocks the "..packData.Id.." "..packData.Type.." Pack.";
            end
        end;
    };

    new(customizationPack, {Id="colorlively"; Icon="rbxassetid://4788857933"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="Lively";};});
    new(customizationPack, {Id="colorarctic"; Icon="rbxassetid://5065235473"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="Arctic";};});
    new(customizationPack, {Id="colorhellsfire"; Icon="rbxassetid://5180692180"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="Hellsfire";};});
    new(customizationPack, {Id="colorturquoiseshades"; Icon="rbxassetid://12163679259"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="TurquoiseShades";};});
    new(customizationPack, {Id="colorsunset"; Icon="rbxassetid://12163681091"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="Sunset";};});
    new(customizationPack, {Id="colorabyss"; Icon="rbxassetid://18529603001"; Tags={"Color Pack"}; UnlockPack={Type="ColorPacks"; Id="Abyss";};});

    new(customizationPack, {Id="skinstreetart"; Icon="rbxassetid://4788857679"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="StreetArt";};});
    new(customizationPack, {Id="skinwireframe"; Icon="rbxassetid://5065159425"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Wireframe";};});
    new(customizationPack, {Id="skinwraps"; Icon="rbxassetid://5065159623"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Wraps";};});
    new(customizationPack, {Id="skinscaleplating"; Icon="rbxassetid://5180744566"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="ScalePlating";};});
    new(customizationPack, {Id="skincarbonfiber"; Icon="rbxassetid://5635664589"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="CarbonFiber";};});
    new(customizationPack, {Id="skinhexatiles"; Icon="rbxassetid://6534859112"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Hexatiles";};});
    new(customizationPack, {Id="skinoffline"; Icon="rbxassetid://7866873305"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Offline";};});
    new(customizationPack, {Id="skinice"; Icon="rbxassetid://8532443079"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Ice";};});
    new(customizationPack, {Id="skinwindtrails"; Icon="rbxassetid://14250975612"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Windtrails";};});
    new(customizationPack, {Id="skinfancy"; Icon="rbxassetid://17281999442"; Tags={"Skin Pack"}; UnlockPack={Type="SkinsPacks"; Id="Fancy";};});
    new(customizationPack, {Id="skinstuds"; Icon="rbxassetid://77832781029970"; Tags={"Skin Pack";}; UnlockPack={Type="SkinsPacks"; Id="Studs";};});
    new(customizationPack, {Id="skinpresents"; Icon="rbxassetid://136781124296784"; Tags={"Skin Pack";}; UnlockPack={Type="SkinsPacks"; Id="Presents";};});

    
    local usableBase = {
        Type = modItemsLibrary.Types.Usable;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 5;
    }
    new(usableBase, {Id="tomeoftweaks"; Name="Tome Of Tweaks"; Icon="rbxassetid://6122866034"; TradingTax=20; Tags={"Misc Usable"}; Description="10 Tips and tricks to tweak your weapon. Consuming this will grant you 10 tweak points.";});
    new(usableBase, {Id="mpbook"; Name="Latest Grinding Guide Publication"; Icon="rbxassetid://17419949268"; Tradable=modItemsLibrary.Tradable.Nontradable; Tags={"Misc Usable"};
        Stackable = false;
        DestroyOnExpire=true;
        OnAdd = function(data)
            local battlepassLib = modBattlePassLibrary:Find(modBattlePassLibrary:GetCurActive());
            if battlepassLib then
                data.Description = `Levels up your <b>{modRichFormatter.ColorRobuxText("Event Pass: "..battlepassLib.Title)}</b> by 1 level.\n\nOpen your missions menu to see your event pass progress.\n\nThis item expires 24 hours after receiving.`;
            end
        end;
        OnInstantiate=function(storageItem)
            local itemValues = storageItem.Values;
            if itemValues.Expire then return end;
            itemValues.Expire = (math.ceil(workspace:GetServerTimeNow()) + shared.Const.OneDaySecs);
            itemValues.ExpireLength = shared.Const.OneDaySecs;
        end;
        Sources={"Obtained during a Event Pass by general gameplay.";};
    });
    new(usableBase, {
        Id="colorcustom";
        Name="Custom Color";
        Icon="rbxassetid://17252137439";
        TradingTax=20;
        Tags={"Misc Usable"};
        Description="Unlock this specific color for appearance customization.";
        StackMatch={"Color"};
        OverlayIcons={
            {Icon="rbxassetid://17252370736";}
        };
        OnInstantiate=function(storageItem)
            local itemValues = storageItem.Values;
            if itemValues.Color then return end;
            itemValues.Color = modColorPicker.getRandom():ToHex();
        end;
    });

    local unlockPapers = {
        Type = modItemsLibrary.Types.Usable;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = false;
        OnAdd = function(data)
            local unlockData = data.UnlockData;
            if unlockData then
                data.Name = unlockData.Name.." Unlock Papers";
                data.Description = "Unlocks the ".. unlockData.Name .." ".. unlockData.Type;
            end
        end;
        TradingTax=100;
        Tags={"Unlock Papers"};
    };

    new(unlockPapers, {Id="survivorsoutpostunlockpapers"; UnlockData={Id="survivorsoutpost"; Name="Survivor's Outpost"; Type="Safehome"}; Icon="rbxassetid://13898510717";});
    new(unlockPapers, {Id="slaughterwoodsunlockpapers"; UnlockData={Id="slaughterwoods"; Name="Slaughter Woods"; Type="Safehome"}; Icon="rbxassetid://14992038475"; Tags={"Slaughterfest"};});
    new(unlockPapers, {Id="bunkerunlockpapers"; UnlockData={Id="bunker"; Name="Bunker"; Type="Safehome"}; Icon="rbxassetid://15565813997";});


    local offerings = {
        Type = modItemsLibrary.Types.Usable;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = false;
        TradingTax = 20;
        Tags = {"Offerings"};
        SigilType = "Greek";
        Description = "Use this to get special skins for FREE or a calibrated gold offer. This offering will be not tradable and expires in 3 days after use.";
        Sources = {"Obtained as a random drop from doing anything. Drop cooldown depends on account statistics.";};
    };
    new(offerings, {
        Id = "crimsonofferings";
        Name = "Crimson Offerings";
        Icon = "rbxassetid://108694283982293";
        FrameColor = Color3.fromRGB(128, 0, 0);
    });
    new(offerings, {
        Id = "azureofferings";
        Name = "Azure Offerings";
        Icon = "rbxassetid://105154948178907";
        FrameColor = Color3.fromRGB(0, 0, 128);
    });
    new(offerings, {
        Id = "sageofferings";
        Name = "Sage Offerings";
        Icon = "rbxassetid://74098791602041";
        FrameColor = Color3.fromRGB(0, 128, 0);
    });

    --MARK: CRAFTING COMPONENTS
    --==========================================================[[ CRAFTING COMPONENTS ]]==========================================================--
    local weaponCompBase = {
        Type = modItemsLibrary.Types.Component;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Stackable = 10;
        TradingTax = 50;
        OnAdd = function(data)
            local craftFor = data.CraftFor;
            if craftFor then
                local itemLib = modItemsLibrary:Find(craftFor);
                data.Icon = itemLib.Icon;

                local prefix = data.Prefix and data.Prefix:gsub("%d", "");
                local subPrefix = data.Prefix and data.Prefix:gsub("%D", "");
                data.Name = (prefix and `<font color='#ff3c3c'>{prefix}</font> ` or ``)
                         ..`{itemLib.Name} Parts{subPrefix and #subPrefix > 0 and ` #{subPrefix}` or ``}`;
                data.Description = `Parts used to create the {itemLib.Name} and mods.`;
            end

            local idIndex = data.Id:sub(#data.Id, #data.Id);
            if tonumber(idIndex) and data.Prefix then
                local pf = data.Prefix:gsub("[^A-Z0-9]", "");
                data.OverlayIcons = {
                    {Text=`<font color='#ff9b9b'>#{pf}</font>`};
                };
            end
        end;
    }

    new(weaponCompBase, {Id="basicgunpart"; Name="Basic Gun Component"; Icon="rbxassetid://78720218939428"; Description="Used to build Basic tier guns.";});
    new(weaponCompBase, {Id="primegunpart"; Name="Prime Gun Component"; Icon="rbxassetid://80129884654446"; Description="Used to build Prime tier guns.";});
    new(weaponCompBase, {Id="advgunpart"; Name="Advance Gun Component"; Icon="rbxassetid://115196698769867"; Description="Used to build Advance tier guns.";});
    new(weaponCompBase, {Id="elitegunpart"; Name="Elite Gun Component"; Icon="rbxassetid://138952688056052"; Description="Used to build Elite tier guns.";});

    new(weaponCompBase, {Id="tacticalbowparts"; CraftFor="tacticalbow";});
    new(weaponCompBase, {Id="at4parts"; CraftFor="at4";});
    new(weaponCompBase, {Id="sr308parts"; CraftFor="sr308";});
    new(weaponCompBase, {Id="vectorxparts"; CraftFor="vectorx";});
    new(weaponCompBase, {Id="rusty48parts"; CraftFor="rusty48";});
    new(weaponCompBase, {Id="arelshiftcrossparts"; CraftFor="arelshiftcross"; Sources={"Obtained within <b>Abandoned Bunker</b>.";}; });
    new(weaponCompBase, {Id="deagleparts"; CraftFor="deagle"; Sources={"Obtained from <b>Board Missions</b>.";};});

    new(weaponCompBase, {Id="dualuziparts1"; Prefix=`Swamplands1`; CraftFor="dualuzi";});
    new(weaponCompBase, {Id="dualuziparts2"; Prefix=`Sector D`; CraftFor="dualuzi";});
    new(weaponCompBase, {Id="dualuziparts3"; Prefix=`Swamplands2`; CraftFor="dualuzi";});

    new(weaponCompBase, {Id="rechamber1216parts1"; Prefix=`Sector F`; CraftFor="rechamber1216";});
    new(weaponCompBase, {Id="rechamber1216parts2"; Prefix=`Prison`; CraftFor="rechamber1216";});
    new(weaponCompBase, {Id="rechamber1216parts3"; Prefix=`Sector D`; CraftFor="rechamber1216";});

    new(weaponCompBase, {Id="grandgarandparts1"; Prefix=`Sector F`; CraftFor="grandgarand";});
    new(weaponCompBase, {Id="grandgarandparts2"; Prefix=`Prison`; CraftFor="grandgarand";});
    new(weaponCompBase, {Id="grandgarandparts3"; Prefix=`Sector D`; CraftFor="grandgarand";});



    --=========================================================[[ AMMO ]]==========================================================--
    local ammoBase = {
        Type = modItemsLibrary.Types.Ammo;
        Tradable = modItemsLibrary.Tradable.Tradable;
    }
    new(ammoBase, {Id="lightammo"; Name="Light Ammo"; Icon="rbxassetid://7242498697"; Stackable=64; Description="Ammunition for pistols, smgs and light weapons.";});
    new(ammoBase, {Id="heavyammo"; Name="Heavy Ammo"; Icon="rbxassetid://7242509621"; Stackable=64; Description="Ammunition for rifles, lmgs and heavy weapons.";});
    new(ammoBase, {Id="shotgunammo"; Name="Shotgun Ammo"; Icon="rbxassetid://7242511854"; Stackable=32; Description="Ammunition for shotguns.";});
    new(ammoBase, {Id="sniperammo"; Name="Sniper Ammo"; Icon="rbxassetid://7242517756"; Stackable=16; Description="Ammunition for sniper rifles.";});



    --==========================================================[[ MAPS ]]==========================================================--
    local mapBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Map"};
        OnAdd = function(data)
            local gameModeData = data.GameMode;
            if gameModeData then
                data.Name = (gameModeData.HardPrefix and gameModeData.HardPrefix.." " or "")..gameModeData.Stage.." Map";
                data.Description = "A map that leads to "..gameModeData.Mode..": "..gameModeData.Stage.."."
            end
        end;
    };

    new(mapBase, {Id="klawsmap"; Tradable=modItemsLibrary.Tradable.Nontradable; Name="Mr. Klaw's Workshop Map"; Icon="rbxassetid://8388817545"; GameMode={Mode="Coop"; Stage="KlawsWorkshop"}});
    new(mapBase, {Id="banditoutpostmap"; Tradable=modItemsLibrary.Tradable.Nontradable; Name="Bandit Outpost Map"; Icon="rbxassetid://10037182552"; GameMode={Mode="Raid"; Stage="BanditOutpost"}; Sources={"Obtained from <b>Patrick after mission: Double Cross</b>";}; });
    new(mapBase, {Id="communitywaysidemap"; Name="Community Way Side Map"; Icon="rbxassetid://10976330229"; GameMode={Mode="Survival"; Stage="CommunityWaySide"}; Sources={"Obtained from <b>Gold Shop</b>";};});
    new(mapBase, {Id="communityfissionbaymap"; Name="Community Fission Bay Map"; Icon="rbxassetid://12407594475"; GameMode={Mode="Survival"; Stage="CommunityFissionBay"}; Sources={"Obtained from <b>Gold Shop</b>";};});
    new(mapBase, {Id="communityrooftopmap"; Name="Community Rooftops Map"; Icon="rbxassetid://14247432855"; GameMode={Mode="Survival"; Stage="CommunityRooftops"}; Sources={"Obtained from <b>Gold Shop</b>";};});

    new(mapBase, {
        Id="abandonedbunkermap"; Name="Abandoned Bunker Map"; Icon="rbxassetid://16485911034"; GameMode={Mode="Raid"; Stage="Abandoned Bunker";};
        Tradable=modItemsLibrary.Tradable.PremiumOnly;
        NonPremiumTax = 1000;
        OnInstantiate=function(storageItem, itemData)
            local itemValues = storageItem.Values;
            if itemValues.Seed then return end;
            
            itemValues.Seed = math.random(1, 9999);
        end;
    });
    new(mapBase, {Id="swamplandsmap"; Name="Swamplands Map"; Icon="rbxassetid://124314469144006"; GameMode={Mode="Survival"; Stage="Swamplands"}; Tradable=modItemsLibrary.Tradable.PremiumOnly;});


    --==========================================================[[ INSTRUMENT ]]==========================================================--
    local instrumentBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Instrument"};
    };

    new(instrumentBase, {Id="flute"; Name="Flute"; Icon="rbxassetid://6134172781"; Description="A playable flute instrument similar to Carlos's. Can play premade tunes or with keyboard/touch buttons.";});
    new(instrumentBase, {Id="guitar"; Name="Guitar"; Type=modItemsLibrary.Types.Clothing; Equippable=true; Icon="rbxassetid://6297059208"; Description="A playable guitar instrument. Can play premade tunes or with keyboard/touch buttons.";});
    new(instrumentBase, {Id="keytar"; Name="Keytar"; Tags={"Melee"}; Icon="rbxassetid://15338385507"; Description="A playable keyboard guitar while also being a melee weapon, also known as keytar instrument. Can play premade tunes or with keyboard/touch buttons.";});



    --==========================================================[[ SKIN PERM ]]==========================================================--
    local patternPermBase = {
        Type = modItemsLibrary.Types.Usable;
        TypeIcon = "rbxassetid://12964393529";
        Stackable = 5;

        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Skin Perm"};
        OnAdd = function(data)
            data.PatPerm = true;
            data.Name = data.Name .." Skin";
            data.Description = "Right click to apply "..data.Name.." to a tool.";
        end;
        TradingTax=100;
    };



    --== Pattern Skin Perms
    new(patternPermBase, {Id="skinpolaris"; Name="Polaris"; Icon="rbxassetid://18467999802";});
    new(patternPermBase, {Id="skinaurora"; Name="Aurora"; Icon="rbxassetid://126211195830677";});
    

    local skinPermBase = {
        Type = modItemsLibrary.Types.Usable;
        TypeIcon = "rbxassetid://12964393529";
        Stackable = 5;

        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Skin Perm"};
        OnAdd = function(data)
            local skinPerm = data.SkinPerm;
            if skinPerm then
                local itemLib = modItemsLibrary:Find(data.TargetItemId);
                
                data.TargetName = itemLib.Name;
                data.Name = skinPerm.." ".. itemLib.Name .." Skin";
                data.Description = "Right click to apply "..skinPerm.." skin to one ".. itemLib.Name ..". You can always customize to another unlocked skin on that item.";
            end
        end;
        TradingTax=100;
    };

    -- MARK: Weapon Skin Perms
    new(skinPermBase, {Id="p250toygun"; Icon="rbxassetid://94431954099834"; SkinPerm="Toy Gun"; TargetItemId="p250"; });

    -- arelshiftcross
    new(skinPermBase, {Id="arelshiftcrossantique"; Icon="rbxassetid://13768313905"; SkinPerm="Antique"; TargetItemId="arelshiftcross"; });
    new(skinPermBase, {Id="arelshiftcrossgingerbread"; Icon="rbxassetid://85625473582729"; SkinPerm="Gingerbread"; TargetItemId="arelshiftcross"; });
    
    -- czevo3
    new(skinPermBase, {Id="czevo3asiimov"; Icon="rbxassetid://13810605651"; SkinPerm="Asiimov"; TargetItemId="czevo3"; });

    -- deagle
    new(skinPermBase, {Id="deaglecryogenics"; Icon="rbxassetid://17227806515"; SkinPerm="Cryogenics"; TargetItemId="deagle"; });

    -- desolatorheavy
    new(skinPermBase, {Id="desolatorheavytoygun"; Icon="rbxassetid://13787997600"; SkinPerm="Toy Gun"; TargetItemId="desolatorheavy"; });

    -- dualuzi
    new(skinPermBase, {Id="dualuzichevrons"; Icon="rbxassetid://136750752938445"; SkinPerm="Chevrons"; TargetItemId="dualuzi"; });

    -- flamethrower
    new(skinPermBase, {Id="flamethrowerblaze"; Icon="rbxassetid://17229367894"; SkinPerm="Blaze"; TargetItemId="flamethrower"; });

    -- grandgarand
    new(skinPermBase, {Id="grandgarandornaments"; Icon="rbxassetid://76137784853860"; SkinPerm="Ornaments"; TargetItemId="grandgarand"; });
    
    -- tacticalbow
    new(skinPermBase, {Id="tacticalbowneondeath"; Icon="rbxassetid://87806357651434"; SkinPerm="Neon Death"; TargetItemId="tacticalbow"; });

    -- rusty48
    new(skinPermBase, {Id="rusty48blaze"; Icon="rbxassetid://13822423304"; SkinPerm="Blaze"; TargetItemId="rusty48"; });

    -- sr308
    new(skinPermBase, {Id="sr308slaughterwoods"; Icon="rbxassetid://16570530303"; SkinPerm="Slaughter Woods"; TargetItemId="sr308"; });
    new(skinPermBase, {Id="sr308horde"; Icon="rbxassetid://16570534063"; SkinPerm="Horde"; TargetItemId="sr308"; });

    -- vectorx
    new(skinPermBase, {Id="vectorxpossession"; Icon="rbxassetid://15007719867"; SkinPerm="Possession"; TargetItemId="vectorx"; });

    
    --MARK: Clothing Skin Perms;
    -- armwraps
    new(skinPermBase, {Id="armwrapsrat"; Icon="rbxassetid://13021422822"; SkinPerm="R.A.T."; TargetItemId="armwraps"; });
    new(skinPermBase, {Id="armwrapsmissingtextures"; Icon="rbxassetid://13207932009"; SkinPerm="Missing Textures"; TargetItemId="armwraps"; });
    new(skinPermBase, {Id="armwrapscbsghosts"; Icon="rbxassetid://15016755235"; SkinPerm="Cute But Scary Ghosts"; TargetItemId="armwraps"; Tags={"Slaughterfest";}; });
        
    -- ammopouch
    new(skinPermBase, {Id="ammopouchnight"; Icon="rbxassetid://110108323033027"; SkinPerm="Night"; TargetItemId="ammopouch";});
    new(skinPermBase, {Id="ammopouchhexcamo"; Icon="rbxassetid://71912683610580"; SkinPerm="Hexcamo"; TargetItemId="ammopouch";});
    new(skinPermBase, {Id="ammopouchghastlyglow"; Icon="rbxassetid://107333942393771"; SkinPerm="Ghastly Glow"; TargetItemId="ammopouch";});
    new(skinPermBase, {Id="ammopouchaurora"; Icon="rbxassetid://131041907724493"; SkinPerm="Aurora"; TargetItemId="ammopouch";});

    -- apron
    new(skinPermBase, {Id="aproncarnage"; Icon="rbxassetid://97620098577599"; SkinPerm="Carnage"; TargetItemId="apron"; Tags={"Slaughterfest";}; });


    -- balaclava
    new(skinPermBase, {Id="balaclavasuits"; Icon="rbxassetid://15032728733"; SkinPerm="Suits"; TargetItemId="balaclava"; });
    new(skinPermBase, {Id="balaclavagingerbread"; Icon="rbxassetid://74015348436194"; SkinPerm="Gingerbread"; TargetItemId="balaclava"; });

    -- brownleatherbootsblack
    new(skinPermBase, {Id="brownleatherbootsblack"; Icon="rbxassetid://110623857537822"; SkinPerm="Black"; TargetItemId="brownleatherboots";});


    -- brownbelt
    new(skinPermBase, {Id="brownbeltwhite"; Icon="rbxassetid://13021951870"; SkinPerm="White"; TargetItemId="brownbelt"; });
    new(skinPermBase, {Id="brownbeltxmasorange"; Icon="rbxassetid://119905732158933"; SkinPerm="Xmas Orange"; TargetItemId="brownbelt"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="brownbeltxmaspink"; Icon="rbxassetid://97310653356411"; SkinPerm="Xmas Pink"; TargetItemId="brownbelt"; Tags={"Christmas"; "Frostivus";};});

    -- bunnymanhead
    new(skinPermBase, {Id="bunnymanheadbenefactor"; Icon="rbxassetid://6665870074"; SkinPerm="The Benefactor"; TargetItemId="bunnymanhead"; Tags={"Easter"}; Sources={"Obtained from <b>The Bunny Man in Mission: Easter Butchery 2</b>";};});


    -- clothbagmask
    new(skinPermBase, {Id="clothbagmasksuits"; Icon="rbxassetid://13985408173"; SkinPerm="Suits"; TargetItemId="clothbagmask"; });
    new(skinPermBase, {Id="clothbagmaskcbsskulls"; Icon="rbxassetid://15016732739"; SkinPerm="Cute But Scary Skulls"; TargetItemId="clothbagmask"; Tags={"Slaughterfest";}; });
        
    -- clownmask
    new(skinPermBase, {Id="clownmaskus"; Icon="rbxassetid://8367268572"; SkinPerm="Star Spangled Banner"; TargetItemId="clownmask"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="clownmaskmissjoyful"; Icon="rbxassetid://11269655306"; SkinPerm="Miss Joyful"; TargetItemId="clownmask"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="clownmaskcarnage"; Icon="rbxassetid://130682804105709"; SkinPerm="Carnage"; TargetItemId="clownmask"; Tags={"Reaper's Games";};});
    
    -- cowboyhat
    new(skinPermBase, {Id="cowboyhattreasures"; Icon="rbxassetid://94599465285510"; SkinPerm="Treasures"; TargetItemId="cowboyhat";});
    new(skinPermBase, {Id="cowboyhatbluetrim"; Icon="rbxassetid://129717527502932"; SkinPerm="Blue Trim"; TargetItemId="cowboyhat";});
    

    -- cultisthood
    new(skinPermBase, {Id="cultisthoodnekros"; Icon="rbxassetid://14970995011"; SkinPerm="Nekros"; TargetItemId="cultisthood"; });

    -- disguisekit
    new(skinPermBase, {Id="disguisekitwhite"; Icon="rbxassetid://8379064603"; SkinPerm="White"; TargetItemId="disguisekit"; });
    new(skinPermBase, {Id="disguisekitxmas"; Icon="rbxassetid://8379062918"; SkinPerm="Christmas"; TargetItemId="disguisekit"; Tags={"Christmas"; "Frostivus"}; });

    -- divinggoggles
    new(skinPermBase, {Id="divinggoggleswhite"; Icon="rbxassetid://17219482453"; SkinPerm="White"; TargetItemId="divinggoggles"; });
    new(skinPermBase, {Id="divinggogglesyellow"; Icon="rbxassetid://10333085751"; SkinPerm="Yellow"; TargetItemId="divinggoggles"; });
    new(skinPermBase, {Id="divinggogglesred"; Icon="rbxassetid://15008018716"; SkinPerm="Red"; TargetItemId="divinggoggles"; });


    -- divingsuit
    new(skinPermBase, {Id="divingsuitwhite"; Icon="rbxassetid://17219502385"; SkinPerm="White"; TargetItemId="divingsuit"; });


    -- divingfins
    new(skinPermBase, {Id="divingfinswhite"; Icon="rbxassetid://17219506923"; SkinPerm="White"; TargetItemId="divingfins"; });


    -- dufflebag
    new(skinPermBase, {Id="dufflebagstreetart"; Icon="rbxassetid://8828337700"; SkinPerm="Street Art"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebagvintage"; Icon="rbxassetid://8828340427"; SkinPerm="Vintage"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebagarticscape"; Icon="rbxassetid://8828341507"; SkinPerm="Artic Scape"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebagfirstaidgreen"; Icon="rbxassetid://8828351670"; SkinPerm="Green First Aid"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebagorigins"; Icon="rbxassetid://13975619757"; SkinPerm="Origins"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebagfancy"; Icon="rbxassetid://17291182326"; SkinPerm="Fancy"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebaghighvis"; Icon="rbxassetid://134470965030613"; SkinPerm="High Vis"; TargetItemId="dufflebag"; });
    new(skinPermBase, {Id="dufflebageaster1"; Icon="rbxassetid://8828333941"; SkinPerm="Easter Colors"; TargetItemId="dufflebag"; Tags={"Easter"};});
    new(skinPermBase, {Id="dufflebageaster2"; Icon="rbxassetid://8828335887"; SkinPerm="Easter Stripes"; TargetItemId="dufflebag"; Tags={"Easter"};});
    

    -- eodvest
    new(skinPermBase, {Id="eodvestblue"; Icon="rbxassetid://109828509915884"; SkinPerm="Blue"; TargetItemId="eodvest"; });
    new(skinPermBase, {Id="eodvestdiamonds"; Icon="rbxassetid://119720714552432"; SkinPerm="Diamonds"; TargetItemId="eodvest"; });
    new(skinPermBase, {Id="eodvesthardware"; Icon="rbxassetid://78727545107953"; SkinPerm="Hardware"; TargetItemId="eodvest"; });
    

    -- fedora
    new(skinPermBase, {Id="fedorauvunwrapped"; Icon="rbxassetid://17275939280"; SkinPerm="UV Unwrapped"; TargetItemId="fedora"; });
    new(skinPermBase, {Id="fedoraxmasred"; Icon="rbxassetid://74409810426341"; SkinPerm="Xmas Red"; TargetItemId="fedora"; });


    -- gasmask
    new(skinPermBase, {Id="gasmaskwhite"; Icon="rbxassetid://7021688682"; SkinPerm="White"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmaskblue"; Icon="rbxassetid://7021573719"; SkinPerm="Blue"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmaskyellow"; Icon="rbxassetid://7021576890"; SkinPerm="Yellow"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmaskunionjack"; Icon="rbxassetid://7021608469"; SkinPerm="Union Jack"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmasksovietfumes"; Icon="rbxassetid://17205637981"; SkinPerm="Soviet Style Fumes"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmaskjades"; Icon="rbxassetid://112939967926324"; SkinPerm="Jades"; TargetItemId="gasmask"; });
    new(skinPermBase, {Id="gasmaskxmas"; Icon="rbxassetid://8402308646"; SkinPerm="Christmas"; TargetItemId="gasmask"; Tags={"Christmas"; "Frostivus"};});


    -- greavesandsabatons
    new(skinPermBase, {Id="greavesandsabatonscorrupted"; Icon="rbxassetid://95436624441324"; SkinPerm="Corrupted"; TargetItemId="greavesandsabatons"; });
    new(skinPermBase, {Id="greavesandsabatonshardware"; Icon="rbxassetid://98859209116740"; SkinPerm="Hardware"; TargetItemId="greavesandsabatons"; });


    -- greytshirt
    new(skinPermBase, {Id="greytshirtcamo"; Icon="rbxassetid://6665474794"; SkinPerm="Camo"; TargetItemId="greytshirt"; });
    new(skinPermBase, {Id="greytshirticyblue"; Icon="rbxassetid://8532617699"; SkinPerm="Icy Blue"; TargetItemId="greytshirt"; });
    new(skinPermBase, {Id="greytshirticyred"; Icon="rbxassetid://8532659745"; SkinPerm="Icy Red"; TargetItemId="greytshirt"; });


    -- hardhat
    new(skinPermBase, {Id="hardhatorigins"; Icon="rbxassetid://13974944299"; SkinPerm="Origins"; TargetItemId="hardhat"; });
    new(skinPermBase, {Id="hardhatsilver"; Icon="rbxassetid://17485221629"; SkinPerm="Silver"; TargetItemId="hardhat"; });
    new(skinPermBase, {Id="hardhatcherryblossom"; Icon="rbxassetid://12963903837"; SkinPerm="Cherry Blossom"; TargetItemId="hardhat"; Tags={"Easter"};});
    new(skinPermBase, {Id="hardhatsanta"; Icon="rbxassetid://134833227742936"; SkinPerm="Santa"; TargetItemId="hardhat";});
    

    -- highvisjacket
    new(skinPermBase, {Id="highvisjacketsuits"; Icon="rbxassetid://17275772207"; SkinPerm="Suits"; TargetItemId="highvisjacket"; });
    new(skinPermBase, {Id="highvisjacketterra"; Icon="rbxassetid://92945163586060"; SkinPerm="Terra"; TargetItemId="highvisjacket"; });
    new(skinPermBase, {Id="highvisjacketfallenleaves"; Icon="rbxassetid://12963945448"; SkinPerm="Fallen Leaves"; TargetItemId="highvisjacket"; Tags={"Easter"};});
    new(skinPermBase, {Id="highvisjacketsanta"; Icon="rbxassetid://122857454696157"; SkinPerm="Santa"; TargetItemId="highvisjacket"; });
       

    -- inflatablebuoy
    new(skinPermBase, {Id="inflatablebuoyrat"; Icon="rbxassetid://13021723780"; SkinPerm="R.A.T."; TargetItemId="inflatablebuoy"; });


    -- jackolantern
    new(skinPermBase, {Id="jackolanternhaunted"; Icon="rbxassetid://90787164761656"; SkinPerm="Haunted"; TargetItemId="jackolantern";});


    -- knightshelmet
    new(skinPermBase, {Id="knightshelmetcorrupted"; Icon="rbxassetid://74972780972351"; SkinPerm="Corrupted"; TargetItemId="knightshelmet"; });
    new(skinPermBase, {Id="knightshelmetpermafrost"; Icon="rbxassetid://81051693248181"; SkinPerm="Permafrost"; TargetItemId="knightshelmet"; });


    -- leathergloves
    new(skinPermBase, {Id="leatherglovesred"; Icon="rbxassetid://16994275555"; SkinPerm="Red"; TargetItemId="leathergloves";});
    new(skinPermBase, {Id="leatherglovesultraviolet"; Icon="rbxassetid://17275591636"; SkinPerm="Ultra Violet"; TargetItemId="leathergloves"; });
    new(skinPermBase, {Id="leatherglovessurgical"; Icon="rbxassetid://93743776957032"; SkinPerm="Surgical"; TargetItemId="leathergloves"; });
    new(skinPermBase, {Id="leatherglovesxmasred"; Icon="rbxassetid://17032671301"; SkinPerm="Christmas Red"; TargetItemId="leathergloves"; Tags={"Christmas"; "Frostivus"};});
    new(skinPermBase, {Id="leatherglovesxmasgreen"; Icon="rbxassetid://17032671567"; SkinPerm="Christmas Green"; TargetItemId="leathergloves"; Tags={"Christmas"; "Frostivus"};});
    new(skinPermBase, {Id="leatherglovesxmasrgb"; Icon="rbxassetid://17032671890"; SkinPerm="Christmas Rainbow"; TargetItemId="leathergloves"; Tags={"Christmas"; "Frostivus"};});
    
    
    -- maraudersmask
    new(skinPermBase, {Id="maraudersmaskblue"; Icon="rbxassetid://11269657288"; SkinPerm="Blue"; TargetItemId="maraudersmask"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="maraudersmaskrisingsun"; Icon="rbxassetid://17218272962"; SkinPerm="Rising Sun"; TargetItemId="maraudersmask"; });
    new(skinPermBase, {Id="maraudersmaskcbspumpkins"; Icon="rbxassetid://15016821671"; SkinPerm="Cute But Scary Pumpkins"; TargetItemId="maraudersmask"; Tags={"Slaughterfest";}; });
    new(skinPermBase, {Id="maraudersmaskghastlyglow"; Icon="rbxassetid://129920961544669"; SkinPerm="Ghastly Glow"; TargetItemId="maraudersmask"; });

    -- militarygloves
    new(skinPermBase, {Id="militaryglovesastrogaunts"; Icon="rbxassetid://72399854619835"; SkinPerm="Astrogaunts"; TargetItemId="militarygloves"; });

    -- militaryboots
    new(skinPermBase, {Id="militarybootsdesert"; Icon="rbxassetid://17022737460"; SkinPerm="Desert"; TargetItemId="militaryboots"; });
    new(skinPermBase, {Id="militarybootsforest"; Icon="rbxassetid://17022741672"; SkinPerm="Forest"; TargetItemId="militaryboots"; });
    new(skinPermBase, {Id="militarybootsgold"; Icon="rbxassetid://17275098172"; SkinPerm="Gold"; TargetItemId="militaryboots"; });
    new(skinPermBase, {Id="militarybootsjades"; Icon="rbxassetid://128547458224092"; SkinPerm="Jades"; TargetItemId="militaryboots"; });
        
    -- mercskneepads
    new(skinPermBase, {Id="mercskneepadscarbonfiberblack"; Icon="rbxassetid://17218761557"; SkinPerm="Black Carbon Fiber"; TargetItemId="mercskneepads"; });
    new(skinPermBase, {Id="mercskneepadsastropads"; Icon="rbxassetid://138438567335329"; SkinPerm="Astropads"; TargetItemId="mercskneepads"; });
    new(skinPermBase, {Id="mercskneepadswinterfest"; Icon="rbxassetid://11812666419"; SkinPerm="Frostivus"; TargetItemId="mercskneepads"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="mercskneepadspigiron"; Icon="rbxassetid://125583941872403"; SkinPerm="Pig Iron"; TargetItemId="mercskneepads"; });
 

    -- nekrostrench
    new(skinPermBase, {Id="nekrostrenchblue"; Icon="rbxassetid://17291808230"; SkinPerm="Blue"; TargetItemId="nekrostrench";});
    new(skinPermBase, {Id="nekrostrenchgreen"; Icon="rbxassetid://17291810059"; SkinPerm="Green"; TargetItemId="nekrostrench";});
    new(skinPermBase, {Id="nekrostrenchblaze"; Icon="rbxassetid://83643758081990"; SkinPerm="Blaze"; TargetItemId="nekrostrench";});
    new(skinPermBase, {Id="nekrostrenchpermafrost"; Icon="rbxassetid://119883115075206"; SkinPerm="Permafrost"; TargetItemId="nekrostrench";});
    new(skinPermBase, {Id="nekrostrenchhauntedpumpkin"; Icon="rbxassetid://14971117747"; SkinPerm="Haunted Pumpkin"; TargetItemId="nekrostrench"; Tags={"Slaughterfest";}; });
    new(skinPermBase, {
        Id="nekrostrenchgingerbread"; Icon="rbxassetid://133358430456420"; SkinPerm="Gingerbread"; TargetItemId="nekrostrench";
        StackMatch={"Color"};
        OverlayIcons={
            {Icon="rbxassetid://75389630019499";}
        };
        OnInstantiate=function(storageItem)
            local itemValues = storageItem.Values;
            if itemValues.Color then return end;
            itemValues.Color = modColorPicker.getRandom():ToHex();
        end;
    });
        

    -- nvg
    new(skinPermBase, {Id="nvghaunted"; Icon="rbxassetid://117993502981374"; SkinPerm="Haunted"; TargetItemId="nvg"; Tags={"Slaughterfest";}; });
    

    -- prisonshirt
    new(skinPermBase, {Id="prisonshirtblue"; Icon="rbxassetid://6665649672"; SkinPerm="Blue"; TargetItemId="prisonshirt"; });


    -- prisonpants
    new(skinPermBase, {Id="prisonpantsblue"; Icon="rbxassetid://6665650148"; SkinPerm="Blue"; TargetItemId="prisonpants"; });


    -- plankarmor
    new(skinPermBase, {Id="plankarmormaple"; Icon="rbxassetid://6956453007"; SkinPerm="Maple"; TargetItemId="plankarmor"; });
    new(skinPermBase, {Id="plankarmorash"; Icon="rbxassetid://6956453176"; SkinPerm="Ash"; TargetItemId="plankarmor"; });


    -- pouchvest
    new(skinPermBase, {Id="pouchvestwhite"; Icon="rbxassetid://94523324088807"; SkinPerm="White"; TargetItemId="pouchvest"; });
    new(skinPermBase, {Id="pouchvestcarnage"; Icon="rbxassetid://73083735226162"; SkinPerm="Carnage"; TargetItemId="pouchvest"; Tags={"Reaper's Games"}; });


    -- portableautoturret
    new(skinPermBase, {Id="portableautoturretblue"; Icon="rbxassetid://113924290223669"; SkinPerm="Blue"; TargetItemId="portableautoturret";});
    new(skinPermBase, {Id="portableautoturretcryogenics"; Icon="rbxassetid://117404049971970"; SkinPerm="Cryogenics"; TargetItemId="portableautoturret";});
    new(skinPermBase, {Id="portableautoturretcarnage"; Icon="rbxassetid://110811214264657"; SkinPerm="Carnage"; TargetItemId="portableautoturret"; Tags={"Reaper's Games"};});
    new(skinPermBase, {Id="portableautoturretaurora"; Icon="rbxassetid://136946765445226"; SkinPerm="Aurora"; TargetItemId="portableautoturret"; });


    -- santahat
    new(skinPermBase, {Id="santahatred"; Icon="rbxassetid://109459091168301"; SkinPerm="Red"; TargetItemId="santahat";});
    new(skinPermBase, {Id="santahatblue"; Icon="rbxassetid://112451037655758"; SkinPerm="Blue"; TargetItemId="santahat";});
    new(skinPermBase, {Id="santahatgreen"; Icon="rbxassetid://107211409672219"; SkinPerm="Green"; TargetItemId="santahat";});
    new(skinPermBase, {Id="santahatyellow"; Icon="rbxassetid://94254676862025"; SkinPerm="Yellow"; TargetItemId="santahat";});
    new(skinPermBase, {Id="santahatwinterfest"; Icon="rbxassetid://11812491624"; SkinPerm="Frostivus"; TargetItemId="santahat"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="santahataurora"; Icon="rbxassetid://117246088653503"; SkinPerm="Aurora"; TargetItemId="santahat";});
    

    -- snowsledge
    new(skinPermBase, {Id="snowsledgexmasgreen"; Icon="rbxassetid://111472550573392"; SkinPerm="Xmas Green"; TargetItemId="snowsledge";});


    -- scraparmor
    new(skinPermBase, {Id="scraparmorcopper"; Icon="rbxassetid://7021764853"; SkinPerm="Copper"; TargetItemId="scraparmor"; });
    new(skinPermBase, {Id="scraparmorbiox"; Icon="rbxassetid://8366924869"; SkinPerm="BioX"; TargetItemId="scraparmor"; });
    new(skinPermBase, {Id="scraparmorcherryblossom"; Icon="rbxassetid://12963959744"; SkinPerm="Cherry Blossom"; TargetItemId="scraparmor"; Tags={"Easter"};});
    new(skinPermBase, {Id="scraparmormissingtextures"; Icon="rbxassetid://15241479939"; SkinPerm="Missing Textures"; TargetItemId="scraparmor"; });
    new(skinPermBase, {Id="scraparmorghastlyglow"; Icon="rbxassetid://103295043151448"; SkinPerm="Ghastly Glow"; TargetItemId="scraparmor"; });
    
    -- skullmask
    new(skinPermBase, {Id="skullmaskgold"; Icon="rbxassetid://15007587410"; SkinPerm="Gold"; TargetItemId="skullmask"; Tags={"Slaughterfest";}; });
    

    -- survivorsbackpack
    new(skinPermBase, {Id="survivorsbackpackstreetart"; Icon="rbxassetid://17291367511"; SkinPerm="Street Art"; TargetItemId="survivorsbackpack"; });
    new(skinPermBase, {Id="survivorsbackpackaurora"; Icon="rbxassetid://107989049039063"; SkinPerm="Aurora"; TargetItemId="survivorsbackpack"; });
    

    -- tirearmor
    new(skinPermBase, {Id="tirearmorred"; Icon="rbxassetid://16791569263"; SkinPerm="Red"; TargetItemId="tirearmor"; });
    new(skinPermBase, {Id="tirearmorgoldplating"; Icon="rbxassetid://17255685451"; SkinPerm="Gold Plating"; TargetItemId="tirearmor"; });
    new(skinPermBase, {Id="tirearmorlegion"; Icon="rbxassetid://130515655327772"; SkinPerm="Legion"; TargetItemId="tirearmor"; });
    new(skinPermBase, {Id="tirearmorhaunted"; Icon="rbxassetid://91499977896252"; SkinPerm="Haunted"; TargetItemId="tirearmor"; Tags={"Slaughterfest";}; });
    new(skinPermBase, {Id="tirearmorpigiron"; Icon="rbxassetid://119812744332523"; SkinPerm="Pig Iron"; TargetItemId="tirearmor"; });
    

    -- tophat
    new(skinPermBase, {Id="tophatgrey"; Icon="rbxassetid://7647922681"; SkinPerm="Grey"; TargetItemId="tophat"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="tophatpurple"; Icon="rbxassetid://7647923912"; SkinPerm="Purple"; TargetItemId="tophat"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="tophatred"; Icon="rbxassetid://7647948217"; SkinPerm="Red"; TargetItemId="tophat"; Tags={"Slaughterfest";};});
    new(skinPermBase, {Id="tophatgold"; Icon="rbxassetid://7647949358"; SkinPerm="Gold"; TargetItemId="tophat"; Tags={"Slaughterfest";};});


    -- vexgloves
    new(skinPermBase, {Id="vexglovesinferno"; Icon="rbxassetid://13974365409"; SkinPerm="Inferno"; TargetItemId="vexgloves";});
    new(skinPermBase, {Id="vexglovesdisposal"; Icon="rbxassetid://106977694971313"; SkinPerm="Disposal"; TargetItemId="vexgloves";});


    -- watch
    new(skinPermBase, {Id="watchyellow"; Icon="rbxassetid://13022192307"; SkinPerm="Yellow"; TargetItemId="watch";});

    -- xmassweater
    new(skinPermBase, {Id="xmassweatergreen"; Icon="rbxassetid://11863066782"; SkinPerm="Green & Red"; TargetItemId="xmassweater"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="xmassweateryellow"; Icon="rbxassetid://11863078091"; SkinPerm="Yellow & Blue"; TargetItemId="xmassweater"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="xmassweatersnowflakered"; Icon="rbxassetid://109655819748094"; SkinPerm="Red Snowflake"; TargetItemId="xmassweater"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="xmassweatersnowflakegreen"; Icon="rbxassetid://78028432874407"; SkinPerm="Green Snowflake"; TargetItemId="xmassweater"; Tags={"Christmas"; "Frostivus";};});
    new(skinPermBase, {Id="xmassweatersnowflakeblue"; Icon="rbxassetid://99198676650490"; SkinPerm="Blue Snowflake"; TargetItemId="xmassweater"; Tags={"Christmas"; "Frostivus";};});
    
    -- zriceraskull
    new(skinPermBase, {Id="zriceraskullinferno"; Icon="rbxassetid://8378956341"; SkinPerm="Inferno"; TargetItemId="zriceraskull";});


    --==========================================================[[ SUMMONS ]]==========================================================--
    local summonsBase = {
        Type = modItemsLibrary.Types.Tool;
        Tradable = modItemsLibrary.Tradable.Tradable;
        Tags = {"Summon"};
    };
    new(summonsBase, {Id="zricerahorn"; Name="Zricera's Horn"; Icon="rbxassetid://6823417180"; Tags={"Summons"}; Description="Equipping this while entering Zricera arena to activate Hard Mode Zricera.\n\nIf Zricera sees you holding this, it gets really riled up.";});
    new(summonsBase, {Id="vexling"; Name="Vexling"; Icon="rbxassetid://7109208351"; Tags={"Summons"}; Description="Equipping this while entering Vexeron arena to activate Hard Mode Vexeron.\n\nVexeron is not going to let you harm one of it's own.";});
    new(summonsBase, {Id="nekronparticulatecache"; Name="Nekron Particulate Cache"; Icon="rbxassetid://11154552175"; Tags={"Summons"}; Description="Equipping this while entering Bandit Helicopter arena to activate Hard Mode Bandit Helicopter.\n\nLooks like the Bandits really want some of this.";});



    --==========================================================[[ KEY ]]==========================================================--
    local keyBase = {
        Type = modItemsLibrary.Types.Key;
        Tradable = modItemsLibrary.Tradable.Tradable;
    };
    new(keyBase, {Id="cultistkey1"; Name="Suspicious Key"; Icon="rbxassetid://8662481907"; Description="Suspicious looking key.. Hmmm, what does it unlock?"; Sources={"Obtained from <b>The Wandering Trader</b>";};});
    new(keyBase, {Id="t1key"; Name="Tier 1 Key"; Icon="rbxassetid://1537254647"; Tags={"Unobtainable";}; Description="The Tier 1 Key.";});
    new(keyBase, {Id="t2key"; Name="Tier 2 Key"; Icon="rbxassetid://1541091147"; Tags={"Unobtainable";}; Description="The Tier 2 Key.";});

    new(keyBase, {Id="abgreenkey"; Name="Abandoned Bunker: Green Key"; Icon="rbxassetid://13475352377"; Tags={"Raid";}; BaseValues={Uses=3;}; Description="Abandoned bunker green room key.";});



    --==========================================================[[ Special ]]==========================================================--

    -- April Fools
    new(toolBase, {Id="whoopeechusion"; Name="Whoopee Cushion"; Icon="rbxassetid://4788857044"; Tags={"April Fools"}; Description="WHO FARTED!?";});
    new(toolBase, {Id="rubberchicken"; Name="Rubber Chicken"; Icon="rbxassetid://12924298979"; Tags={"April Fools"}; Description="Annoying chicken";});

    -- Easter 2020
    new(crateBase, {Id="easteregg"; Name="Easter Egg 2020"; Icon="rbxassetid://4836173098"; Tags={"Easter"}; TradingTax=0; Stackable=20; Description="Happy Easter, open it and see what you get!";});
    new(toolBase, {Id="bunnyplush"; Name="Bunny Plush"; Icon="rbxassetid://4843264963"; Tags={"Easter"}; Description="*squuuuuish and cuddles*";});
    new(customizationPack, {Id="coloreaster"; Name="Easter Colors Pack"; Icon="rbxassetid://4836170912"; Tags={"Color Pack"; "Easter"}; UnlockPack={Type="ColorPacks"; Id="EasterColors";};});
    new(customizationPack, {Id="skineaster"; Name="Easter Skins Pack"; Icon="rbxassetid://4836171086"; Tags={"Skin Pack"; "Easter"}; UnlockPack={Type="SkinsPacks"; Id="EasterSkins";};});

    -- Easter 2021
    new(crateBase, {Id="easteregg2021"; Name="Easter Egg 2021"; Icon="rbxassetid://4836173098"; Tags={"Easter"}; TradingTax=0; Stackable=20; Description="Happy Easter, open it and see what you get!";});
    new(toolBase, {Id="chippyplush"; Name="Chippy Plush"; Icon="rbxassetid://6648333467"; Tags={"Easter"}; Description="Chips and squeaks but with a sinister tone.";});

    
    -- Summer 2020
    new(toolBase, {Id="beachball"; Name="Beachball"; Icon="rbxassetid://5441513828"; Tags={"Summer"; "Throwable"}; Description="Does 100 damage on hit.";});

    -- Halloween 2020
    new(toolBase, {Id="voodoodoll"; Name="Voodoo Doll"; Icon="rbxassetid://5816461591"; Tags={"Slaughterfest";}; Description="Creepy little voodoo doll that mimic players or characters. It is so cursed that holding it out can cause distortion of forces around you causing you to move unpredictabily.";});


    -- Halloween 2021
    new(resourceBase, {Id="halloweencandy"; Name="Halloween Candy"; Icon="rbxassetid://7558610870"; Stackable=999; Tags={"Slaughterfest";}; Description="A pile of haunted candies.."; Sources={"Obtained from <b>Slaughterfest</b> event";} });
    new(customizationPack, {Id="skinhalloweenpixelart"; Name="Halloween Pixel Art Pack"; Icon="rbxassetid://7605179907"; Tags={"Skin Pack"; "Slaughterfest";}; UnlockPack={Type="SkinsPacks"; Id="HalloweenPixelArt";};});


    -- Halloween 2023
    new(customizationPack, {Id="skincutebutscary"; Name="Cute But Scary Pack"; Icon="rbxassetid://15016488348"; Tags={"Skin Pack"; "Slaughterfest";}; UnlockPack={Type="SkinsPacks"; Id="CuteButScary";};});
    
    -- Slaughterfest 2024
    new(crateBase, {
        Id = "slaughterfestcandybag"; 
        Name = "Slaughterfest Candy Bag"; 
        Icon = "rbxassetid://122301894594822"; 
        Tags = {"Slaughterfest"; "ReapersGames"}; 
        TradingTax = 0; 
        Description = "Happy Slaughterfest, open it and see what you get!";
        Sources = {"Obtained from Slaughterfest.";};
        Stackable = false;
    });
    local candyCaravanStr = "Eatible candies but why not cook them in the Slaughterfest Cauldron for something much more special instead?\n";
    local function candyExpiresBase(t)
		t.DestroyOnExpire = true;
		t.OnInstantiate = function(storageItem)
			local itemValues = storageItem.Values;
			if itemValues.Expire then return end;
			itemValues.Expire = (math.ceil(workspace:GetServerTimeNow()) + shared.Const.MonthSecs);
			itemValues.ExpireLength = shared.Const.MonthSecs;
		end;
		return t;
	end
    new(foodBase, candyExpiresBase{Id="zombiejello"; Name="Zombie Jello"; Icon="rbxassetid://99854271826378"; Tags={"Slaughterfest"}; Description=candyCaravanStr.."Craving for brains.."; Tradable=modItemsLibrary.Tradable.Nontradable;});
    new(foodBase, candyExpiresBase{Id="eyeballgummies"; Name="Eyeball Gummies"; Icon="rbxassetid://72634660358826"; Tags={"Slaughterfest"}; Description=candyCaravanStr.."More eyes, more sights.."; Tradable=modItemsLibrary.Tradable.Nontradable;});
    new(foodBase, candyExpiresBase{Id="spookmallow"; Name="Spookmallow"; Icon="rbxassetid://93144909042467"; Tags={"Slaughterfest"}; Description=candyCaravanStr.."Spooky marshmallow."; Tradable=modItemsLibrary.Tradable.Nontradable;});
    new(foodBase, candyExpiresBase{Id="cherrybloodbar"; Name="Cherry Blood Bar"; Icon="rbxassetid://87358672710754"; Tags={"Slaughterfest"}; Description=candyCaravanStr.."The bleeding chocolate bar."; Tradable=modItemsLibrary.Tradable.Nontradable;});
    new(foodBase, candyExpiresBase{Id="wickedtaffy"; Name="Wicked Taffy"; Icon="rbxassetid://125482145777312"; Tags={"Slaughterfest"}; Description=candyCaravanStr.."Taffy that glues your teeth shut."; Tradable=modItemsLibrary.Tradable.Nontradable;});
    
    -- Christmas 2019
    new(foodBase, {Id="gingerbreadman"; Name="Gingerbread Man"; Icon="rbxassetid://4533980328"; Tags={"Christmas"; "Frostivus"}; Description="Puts you in a Christmas Spirit.";});
    new(foodBase, {Id="eggnog"; Name="Eggnog"; Icon="rbxassetid://4533980544"; Tags={"Christmas"; "Frostivus"}; Description="Puts you in a Christmas Spirit.";});

    new(crateBase, {Id="xmaspresent"; Name="Christmas Present 2019"; Icon="rbxassetid://4527344935"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas, open it and see what you get!";});

    -- Christmas 2020
    new(crateBase, {Id="xmaspresent2020"; Name="Christmas Present 2020"; Icon="rbxassetid://6122546020"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas, open it and see what you get!";});

    -- Christmas 2021
    new(crateBase, {Id="xmaspresent2021"; Name="Christmas Present 2021"; Icon="rbxassetid://8402074470"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas, open it and see what you get!";});
    
    -- Christmas 2022
    new(crateBase, {Id="xmaspresent2022"; Name="Christmas Present 2022"; Icon="rbxassetid://11787305747"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas, open it and see what you get!";});

    -- Christmas 2023
    new(crateBase, {Id="xmaspresent2023"; Name="Christmas Present 2023"; Icon="rbxassetid://15565768345"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas 2023!\n\n<i>\"I hope you're having a great holiday, I know RotD is lacking updates this winter and because of having to deal with a lot of irl things, there won't be a full winterfest update.\n\nI hope you'll enjoy this end of the year gift of a random cosmetic!\n~Khronos\"</i>\n\nOpen it and see what you get!";});

    -- Easter 2023
    new(crateBase, {Id="easteregg2023"; Name="Easter Egg 2023"; Icon="rbxassetid://12961679377"; Tags={"Easter"}; TradingTax=0; Description="Happy Easter, open it and see what you get!";});
    new(customizationPack, {Id="skineaster2023"; Name="Easter Skins 2023 Pack"; Icon="rbxassetid://12963885465"; Tags={"Skin Pack"; "Easter"}; UnlockPack={Type="SkinsPacks"; Id="Easter2023";};});
    
    -- Frostivus 2024
    local frostivusPresentBase = table.clone(resourceBase);
    frostivusPresentBase.DestroyOnExpire=true;
    frostivusPresentBase.Sources={"Obtained from general gameplay.";};
    frostivusPresentBase.Stackable=50;
    frostivusPresentBase.OnInstantiate=function(storageItem)
        local itemValues = storageItem.Values;
        if itemValues.Expire then return end;
        itemValues.Expire = (math.ceil(workspace:GetServerTimeNow()) + shared.Const.MonthSecs);
        itemValues.ExpireLength = shared.Const.MonthSecs;
    end;
    frostivusPresentBase.OnAdd = function(data)
        local descStr = "Frostivus event is here! Open your mission menu and click Frostivus to use in the minigames!";
        if data.Id == "bluegift" then
            descStr = descStr..`\nWearing the <b><font color="#{data.NameColor:ToHex()}">Blue</font> Santa Hat</b> will increase drop rate of blue gifts.`;
        elseif data.Id == "redgift" then
            descStr = descStr..`\nWearing the <b><font color="#{data.NameColor:ToHex()}">Red</font> Santa Hat</b> will increase drop rate of red gifts.`;
        elseif data.Id == "yellowgift" then
            descStr = descStr..`\nWearing the <b><font color="#{data.NameColor:ToHex()}">Yellow</font> Santa Hat</b> will increase drop rate of yellow gifts.`;
        elseif data.Id == "greengift" then
            descStr = descStr..`\nWearing the <b><font color="#{data.NameColor:ToHex()}">Green</font> Santa Hat</b> will increase drop rate of green gifts.`;
        end
        data.Description = descStr;
    end;
    new(frostivusPresentBase, {Id="bluegift"; Name="Blue Rocket Gift"; NameColor=Color3.fromHex("2575bb"); Icon="rbxassetid://129530129066564";});
    new(frostivusPresentBase, {Id="redgift"; Name="Red Burger Gift"; NameColor=Color3.fromHex("f47a6b"); Icon="rbxassetid://93444893261457";});
    new(frostivusPresentBase, {Id="yellowgift"; Name="Yellow Toilet Paper Gift"; NameColor=Color3.fromHex("ffe6a2"); Icon="rbxassetid://75018461839823";});
    new(frostivusPresentBase, {Id="greengift"; Name="Green Duck Gift"; NameColor=Color3.fromHex("a1ff95"); Icon="rbxassetid://79205066583327";});
    
    new(crateBase, {Id="xmaspresent2024"; Name="Frostivus Present 2024"; Icon="rbxassetid://79457385935728"; Tags={"Christmas"; "Frostivus"}; TradingTax=0; Description="Merry Christmas 2024!\n\nOpen it and see what you get!";});

    -- Legacy
    new(toolBase, {Id="masusplush"; Name="Masus Plush"; Icon="rbxassetid://18158370701"; Tags={"Legacy"}; Description=`Suspiciously cute. Keep an eye on it though.`;});
    new(toolBase, {Id="rideofthemothena"; Name="Ride of the Mothena"; Icon="rbxassetid://131087152228754"; Tags={"Legacy"}; Description=`Adorable little critter. Now quite huggable, marketable and including some sort of deity!`;});



    --==========================================================[[ META ]]==========================================================--
    local metaBase = {
        Type = modItemsLibrary.Types.None;
        Tradable = modItemsLibrary.Tradable.Nontradable;
        Stackable = false;
    };

    new(metaBase, {Id="gold"; Name="Gold"; Icon="rbxassetid://4734610249"; Description="Gold, the currency of protagonists."; Tags={"Unobtainable"};});
    new(crateBase, {Id="unknowncrate"; Name="Unknown Crate"; Icon="rbxassetid://10980446265"; Description="Recycler's unknown crate."; Type=modItemsLibrary.Types.None; Tags={"Unobtainable"};});
    new(metaBase, {Id="unknowngift"; Name="Unknown Gift"; Icon="rbxassetid://17379694659"; Description="An unknown gift."; Tags={"Unobtainable"};});
    
    new(toolBase, {Id="pushtool"; Name="Push Tool"; Icon=shared.Const.PlaceholderIcon; Tags={"Unobtainable"; "Dev"}; Description="Tool to push other players.";});

    --==========================================================[[ DEV ]]==========================================================--
    new(toolBase, {Id="placeitem"; Name="Place Item"; Icon="rbxassetid://8894342011"; Tags={"Unobtainable"; "Dev"}; Description="Used for placing a pick up item.";});


    for _, obj in pairs(script:GetChildren()) do
        if not obj:IsA("ModuleScript") then continue end;
        modItemsLibrary.loadModule(obj);
    end
end

return modItemsLibrary;