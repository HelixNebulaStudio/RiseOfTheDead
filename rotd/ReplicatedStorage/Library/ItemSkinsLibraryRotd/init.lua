local Debugger = require(game.ReplicatedStorage.Library.Debugger).new(script);
--==
local modItemSkinsLibrary = shared.require(game.ReplicatedStorage.Library.ItemSkinsLibrary);

--==
function modItemSkinsLibrary.onRequire()

    function modItemSkinsLibrary.GetSkinIdFromOldId(oldId)
        oldId = tostring(oldId);

        if modItemSkinsLibrary:Find(oldId) then
            return oldId;
        end

        for itemSkinId, itemSkinLib in pairs(modItemSkinsLibrary:GetAll()) do
            if itemSkinLib.OldId == nil then continue end;
            if itemSkinLib.OldId == tostring(oldId) then
                return itemSkinId;
            end
        end

        return;
    end

    function modItemSkinsLibrary:FindVariant(skinId, variantId)
        if skinId == nil or variantId == nil then return end;
        local lib = modItemSkinsLibrary:Find(skinId);

        if lib.Type == modItemSkinsLibrary.SkinType.Pattern then
            for _, variantLib in pairs(lib.Patterns) do
                if variantLib.Id == variantId then
                    return lib, variantLib;
                end
            end

        elseif lib.Type == modItemSkinsLibrary.SkinType.Texture then
            for _, variantLib in pairs(lib.Textures) do
                if variantLib.Id == variantId then
                    return lib, variantLib;
                end
            end

        end

        return lib;
    end

    for _, obj in pairs(script:WaitForChild("SurfaceAppearances"):GetChildren()) do
        obj.Parent = modItemSkinsLibrary.Script;
    end
    for _, obj in pairs(script:WaitForChild("Textures"):GetChildren()) do
        obj.Parent = modItemSkinsLibrary.Script;
    end

    --== MARK: Pattern Skins
    modItemSkinsLibrary:Add{
        Id="skincamo";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Camo";

        Name="Camo";
        Icon="rbxassetid://17635624742";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://4386335941"; };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://4386336507"; };
            {Id="v3"; Name="Varient 3"; Image="rbxassetid://4386337276"; };
            {Id="v4"; Name="Varient 4"; Image="rbxassetid://4386480680"; };
            {Id="v5"; Name="Varient 5"; Image="rbxassetid://4386479893"; };
            {Id="v6"; Name="Varient 6"; Image="rbxassetid://4386481250"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinstreetart";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="StreetArt";

        Name="Street Art";
        Icon="rbxassetid://4788857679";
    
        Patterns={
            {Id="v1"; Name="Jerry"; Image="rbxassetid://4610326832"; };
            {Id="v2"; Name="The Helix"; Image="rbxassetid://4611060133"; };
            {Id="v3"; Name="Genetical"; Image="rbxassetid://4611094988"; };
            {Id="v4"; Name="Wave"; Image="rbxassetid://4641413755"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinwireframe";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Wireframe";

        Name="Wireframe";
        Icon="rbxassetid://5065159425";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://4790500605"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinwraps";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Wraps";

        Name="Wraps";
        Icon="rbxassetid://5065159623";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://5065061974"; };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://5065128803"; };
            {Id="v3"; Name="Variant 3"; Image="rbxassetid://5065128031"; };
            {Id="v4"; Name="Variant 4"; Image="rbxassetid://5065127222"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinscaleplating";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="ScalePlating";

        Name="Scale Plating";
        Icon="rbxassetid://5180744566";
    
        Patterns={
            {Id="v1"; Name="Flat"; Image="rbxassetid://18142621094"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v2"; Name="Engraved"; Image="rbxassetid://18142621388"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v3"; Name="Glow"; Image="rbxassetid://18142621636"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v4"; Name="Bevel"; Image="rbxassetid://18142621852"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v5"; Name="Rainbow"; Image="rbxassetid://5180772738"; ScaleRatio=Vector2.new(0.5, 0.5); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skincarbonfiber";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="CarbonFiber";

        Name="Carbon Fiber";
        Icon="rbxassetid://5635664589";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://5635457255"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://5635675457"; ScaleRatio=Vector2.new(0.5, 0.5); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinhexatiles";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Hexatiles";

        Name="Hexatiles";
        Icon="rbxassetid://6534859112";
    
        Patterns={
            {Id="v1"; Name="Flat"; Image="rbxassetid://18142774057"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v2"; Name="Engrave"; Image="rbxassetid://18142774245"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v3"; Name="Bevel"; Image="rbxassetid://18142774369"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v4"; Name="Glow"; Image="rbxassetid://18142774495"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v5"; Name="Rainbow"; Image="rbxassetid://6534829842"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinhalloweenpixelart";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="HalloweenPixelArt";

        Name="Halloween Pixel Art";
        Icon="rbxassetid://7605179907";
    
        Patterns={
            {Id="v1"; Name="Pixel Skeletons"; Image="rbxassetid://7605195491"; ScaleRatio=Vector2.new(0.3, 0.3); };
            {Id="v2"; Name="Zombie Face"; Image="rbxassetid://7605205046"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v3"; Name="Possessed Jane"; Image="rbxassetid://7605214869"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v4"; Name="Pixel Ghost"; Image="rbxassetid://7605218975"; ScaleRatio=Vector2.new(0.4, 0.4); };
            {Id="v5"; Name="Cursed Cat"; Image="rbxassetid://7605222982"; ScaleRatio=Vector2.new(0.6, 0.6); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinice";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Ice";

        Name="Ice";
        Icon="rbxassetid://8532443079";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://8532292678"; ScaleRatio=Vector2.new(4, 4); };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://8532360403"; ScaleRatio=Vector2.new(4, 4); };
            {Id="v3"; Name="Variant 3"; Image="rbxassetid://8532366520"; ScaleRatio=Vector2.new(4, 4); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinwindtrails";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Windtrails";

        Name="Windtrails";
        Icon="rbxassetid://14250975612";
    
        Patterns={
            {Id="v1"; Name="Wind Vertical"; Image="rbxassetid://14249893630"; ScaleRatio=Vector2.new(1.5, 1); };
            {Id="v2"; Name="Wind Horizontal"; Image="rbxassetid://14249961683"; ScaleRatio=Vector2.new(1.5, 1); };
            {Id="v3"; Name="Wind 2 Right"; Image="rbxassetid://14250624431"; ScaleRatio=Vector2.new(1.5, 1); };
            {Id="v4"; Name="Wind 2 Up"; Image="rbxassetid://14250629686"; ScaleRatio=Vector2.new(1.5, 1); };
            {Id="v5"; Name="Cloud Right"; Image="rbxassetid://14250875240"; ScaleRatio=Vector2.new(1, 1);};
            {Id="v6"; Name="Cloud Left"; Image="rbxassetid://14250921231"; ScaleRatio=Vector2.new(1, 1);};
            {Id="v7"; Name="Cloud Up"; Image="rbxassetid://14250924060"; ScaleRatio=Vector2.new(1, 1);};
            {Id="v8"; Name="Cloud Down"; Image="rbxassetid://14250925805"; ScaleRatio=Vector2.new(1, 1);};
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinxmas";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Xmas";

        Name="Xmas";
        Icon="rbxassetid://18142364038";
    
        Patterns={
            {Id="v1"; Name="Stripes 1"; Image="rbxassetid://4527242130"; ScaleRatio=Vector2.new(0.3, 0.3); };
            {Id="v2"; Name="Stripes 2"; Image="rbxassetid://4527242331"; ScaleRatio=Vector2.new(0.3, 0.3); };
            {Id="v3"; Name="Stars 1"; Image="rbxassetid://4527242469"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v4"; Name="Stars 2"; Image="rbxassetid://4527242591"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v5"; Name="Crystal 1"; Image="rbxassetid://4527242713"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v6"; Name="Crystal 2"; Image="rbxassetid://4527242820"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v7"; Name="Crystal 3"; Image="rbxassetid://4527259843"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v8"; Name="Crystal 4"; Image="rbxassetid://4527259963"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v9"; Name="Checkers 1"; Image="rbxassetid://4527257042"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="va"; Name="Checkers 2"; Image="rbxassetid://4527242932"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="vb"; Name="Checkers 3"; Image="rbxassetid://4527256263"; ScaleRatio=Vector2.new(0.5, 0.5); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skineaster";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="EasterSkins";

        Name="Easter Skins";
        Icon="rbxassetid://4836171086";
    
        Patterns={
            {Id="v1"; Name="Egg 1"; Image="rbxassetid://4835841001"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v2"; Name="Egg 2"; Image="rbxassetid://4836204240"; ScaleRatio=Vector2.new(0.2, 0.2); };
            {Id="v3"; Name="Stripes 1"; Image="rbxassetid://4835841305"; ScaleRatio=Vector2.new(1, 1); };
            {Id="v4"; Name="Stripes 2"; Image="rbxassetid://4835841576"; ScaleRatio=Vector2.new(1, 1); };
            {Id="v5"; Name="Stripes 3"; Image="rbxassetid://4835841746"; ScaleRatio=Vector2.new(1, 1); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinhalloween";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Halloween";

        Name="Halloween";
        Icon="rbxassetid://18142364602";
    
        Patterns={
            {Id="v1"; Name="Pumpkins"; Image="rbxassetid://5888890391"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v2"; Name="Skulls"; Image="rbxassetid://5888891774"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v3"; Name="Witch hats"; Image="rbxassetid://5888922149"; ScaleRatio=Vector2.new(0.5, 0.5); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinfestivewrapping";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="FestiveWrapping";

        Name="Festive Wrapping";
        Icon="rbxassetid://18142364818";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://6109052204"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://6109059756"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v3"; Name="Variant 3"; Image="rbxassetid://6109074464"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v4"; Name="Variant 4"; Image="rbxassetid://6109088388"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v5"; Name="Variant 5"; Image="rbxassetid://6109084797"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v6"; Name="Variant 6"; Image="rbxassetid://6109085983"; ScaleRatio=Vector2.new(0.1, 0.1); };
            {Id="v7"; Name="Variant 7"; Image="rbxassetid://6109157985"; ScaleRatio=Vector2.new(0.5, 0.5); };
            {Id="v8"; Name="Variant 8"; Image="rbxassetid://6109215107"; ScaleRatio=Vector2.new(0.2, 0.2); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skineaster2023";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Easter2023";

        Name="Easter 2023";
        Icon="rbxassetid://12963885465";
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://12961909431"; };
            {Id="v2"; Name="Variant 2"; Image="rbxassetid://12961914801"; };
            {Id="v3"; Name="Variant 3"; Image="rbxassetid://12961916162"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skincutebutscary";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="CuteButScary";

        Name="Cute But Scary";
        Icon="rbxassetid://15016488348";
    
        Patterns={
            {Id="v1"; Name="Pumpkins 1"; Image="rbxassetid://15016449317"; };
            {Id="v2"; Name="Pumpkins 2"; Image="rbxassetid://15016458759"; };
            {Id="v3"; Name="Cute Skulls 1"; Image="rbxassetid://15016462697"; };
            {Id="v4"; Name="Cute Skulls 2"; Image="rbxassetid://15016466372"; };
            {Id="v5"; Name="Cute Skulls Greyscale"; Image="rbxassetid://15016503835"; };
            {Id="v6"; Name="Cute Ghosts 1"; Image="rbxassetid://15016470436"; };
            {Id="v7"; Name="Cute Ghosts 2"; Image="rbxassetid://15016474733"; };
            {Id="v8"; Name="Cute Ghosts Greyscale"; Image="rbxassetid://15016524848"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinfancy";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Fancy";

        Name="Fancy";
        Icon="rbxassetid://17281999442";
    
        Patterns={
            {Id="v1"; Name="Flat"; Image="rbxassetid://18142686355"; ScaleRatio=Vector2.new(2, 2); };
            {Id="v2"; Name="Engraved"; Image="rbxassetid://18142692314"; ScaleRatio=Vector2.new(2, 2); };
            {Id="v3"; Name="Glow"; Image="rbxassetid://18142697060"; ScaleRatio=Vector2.new(2, 2); };
            {Id="v4"; Name="Bevel"; Image="rbxassetid://18142697244"; ScaleRatio=Vector2.new(2, 2); };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinoffline";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="Offline";

        Name="Offline";
        Icon="rbxassetid://7866873305";
    
        Patterns={
            {Id="v1"; Name="Colored Static"; Image="rbxassetid://7866772353"; ScaleRatio=Vector2.new(1, 1); };
            {Id="v2"; Name="Mono Static"; Image="rbxassetid://76807511469529"; ScaleRatio=Vector2.new(8, 8); };
        };
    };

    modItemSkinsLibrary:Add{
        Id = "skinstuds";
        Type = modItemSkinsLibrary.SkinType.Pattern;
        
        Name = "Studs";
        Icon = "rbxassetid://77832781029970";
    
        Patterns = {
            {Id="v1"; Name="Colored"; Image="rbxassetid://128524285748047"; NormalTex="rbxassetid://120872503058745"; RoughTex="rbxassetid://88132264784192"; };
            {Id="v2"; Name="Greyscaled"; Image="rbxassetid://129146483503150"; NormalTex="rbxassetid://120872503058745"; RoughTex="rbxassetid://88132264784192"; };
        };
        TemplateInstance=true;
    };

    modItemSkinsLibrary:Add{
        Id = "skinpresents";
        Type = modItemSkinsLibrary.SkinType.Pattern;
        
        Name = "Presents";
        Icon = "rbxassetid://136781124296784";
    
        Patterns = {
            {Id="v1"; Name="Colored 1"; Image="rbxassetid://78593716184550"; NormalTex="rbxassetid://94208599277988"; RoughText="rbxassetid://118430866011053"; };
            {Id="v2"; Name="Greyscaled 1"; Image="rbxassetid://86983188339732"; NormalTex="rbxassetid://94208599277988"; RoughText="rbxassetid://118430866011053"; };
            {Id="v3"; Name="Colored 2"; Image="rbxassetid://97106473760109"; NormalTex="rbxassetid://105929201289392"; RoughText="rbxassetid://104793810946285"; };
            {Id="v4"; Name="Greyscaled 2"; Image="rbxassetid://72097314912155"; NormalTex="rbxassetid://105929201289392"; RoughText="rbxassetid://104793810946285"; };
        };
        TemplateInstance=true;
    }
    
    --== MARK: Animated Patterns;
    modItemSkinsLibrary:Add{
        Id="skinpixelskeletons";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="145";

        Name="Pixel Skeletons";
        Icon="rbxassetid://18456012800";
        Rare=true;

        OldPackId="HalloweenPixelArt";
        UnlockPack="skinhalloweenpixelart";
        SkinsListReplacable=true;
    
        HasAlphaTexture=true;
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://7605228557"; ScaleRatio=Vector2.new(0.3, 0.3);};
        };

        PatternPreset={
            TextureAnimationId="FadeRGB";
            Scale=Vector2.new(0.3, 0.3);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinpixelghosts";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="146";

        Name="Pixel Ghosts";
        Icon="rbxassetid://18456013143";
        Rare=true;
        
        OldPackId="HalloweenPixelArt";
        UnlockPack="skinhalloweenpixelart";
        SkinsListReplacable=true;
    
        HasAlphaTexture=true;
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://7605250341"; ScaleRatio=Vector2.new(0.4, 0.4);};
        };

        PatternPreset={
            TextureAnimationId="FadeRGB";
            Scale=Vector2.new(0.4, 0.4);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skincuteskulls";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="195";

        Name="Cute Skulls";
        Icon="rbxassetid://18456013486";
        Rare=true;

        OldPackId="CuteButScary";
        UnlockPack="skincutebutscary";
        SkinsListReplacable=true;
    
        HasAlphaTexture=true;
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://15016521823";};
        };

        PatternPreset={
            TextureAnimationId="FadeRGB";
        };
    };

    modItemSkinsLibrary:Add{
        Id="skincuteghosts";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="199";

        Name="Cute Ghosts";
        Icon="rbxassetid://18456013933";
        Rare=true;

        OldPackId="CuteButScary";
        UnlockPack="skincutebutscary";
        SkinsListReplacable=true;
    
        HasAlphaTexture=true;
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://15016528084";};
        };

        PatternPreset={
            TextureAnimationId="FadeRGB";
        };
    };
    
    
    --== MARK: Special Patterns;
    modItemSkinsLibrary:Add{
        Id="skindiamonds";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="101";

        Name="Diamonds";
        Icon="rbxassetid://18188893834";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://2751750764"; ScaleRatio=Vector2.new(0.1, 0.1);};
        };

        PatternPreset={
            Color=Color3.fromRGB(79, 238, 255);
            Scale=Vector2.new(0.1, 0.1);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skindeathcamo";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="102";

        Name="Death Camo";
        Icon="rbxassetid://18188894318";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://4386399917"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="skincottonfade";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="103";

        Name="Cotton Fade";
        Icon="rbxassetid://18188894651";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://4873625719"; ScaleRatio=Vector2.new(4, 4);};
        };

        PatternPreset={
            TextureAnimationId="SoftMotion";
            Scale=Vector2.new(4, 4);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skingalaxy";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="104";

        Name="Galaxy";
        Icon="rbxassetid://18188893351";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://8769490320"; ScaleRatio=Vector2.new(2, 2);};
        };

        PatternPreset={
            TextureAnimationId="Parallax";
            Scale=Vector2.new(2, 2);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinfrostivus";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="105";

        Name="Frostivus";
        Icon="rbxassetid://18188894862";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://18467334699";}; --rbxassetid://11796319046 rbxassetid://18429493237 
        };

        PatternPreset={
            TextureAnimationId="HueShift";
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinfortune";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="106";

        Name="Fortune";
        Icon="rbxassetid://18188895079";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://11853778222"; ScaleRatio=Vector2.new(0.3, 0.3); };
        };

        PatternPreset={
            Scale=Vector2.new(0.3, 0.3);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skindevtexture";
        Type=modItemSkinsLibrary.SkinType.Pattern;
        OldId="109";

        Name="Dev Texture";
        Icon="rbxassetid://18188895302";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://17633873288"; ScaleRatio=Vector2.new(4, 4); };
        };

        PatternPreset={
            Scale=Vector2.new(4, 4);
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinpolaris";
        Type=modItemSkinsLibrary.SkinType.Pattern;

        Name="Polaris";
        Icon="rbxassetid://18467999802";
        Rare=true;
    
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://18469158896";};
        };

        PatternPreset={
            TextureAnimationId="HueShift";
        };
    };

    modItemSkinsLibrary:Add{
        Id="skinaurora";
        Type=modItemSkinsLibrary.SkinType.Pattern;

        Name="Aurora";
        Icon="rbxassetid://126211195830677";
        Rare=true;
    
        EmissiveTint=true;
        Patterns={
            {Id="v1"; Name="Variant 1"; Image="rbxassetid://84197274059732"; Decal=true; };
        };
        TemplateInstance=true;

        PatternPreset={
            TextureAnimationId="AnimSprite";
            AnimSpriteSheetSize = nil;
            AnimFrameRate = 8;
        };
    };

    --== MARK: Texture Skins
    modItemSkinsLibrary:Add{
        Id="toygun";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="201";

        Name="Toy Gun";
        Icon="rbxassetid://13846887623";
    
        Textures={
            ["desolatorheavy"]={Id="desolatorheavytoygun"; Image="rbxassetid://12929982078"; Icon="rbxassetid://13787997600"; };
            ["p250"]={Id="p250toygun"; Image="rbxassetid://94431954099834"; Icon="rbxassetid://94431954099834"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="asiimov";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="202";

        Name="Asiimov";
        Icon="rbxassetid://13846887623";
    
        Textures={
            ["czevo3"]={Id="czevo3asiimov"; Image="rbxassetid://13846887623"; Icon="rbxassetid://13810605651"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="antique";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="203";

        Name="Antique";
        Icon="rbxassetid://13768313905";
    
        Textures={
            ["arelshiftcross"]={Id="arelshiftcrossantique"; Image="rbxassetid://13157322160"; Icon="rbxassetid://13768313905"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="blaze";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="204";

        Name="Blaze";
        Icon="rbxassetid://13822423304";
    
        Textures={
            ["rusty48"]={Id="rusty48blaze"; Image="rbxassetid://13822368962"; Icon="rbxassetid://13822423304"; };
            ["flamethrower"]={Id="flamethrowerblaze"; Image="rbxassetid://17229432117"; Icon="rbxassetid://17229367894"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="chevrons";
        Type=modItemSkinsLibrary.SkinType.Texture;

        Name="Chevrons";
        Icon="rbxassetid://136750752938445";
        Tintable = true;
    
        Textures={
            ["dualuzi"]={Id="dualuzichevrons"; Image="rbxassetid://96020919137018"; Icon="rbxassetid://136750752938445"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="slaughterwoods";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="205";

        Name="Slaughter Woods";
        Icon="rbxassetid://16570530303";
    
        Textures={
            ["sr308"]={Id="sr308slaughterwoods"; Image="rbxassetid://16494491062"; Icon="rbxassetid://16570530303"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="possession";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="206";

        Name="Possession";
        Icon="rbxassetid://15007719867";
    
        Textures={
            ["vectorx"]={Id="vectorxpossession"; Image="rbxassetid://15006578225"; Icon="rbxassetid://15007719867"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="horde";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="207";

        Name="Horde";
        Icon="rbxassetid://16570534063";
    
        HasAlphaTexture=true;
        Textures={
            ["sr308"]={Id="sr308horde"; Image="rbxassetid://16570456572"; Icon="rbxassetid://16570534063"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="cryogenics";
        Type=modItemSkinsLibrary.SkinType.Texture;
        OldId="208";

        Name="Cryogenics";
        Icon="rbxassetid://16570534063";
    
        Textures={
            ["deagle"]={Id="deaglecryogenics"; Image="rbxassetid://17227620804"; Icon="rbxassetid://17227806515"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="gingerbread";
        Type=modItemSkinsLibrary.SkinType.Texture;

        Name="Gingerbread";
        Icon="rbxassetid://85625473582729";
    
        Textures={
            ["arelshiftcross"]={Id="arelshiftcrossgingerbread"; Image="rbxassetid://109890745426322"; Icon="rbxassetid://85625473582729"; };
        };
    };

    modItemSkinsLibrary:Add{
        Id="ornaments";
        Type=modItemSkinsLibrary.SkinType.Texture;

        Name="Ornaments";
        Icon="rbxassetid://76137784853860";
    
        Textures={
            ["grandgarand"]={Id="grandgarandornaments"; Image="rbxassetid://72026395302451"; Icon="rbxassetid://76137784853860"; };
        };
    };
    
    modItemSkinsLibrary:Add{
        Id="neondeath";
        Type=modItemSkinsLibrary.SkinType.Texture;

        Name="Neon Death";
        Icon="rbxassetid://87806357651434";
    
        Textures={
            ["tacticalbow"]={Id="tacticalbowneondeath"; Image="rbxassetid://137497922703912"; Icon="rbxassetid://87806357651434"; };
        };
    };
    
end

return modItemSkinsLibrary;