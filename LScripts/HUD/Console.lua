Console = {}

function Console:Cmd_SHOWWEAPON(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("showweapon 0/1  (disables/enables weapon rendering)")
  end
  if enable == 1 then
    Cfg.ViewWeaponModel = true
  end
  if enable == 0 then
    Cfg.ViewWeaponModel = false
  end
end

function Console:Cmd_STRESSTEST()
  if IsFinalBuild() then
    return
  end
  local n = table.getn(PKLevels)
  GOD = true
  Game:LoadLevel(PKLevels[math.random(1, n)])
  Game:OnPlay(true)
  Game:SwitchPlayerToPhysics()
  AddAction({
    {"Wait:30"},
    {
      "L:StringToDo = 'Console:Cmd_STRESSTEST()'"
    }
  })
end

_tmpLevNr = 1

function Console:Cmd_EXPO()
  local levels = {
    "C2L5_Demo",
    "C5L1_Demo",
    "C5L4_Demo"
  }
  local n = table.getn(PKLevels)
  Game:LoadLevel(levels[_tmpLevNr])
  Game:OnPlay(true)
  _tmpLevNr = _tmpLevNr + 1
  if _tmpLevNr > 3 then
    _tmpLevNr = 1
  end
  
  function _EndTimeDemoCallBack()
    StringToDo = "Console:Cmd_EXPO()"
  end
  
  CONSOLE.Activate(false)
end

function Console:Cmd_SERVERINFO()
  Game.ServerInfoRequest(NET.GetClientID())
end

function Console:Cmd_BIND(params, silent)
  if not params or params == "" then
    if not silent then
      CONSOLE.AddMessage("usage: bind key command")
    end
    return
  end
  local i = string.find(params, " ", 1, true)
  i = i or string.len(params) + 1
  local key = string.sub(params, 1, i - 1)
  params = Trim(string.sub(params, i))
  i = string.find(params, " ", 1, true)
  i = i or string.len(params) + 1
  local cmd = string.sub(params, 1, i - 1)
  if not (params and params ~= "" and key) or key == "" then
    if not silent then
      CONSOLE.AddMessage("usage: bind key command")
    end
    return
  end
  if not Console["Cmd_" .. string.upper(cmd)] then
    if not silent then
      CONSOLE.AddMessage("Unknown command: " .. cmd)
    end
    return
  end
  local keyOrig = key
  if key == "[" then
    key = "LBracket"
  elseif key == "]" then
    key = "RBracket"
  elseif key == ";" then
    key = "Semicolon"
  elseif key == "'" then
    key = "Quote"
  elseif key == "-" then
    key = "Minus"
  elseif key == "=" then
    key = "Plus"
  elseif key == "\\" then
    key = "BSlash"
  elseif key == "~" then
    key = "Tilde"
  elseif key == "," then
    key = "Comma"
  elseif key == "." then
    key = "Period"
  elseif key == "/" then
    key = "Slash"
  elseif string.upper(key) == "NUMPAD*" then
    key = "NumpadMulti"
  elseif string.upper(key) == "NUMPAD+" then
    key = "NumpadAdd"
  elseif string.upper(key) == "NUMPAD-" then
    key = "NumpadSub"
  elseif string.upper(key) == "NUMPAD." then
    key = "NumpadDec"
  elseif string.upper(key) == "NUMPAD/" then
    key = "NumpadDiv"
  end
  local engName = INP.GetEngNameByShortName(key)
  if engName == "None" then
    if not silent then
      CONSOLE.AddMessage("Unknown key: " .. keyOrig)
    end
    return
  end
  Cfg_ClearKeyBinding(engName)
  INP.BindKeyCommand(string.upper(key), "Console:OnCommand('\\\\" .. params .. "')")
  Cfg["Bind_" .. string.upper(key)] = params
end

function Console:Cmd_MAP(name)
  if name == nil then
    CONSOLE.AddMessage("map \"name\"  (loads map)")
  else
    name = string.lower(name)
    if string.sub(name, 1, 2) ~= "dm" and string.sub(name, 1, 3) ~= "ctf" then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return
    end
    if string.sub(name, 1, 3) == "dm_" and (MPCfg.GameMode == "People Can Fly" or MPCfg.GameMode == "Capture The Flag") then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 5) == "dmpcf" and MPCfg.GameMode ~= "People Can Fly" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 3) == "ctf" and MPCfg.GameMode ~= "Capture The Flag" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    local path = "../Data/Levels/"
    local files = FS.FindFiles(path .. "*", 0, 1)
    local found = false
    for i = 1, table.getn(files) do
      if string.lower(files[i]) == name then
        found = true
      end
    end
    if not found then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return
    end
    if Game:IsServer() then
      NET.LoadMapOnServer(name)
    else
      if IsFinalBuild() then
        return
      end
      Game:LoadLevel(name)
    end
  end
  CONSOLE.AddMessage("current map:  " .. Lev._Name)
end

function Console:Cmd_MAPLIST()
  local path = "../Data/Levels/"
  local files = FS.FindFiles(path .. "*", 0, 1)
  CONSOLE.AddMessage("Available maps:")
  for i = 1, table.getn(files) do
    CONSOLE.AddMessage("   " .. files[i])
  end
end

function Console:Cmd_RELOADMAP()
  if not Game:IsServer() then
    return
  end
  if Lev._Name then
    Console:Cmd_MAP(Lev._Name)
  end
end

function Console:Cmd_TEAM(nr)
  if nr == "b" or nr == "blue" or nr == "Blue" then
    nr = 1
  end
  if nr == "r" or nr == "red" or nr == "Red" then
    nr = 2
  end
  if nr then
    nr = tonumber(nr)
    if nr and (nr == 1 or nr == 2) and Cfg.Team ~= nr - 1 then
      Cfg.Team = nr - 1
      Game.NewPlayerTeamRequest(NET.GetClientID(), Cfg.Team)
      return
    end
  end
  CONSOLE.AddMessage("current team:  " .. Cfg.Team + 1)
end

function Console:Cmd_KILL()
  Game.PlayerKill(NET.GetClientID())
end

function Console:Cmd_SPECTATOR(nr)
  if nr then
    nr = tonumber(nr)
    if nr and (nr == 0 or nr == 1) then
      local spec = true
      if nr == 0 then
        spec = false
      end
      if spec ~= NET.IsSpectator(NET.GetClientID()) then
        if NET.IsPlayingRecording() then
          if nr == 0 then
            GObjects:ToKill(Game._procSpec)
            Game._procSpec = nil
            Player = Game._spectatorRecordingPlayer
          else
            GObjects:ToKill(Game._procStats)
            Game._procStats = nil
            Game._procSpec = GObjects:Add(TempObjName(), PSpectatorControler:New())
            Game._procSpec:Init()
            Game._spectatorRecordingPlayer = Player
            Player = nil
          end
          NET.SetSpectator(NET.GetClientID(), nr)
        else
          Game.PlayerSpectatorRequest(NET.GetClientID(), nr)
        end
      end
    end
  end
end

function Console:Cmd_READY()
  if MPCfg.Gamestate == GameStates.Warmup then
    Game.SetStateRequest(NET.GetClientID(), 1)
  end
end

function Console:Cmd_NOTREADY()
  if MPCfg.Gamestate == GameStates.Warmup then
    Game.SetStateRequest(NET.GetClientID(), 0)
  end
end

function Console:Cmd_BREAK()
  Game.SetStateRequest(NET.GetClientID(), 2)
end

function Console:Cmd_BANKICK(name)
  if not Game:IsServer() then
    return
  end
  if name == nil then
    CONSOLE.AddMessage("bankick \"name\"  (disconnect and ban player from the server)")
    return
  end
  name = string.lower(name)
  for i, o in Game.PlayerStats, nil do
    if string.lower(HUD.StripColorInfo(o.Name)) == name then
      NET.BanClient(o.ClientID)
      NET.DisconnectClient(o.ClientID)
    end
  end
end

function Console:Cmd_KICK(name)
  if not Game:IsServer() then
    return
  end
  if name == nil then
    CONSOLE.AddMessage("kick \"name\"  (disconnect player from the server)")
    return
  end
  name = string.lower(name)
  for i, o in Game.PlayerStats, nil do
    if string.lower(HUD.StripColorInfo(o.Name)) == name then
      NET.DisconnectClient(o.ClientID)
    end
  end
end

function Console:Cmd_BANKICKID(id)
  if not Game:IsServer() then
    return
  end
  if id == nil then
    CONSOLE.AddMessage("kickid id  (disconnect player from the server)")
    return
  end
  id = tonumber(id)
  if id then
    NET.BanClient(id)
    NET.DisconnectClient(id)
  end
end

function Console:Cmd_KICKID(id)
  if not Game:IsServer() then
    return
  end
  if id == nil then
    CONSOLE.AddMessage("kickid id  (disconnect player from the server)")
    return
  end
  id = tonumber(id)
  if id then
    NET.DisconnectClient(id)
  end
end

function Console:Cmd_MAXPLAYERS(val)
  if not Game:IsServer() then
    return
  end
  if val == nil then
    CONSOLE.AddMessage("maxplayers value (sets max number of players on server)")
    return
  end
  if Cfg.GameMode == "Duel" then
    CONSOLE.AddMessage("maxplayers cannot be changed in Duel mode")
    return
  end
  val = tonumber(val)
  if val and 1 < val then
    Cfg.MaxPlayers = val
    local gameState = "playing"
    if MPCfg.GameState == GameStates.WarmUp then
      gameState = "warmup"
    elseif MPCfg.GameState == GameStates.Counting then
      gameState = "counting"
    elseif MPCfg.GameState == GameStates.Finished then
      gameState = "finished"
    end
    local numPlayers = 0
    local numSpecs = 0
    for id, ps in Game.PlayerStats, nil do
      if ps.Spectator == 0 then
        numPlayers = numPlayers + 1
      else
        numSpecs = numSpecs + 1
      end
    end
    GAMESPY.SetServerInfo(PK_VERSION, Cfg.ServerName, Cfg.ServerPassword, Lev._Name, Cfg.GameMode, Cfg.MaxPlayers, Cfg.MaxSpectators, Cfg.FragLimit, Cfg.TimeLimit, Game._TimeLimitOut, gameState, numPlayers, numSpecs)
    Game.ConsoleMessageAll("Max number of players is now " .. val)
  else
    CONSOLE.AddMessage("Max number of players cannot be lower than 2")
  end
end

function Console:Cmd_MAXSPECTATORS(val)
  if not Game:IsServer() then
    return
  end
  if val == nil then
    CONSOLE.AddMessage("maxplayers value (sets max number of players on server)")
  end
  val = tonumber(val)
  if val then
    Cfg.MaxSpectators = val
    local gameState = "playing"
    if MPCfg.GameState == GameStates.WarmUp then
      gameState = "warmup"
    elseif MPCfg.GameState == GameStates.Counting then
      gameState = "counting"
    elseif MPCfg.GameState == GameStates.Finished then
      gameState = "finished"
    end
    local numPlayers = 0
    local numSpecs = 0
    for id, ps in Game.PlayerStats, nil do
      if ps.Spectator == 0 then
        numPlayers = numPlayers + 1
      else
        numSpecs = numSpecs + 1
      end
    end
    GAMESPY.SetServerInfo(PK_VERSION, Cfg.ServerName, Cfg.ServerPassword, Lev._Name, Cfg.GameMode, Cfg.MaxPlayers, Cfg.MaxSpectators, Cfg.FragLimit, Cfg.TimeLimit, Game._TimeLimitOut, gameState, numPlayers, numSpecs)
    Game.ConsoleMessageAll("Max number of spectators is now " .. val)
  end
end

function Console:Cmd_HMRECORD()
  if IsFinalBuild() then
    return
  end
  PLAYER.RecordMovement(Player._Entity)
end

function Console:Cmd_HMTEST()
  if IsFinalBuild() then
    return
  end
  PLAYER.TestMovement(Player._Entity)
end

function Console:Cmd_SETMAXFPS(val)
  if val == nil then
    CONSOLE.AddMessage("Give a new value after this command to change maxfps.")
    CONSOLE.AddMessage("Give a 0 to remove the limit.")
    return
  end
  val = tonumber(val)
  if val then
    WORLD.SetMaxFPS(val)
    if Game.GMode == GModes.MultiplayerClient then
      Cfg.MaxFpsMP = val
    end
  end
end

function Console:Cmd_POWERUPDROP(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("powerupdrop 0/1  (disables/enables powerup drop)")
  end
  if enable == 1 then
    Cfg.PowerupDrop = true
    Game.ConsoleMessageAll("Powerup dropping enabled")
  elseif enable == 0 then
    Cfg.PowerupDrop = false
    Game.ConsoleMessageAll("Powerup dropping disabled")
  end
end

function Console:Cmd_POWERUPS(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("powerups 0/1  (disables/enables powerups)")
  end
  if enable == 1 then
    Cfg.Powerups = true
    Game.ConsoleMessageAll("Powerups will be enabled after map reload")
  elseif enable == 0 then
    Cfg.Powerups = false
    Game.ConsoleMessageAll("Powerups will be disabled after map reload")
  end
end

function Console:Cmd_HUD_AMMOLIST_POS(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("HUD_AmmoList_Pos 1/2/3  (moves ammo list to left/right/off)")
  end
  if enable == 1 then
    Cfg.HUD_AmmoList_Pos = 1
  elseif enable == 2 then
    Cfg.HUD_AmmoList_Pos = 2
  elseif enable == 3 then
    Cfg.HUD_AmmoList_Pos = 3
  end
end

function Console:Cmd_HUD_SCORES_SHOW(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("HUD_SCORES_Show 0/1  (disables/enables scores box)")
  end
  if enable == 1 then
    Cfg.HUD_Scores_Show = true
  elseif enable == 0 then
    Cfg.HUD_Scores_Show = false
  end
end

function Console:Cmd_HUD_CURRENTWEAPON_ICON(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("HUD_CurrentWeapon_Icon 0/1  (disables/enables current weapon icons)")
  end
  if enable == 1 then
    Cfg.HUD_CurrentWeapon_Icon = true
  elseif enable == 0 then
    Cfg.HUD_CurrentWeapon_Icon = false
  end
end

function Console:Cmd_HUD_TIMER_POS_X(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("HUD_Timer_Pos_X 1/2/3  (moves timer to left/center/right)")
  end
  if enable == 1 then
    Cfg.HUD_Timer_Pos_X = 1
  elseif enable == 2 then
    Cfg.HUD_Timer_Pos_X = 2
  elseif enable == 3 then
    Cfg.HUD_Timer_Pos_X = 3
  end
end

function Console:Cmd_WEAPONSSTAY(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("weaponsstay 0/1  (disables/enables weapons stay)")
  end
  if enable == 1 then
    Cfg.WeaponsStay = true
    Game.ConsoleMessageAll("Weapons stay enabled")
  elseif enable == 0 then
    Cfg.WeaponsStay = false
    Game.ConsoleMessageAll("Weapons stay disabled")
  end
end

function Console:Cmd_BRIGHTSKINENEMY(color)
  if color == nil then
    CONSOLE.AddMessage("BrightskinEnemy available colors: Red, White, Blue, Green, Magenta, Cyan, Yellow, Black")
  end
  if color == "red" or color == "Red" or color == "1" then
    Cfg.BrightskinEnemy = "Red"
    CONSOLE.AddMessage("Enemy brightskin color: Red")
  elseif color == "Blue" or color == "blue" or color == "3" then
    Cfg.BrightskinEnemy = "Blue"
    CONSOLE.AddMessage("Enemy brightskin color: Blue")
  elseif color == "White" or color == "white" or color == "2" then
    Cfg.BrightskinEnemy = "White"
    CONSOLE.AddMessage("Enemy brightskin color: White")
  elseif color == "Green" or color == "green" or color == "4" then
    Cfg.BrightskinEnemy = "Green"
    CONSOLE.AddMessage("Enemy brightskin color: Green")
  elseif color == "Magenta" or color == "magenta" or color == "5" then
    Cfg.BrightskinEnemy = "Magenta"
    CONSOLE.AddMessage("Enemy brightskin color: Magenta")
  elseif color == "Cyan" or color == "cyan" or color == "6" then
    Cfg.BrightskinEnemy = "Cyan"
    CONSOLE.AddMessage("Enemy brightskin color: Cyan")
  elseif color == "Yellow" or color == "yellow" or color == "7" then
    Cfg.BrightskinEnemy = "Yellow"
    CONSOLE.AddMessage("Enemy brightskin color: Yellow")
  elseif color == "Black" or color == "black" or color == "8" then
    Cfg.BrightskinEnemy = "Black"
    CONSOLE.AddMessage("Enemy brightskin color: Black")
  end
end

function Console:Cmd_BRIGHTSKINTEAM(color)
  if color == nil then
    CONSOLE.AddMessage("BrightskinTeam available colors: Red, White, Blue, Green, Magenta, Cyan, Yellow, Black")
  end
  if color == "red" or color == "Red" or color == "1" then
    Cfg.BrightskinTeam = "Red"
    CONSOLE.AddMessage("Team brightskin color: Red")
  elseif color == "Blue" or color == "blue" or color == "3" then
    Cfg.BrightskinTeam = "Blue"
    CONSOLE.AddMessage("Team brightskin color: Blue")
  elseif color == "White" or color == "white" or color == "2" then
    Cfg.BrightskinTeam = "White"
    CONSOLE.AddMessage("Team brightskin color: White")
  elseif color == "Green" or color == "green" or color == "4" then
    Cfg.BrightskinTeam = "Green"
    CONSOLE.AddMessage("Team brightskin color: Green")
  elseif color == "Magenta" or color == "magenta" or color == "5" then
    Cfg.BrightskinTeam = "Magenta"
    CONSOLE.AddMessage("Team brightskin color: Magenta")
  elseif color == "Cyan" or color == "cyan" or color == "6" then
    Cfg.BrightskinTeam = "Cyan"
    CONSOLE.AddMessage("Team brightskin color: Cyan")
  elseif color == "Yellow" or color == "yellow" or color == "7" then
    Cfg.BrightskinTeam = "Yellow"
    CONSOLE.AddMessage("Team brightskin color: Yellow")
  elseif color == "Black" or color == "black" or color == "8" then
    Cfg.BrightskinTeam = "Black"
    CONSOLE.AddMessage("Team brightskin color: Black")
  end
end

function Console:Cmd_TEAMDAMAGE(enable)
  if not Game:IsServer() then
    return
  end
  if MPCfg.GameMode == "The Light Bearer" then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("teamdamage 0/1  (disables/enables team damage)")
  end
  if enable == 1 then
    Cfg.TeamDamage = true
    Game.ConsoleMessageAll("Team damage is now enabled")
  elseif enable == 0 then
    Cfg.TeamDamage = false
    Game.ConsoleMessageAll("Team damage is now disabled")
  end
  Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
end

function Console:Cmd_ALLOWBUNNYHOPPING(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("allowbunnyhopping 0/1  (disables/enables bunnyhopping)")
  end
  if enable == 1 then
    Cfg.AllowBunnyhopping = true
  elseif enable == 0 then
    Cfg.AllowBunnyhopping = false
  end
  Game.EnableBunnyhopping(Cfg.AllowBunnyhopping)
end

function Console:Cmd_ALLOWBRIGHTSKINS(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("allowbrightskins 0/1  (disables/enables brightskins)")
  end
  if enable == 1 then
    Cfg.AllowBrightskins = true
  elseif enable == 0 then
    Cfg.AllowBrightskins = false
  end
  MPCfg.GameMode = Cfg.GameMode
  MPCfg.TeamDamage = Cfg.TeamDamage
  MPCfg.AllowBrightskins = Cfg.AllowBrightskins
  Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
  Game.ReloadBrightskins()
end

function Console:Cmd_ALLOWFORWARDRJ(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("allowforwardrj 0/1  (disables/enables forward rocket jumps)")
  end
  if enable == 1 then
    Cfg.AllowForwardRJ = true
    Game.ConsoleMessageAll("Forward Rocket Jumps enabled")
  elseif enable == 0 then
    Cfg.AllowForwardRJ = false
    Game.ConsoleMessageAll("Forward Rocket Jumps disabled")
  end
end

function Console:Cmd_STARTUPWEAPON(enable)
  if not Game:IsServer() then
    return
  end
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("startupweapon 0-7 (0 = default)")
  else
    Cfg.StartupWeapon = enable
  end
end

function Console:Cmd_GAMEMODE(mode)
  if not Game:IsServer() then
    return
  end
  if IsMPDemo() then
    CONSOLE.AddMessage("Command 'gamemode' not available in demo version")
    return
  end
  local toPCF = false
  local fromPCF = false
  if Cfg.GameMode == "People Can Fly" then
    fromPCF = true
  elseif mode == "pcf" then
    toPCF = true
  end
  local newMap, mapsTable
  if mode == "ffa" then
    if Cfg.GameMode == "Free For All" then
      return
    end
    Cfg.GameMode = "Free For All"
    newMap = "DM_New_Sacred"
    mapsTable = Cfg.ServerMapsFFA
  elseif mode == "tdm" then
    if Cfg.GameMode == "Team Deathmatch" then
      return
    end
    Cfg.GameMode = "Team Deathmatch"
    newMap = "DM_Mine"
    mapsTable = Cfg.ServerMapsTDM
  elseif mode == "voosh" then
    if Cfg.GameMode == "Voosh" then
      return
    end
    Cfg.GameMode = "Voosh"
    newMap = "DM_Cursed"
    mapsTable = Cfg.ServerMapsVSH
  elseif mode == "tlb" then
    if Cfg.GameMode == "The Light Bearer" then
      return
    end
    Cfg.GameMode = "The Light Bearer"
    newMap = "DM_New_Sacred"
    mapsTable = Cfg.ServerMapsTLB
  elseif mode == "ctf" then
    if Cfg.GameMode == "Capture The Flag" then
      return
    end
    Cfg.GameMode = "Capture The Flag"
    newMap = "CTF_Forbidden"
    mapsTable = Cfg.ServerMapsCTF
  elseif mode == "pcf" then
    if Cfg.GameMode == "People Can Fly" then
      return
    end
    Cfg.GameMode = "People Can Fly"
    newMap = "DMPCF_Mandra2"
    mapsTable = Cfg.ServerMapsPCF
  elseif mode == "duel" then
    if Cfg.GameMode == "Duel" then
      return
    end
    Cfg.GameMode = "Duel"
    newMap = "DM_New_Sacred"
    mapsTable = Cfg.ServerMapsDUE
  elseif mode == "lms" then
    if Cfg.GameMode == "Last Man Standing" then
      return
    end
    Cfg.GameMode = "Last Man Standing"
    newMap = "DM_Factory"
    mapsTable = Cfg.ServerMapsLMS
  else
    CONSOLE.AddMessage("Available modes: ffa, tdm, voosh, tlb, pcf, ctf, duel, lms")
    return
  end
  Cfg.ServerMaps = {}
  PainMenu.mapsOnServer = {}
  if mapsTable[1] then
    newMap = mapsTable[1]
    for i = 1, table.getn(mapsTable) do
      Cfg.ServerMaps[i] = mapsTable[i]
      PainMenu.mapsOnServer[i] = mapsTable[i]
    end
  else
    Cfg.ServerMaps[1] = newMap
    PainMenu.mapsOnServer[1] = newMap
  end
  Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
  Console:Cmd_MAP(newMap)
end

function Console:CheckVotingParams(cmd, params)
  Game._RCONCmd = cmd
  Game._RCONParams = params
  if cmd == "map" then
    name = string.lower(params)
    if string.sub(name, 1, 2) ~= "dm" and string.sub(name, 1, 3) ~= "ctf" then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return false
    end
    if string.sub(name, 1, 3) == "dm_" and (MPCfg.GameMode == "People Can Fly" or MPCfg.GameMode == "Capture The Flag") then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 5) == "dmpcf" and MPCfg.GameMode ~= "People Can Fly" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 3) == "ctf" and MPCfg.GameMode ~= "Capture The Flag" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    local path = "../Data/Levels/"
    local files = FS.FindFiles(path .. "*", 0, 1)
    local found = false
    for i = 1, table.getn(files) do
      if string.lower(files[i]) == name then
        found = true
      end
    end
    if not found then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return false
    end
    return true
  elseif cmd == "timelimit" or cmd == "fraglimit" or cmd == "maxplayers" or cmd == "maxspectators" or cmd == "bankickid" or cmd == "kickid" or cmd == "weaponrespawntime" or cmd == "capturelimit" or cmd == "lmslives" or cmd == "startupweapon" then
    local val = tonumber(params)
    if not val or type(val) ~= "number" then
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
    return true
  elseif cmd == "kick" or cmd == "gamemode" or cmd == "bankick" then
    if params and type(params) == "string" then
      return true
    else
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
  elseif cmd == "powerupdrop" or cmd == "powerups" or cmd == "HUD_AmmoList_Show" or cmd == "weaponsstay" or cmd == "teamdamage" or cmd == "allowbunnyhopping" or cmd == "allowbrightskins" or cmd == "allowforwardrj" then
    local val = tonumber(params)
    if val ~= 0 and val ~= 1 then
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
    return true
  elseif cmd == "reloadmap" then
    return true
  elseif cmd == "restartmap" then
    return true
  end
  CONSOLE.AddMessage("Command '" .. cmd .. "' cannot be used for voting")
  return false
end

function Console:CheckRCONParams(cmd, params)
  if cmd == "map" then
    name = string.lower(params)
    if string.sub(name, 1, 2) ~= "dm" and string.sub(name, 1, 3) ~= "ctf" then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return false
    end
    if string.sub(name, 1, 3) == "dm_" and (MPCfg.GameMode == "People Can Fly" or MPCfg.GameMode == "Capture The Flag") then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 5) == "dmpcf" and MPCfg.GameMode ~= "People Can Fly" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    if string.sub(name, 1, 3) == "ctf" and MPCfg.GameMode ~= "Capture The Flag" then
      CONSOLE.AddMessage("Map not available in " .. MPCfg.GameMode .. " mode")
      return
    end
    local path = "../Data/Levels/"
    local files = FS.FindFiles(path .. "*", 0, 1)
    local found = false
    for i = 1, table.getn(files) do
      if string.lower(files[i]) == name then
        found = true
      end
    end
    if not found then
      CONSOLE.AddMessage("Bad map name '" .. name .. "'")
      return false
    end
    return true
  elseif cmd == "timelimit" or cmd == "fraglimit" or cmd == "maxplayers" or cmd == "maxspectators" or cmd == "bankickid" or cmd == "kickid" or cmd == "weaponrespawntime" or cmd == "capturelimit" or cmd == "lmslives" or cmd == "startupweapon" then
    local val = tonumber(params)
    if not val or type(val) ~= "number" then
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
    return true
  elseif cmd == "kick" or cmd == "gamemode" or cmd == "bankick" then
    if params and type(params) == "string" then
      return true
    else
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
  elseif cmd == "powerupdrop" or cmd == "powerups" or cmd == "HUD_AmmoList_Show" or cmd == "weaponsstay" or cmd == "teamdamage" or cmd == "allowbunnyhopping" or cmd == "allowbrightskins" or cmd == "allowforwardrj" then
    local val = tonumber(params)
    if val ~= 0 and val ~= 1 then
      CONSOLE.AddMessage("Wrong params for " .. cmd)
      return false
    end
    return true
  elseif cmd == "reloadmap" then
    return true
  end
  return false
end

function Console:Cmd_CALLVOTE(params)
  if NET.IsSpectator(NET.GetClientID()) then
    return
  end
  if not params or params == "" then
    return
  end
  local i = string.find(params, " ", 1, true)
  i = i or string.len(params) + 1
  local cmd = string.sub(params, 1, i - 1)
  params = Trim(string.sub(params, i))
  if not Console["Cmd_" .. string.upper(cmd)] then
    CONSOLE.AddMessage("Unknown command: " .. cmd)
    return
  end
  if not self:CheckVotingParams(cmd, params) then
    return
  end
  local numPlayers = 0
  for i, o in Game.PlayerStats, nil do
    numPlayers = numPlayers + 1
  end
  if Game._voteCmd == "" then
    Game.StartVotingRequest(NET.GetClientID(), cmd, params)
  else
    CONSOLE.AddMessage("Please wait till current voting is over")
  end
end

function Console:Cmd_VOTE(yesno)
  if NET.IsSpectator(NET.GetClientID()) then
    CONSOLE.AddMessage("Spectators cannot vote.")
    return
  end
  if not yesno or yesno ~= "no" and yesno ~= "yes" then
    CONSOLE.AddMessage("Usage: vote yes/no")
    return
  end
  local val = 0
  if yesno == "yes" then
    val = 1
  end
  if Game._voteCmd ~= "" then
    Game.PlayerVoteRequest(NET.GetClientID(), val)
  else
    CONSOLE.AddMessage("No voting in progress")
  end
end

function Console:Cmd_PLAYERS()
  for i, o in Game.PlayerStats, nil do
    CONSOLE.AddMessage(o.ClientID .. "  " .. o.Name)
  end
end

function Console:Cmd_NETSTATS(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == 0 then
      NET.SetStatsShow(false)
    elseif cmd == 1 then
      NET.SetStatsShow(true)
    else
      CONSOLE.AddMessage("Params are 0 or 1")
    end
  elseif cmd == nil then
    CONSOLE.AddMessage(NET.GetClientStats(255, true))
  elseif cmd == "overall" then
    CONSOLE.AddMessage(NET.GetClientStats(255, false))
  elseif cmd == "help" then
    CONSOLE.AddMessage("Usage:")
    CONSOLE.AddMessage(" netstats         - to get stats for last 5 seconds")
    CONSOLE.AddMessage(" netstats overall - to get stats for the whole connection")
    CONSOLE.AddMessage(" netstats help    - for this message")
  end
end

function Console:Cmd_NETSTATSAVGFROM(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == nil then
      CONSOLE.AddMessage("Usage: netstatsavgfrom (1-1023)")
    else
      NET.SetStatsNrToAvg(cmd)
    end
  else
    CONSOLE.AddMessage("Command not available with old netcode")
  end
end

function Console:Cmd_NETSTATSUPDATEDELAY(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == nil then
      CONSOLE.AddMessage("Usage: netstatsupdatedelay (1-65535)")
      CONSOLE.AddMessage("    ( the value to set is in miliseconds)")
    else
      NET.SetStatsUpdateDelay(cmd)
    end
  else
    CONSOLE.AddMessage("Command not available with old netcode")
  end
end

function Console:Cmd_SERVERFRAMERATE(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == nil then
      CONSOLE.AddMessage("Usage: serverframerate (1-1000)")
      CONSOLE.AddMessage("    ( the value to set is in frames per second)")
    else
      NET.SetServerFramerate(cmd)
    end
  else
    CONSOLE.AddMessage("Command not available with old netcode")
  end
end

function Console:Cmd_CLIENTBANDWIDTH(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == nil then
      CONSOLE.AddMessage("Usage: clientbandwidth <bytes-per-second>")
      CONSOLE.AddMessage("    ( sets upstream bandwidth limiter )")
      CONSOLE.AddMessage("Current value: " .. NET.GetClientBandwidth())
    else
      NET.SetClientBandwidth(cmd)
    end
  else
    CONSOLE.AddMessage("Command not available with old netcode")
  end
end

function Console:Cmd_ENEMYINTERPOLATION(cmd)
  if IsNewNetcode() then
    cmd = tonumber(cmd)
    if cmd == 0 then
      Cfg.NetcodeEnemyPredictionInterpolation = false
      NET.SetEnemyPredictionInterpolation(false)
    elseif cmd == 1 then
      Cfg.NetcodeEnemyPredictionInterpolation = true
      NET.SetEnemyPredictionInterpolation(true)
    else
      CONSOLE.AddMessage("Usage: enemyinterpolation 0/1")
      CONSOLE.AddMessage("    ( interpolates between last two enemy positions )")
    end
  else
    CONSOLE.AddMessage("Command not available with old netcode")
  end
end

function Console:Cmd_DISCONNECT()
  if Game:IsServer() then
    CONSOLE.AddMessage("Command not available in Server mode")
    return
  end
  NET.Disconnect()
  Game:NewLevel("NoName", "", "", 0.3)
  WORLD.Release()
  Game.GameInProgress = false
  Game.LevelStarted = false
  PMENU.ShowMenu()
  PainMenu:BackToLastScreen()
end

function Console:Cmd_RECONNECT()
  PMENU.Activate(false)
  local res = PMENU.JoinServer(PainMenu.playerName, PainMenu.passwd, PainMenu.speed, PainMenu.host, PainMenu.port, PainMenu.public, PainMenu.spectator)
  if res == false then
    Game:Print("Cannot join server " .. self.host)
    PainMenu:ShowInfo("Cannot connect to server " .. self.host, "PainMenu:BackToLastScreen()")
  end
end

function Console:Cmd_SAY(txt)
  if not txt then
    return
  end
  Game.SayToAll(NET.GetClientID(), txt)
end

function Console:Cmd_TEAMSAY(txt)
  if not txt then
    return
  end
  Game.SayToTeam(NET.GetClientID(), txt)
end

function Console:Cmd_BENCHMARK(name)
  if name == nil then
    CONSOLE.AddMessage("benchmark \"name\"")
  elseif not Game:IsServer() then
    Game:LoadLevel(name .. "_Benchmark")
    Game:OnPlay(true)
    CONSOLE.Activate(false)
  end
end

function Console:Cmd_PKAMMO()
end

function Console:Cmd_PKWEAPONS()
end

function Console:Cmd_PKHEALTH()
end

function Console:Cmd_PKPOWER()
end

function Console:Cmd_PKGOD()
end

function Console:Cmd_PKALWAYSGIB()
end

function Console:Cmd_PKWEAKENEMIES()
end

function Console:Cmd_PKCARDS()
end

function Console:Cmd_PKGOLD()
end

function Console:Cmd_PKHASTE()
end

function Console:Cmd_PKDEMON()
end

function Console:Cmd_PKWEAPONMODIFIER()
end

function Console:Cmd_PKKEEPBODIES()
end

function Console:Cmd_PKKEEPDECALS()
end

function Console:Cmd_SERVER(name)
  if IsFinalBuild() then
    return
  end
  if name == nil then
    CONSOLE.AddMessage("server map_name")
  elseif PMENU.StartServer(Cfg.PlayerName, "", name, 1, 3455) then
    NET.LoadMapOnServer(name)
  end
  CONSOLE.AddMessage("server started on map:  " .. Lev._Name)
end

function Console:Cmd_CONNECT(ip)
  if ip == nil then
    CONSOLE.AddMessage("connect ip:port")
  else
    local host, port
    for h, p in string.gfind(ip, "(.+):(.+)") do
      host = h
      port = p
    end
    if host == nil and port == nil then
      host = ip
      port = 3455
    end
    if host ~= nil and port ~= nil then
      PMENU.Activate(false)
      PMENU.JoinServer(Cfg.PlayerName, "", 1, host, port, true)
      CONSOLE.Activate(false)
    end
  end
end

function Console:Cmd_CONNECTPKTV(arguments)
  if IsFinalBuild() then
    return
  end
  if arguments == nil then
    CONSOLE.AddMessage("connect <ip[:port]> [password]")
  else
    PMENU.Activate(false)
    PMENU.JoinPKTV(arguments)
    CONSOLE.Activate(false)
  end
end

function Console:Cmd_MSENSITIVITY(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("msensitivity value  (sets mouse sensitivity)")
  elseif type(val) == "number" and val < 201 and 0 <= val then
    Cfg.MouseSensitivity = val
    MOUSE.SetSensitivity(Cfg.MouseSensitivity)
  end
  CONSOLE.AddMessage("current mouse sensitivity:  " .. Cfg.MouseSensitivity)
end

function Console:Cmd_MSMOOTH(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("msmooth value  (enables smooth mouse)")
  end
  if enable == 1 then
    Cfg.SmoothMouse = true
  end
  if enable == 0 then
    Cfg.SmoothMouse = false
  end
  MOUSE.SetSmooth(Cfg.SmoothMouse)
  if Cfg.SmoothMouse then
    CONSOLE.AddMessage("smooth mouse is enabled")
  else
    CONSOLE.AddMessage("smooth mouse is disabled")
  end
end

function Console:Cmd_FOV(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("fov value  (sets camera's FOV)")
  elseif type(val) == "number" then
    Cfg.FOV = val
    PainMenu.cameraFOV = val
  end
  R3D.SetCameraFOV(Cfg.FOV)
  CONSOLE.AddMessage("current fov:  " .. Cfg.FOV)
end

function Console:Cmd_CAMERAINTERPOLATION(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("camerainterpolation 0/1  (disables/enables camera interpolation for MP clients)")
  end
  if enable == 1 then
    Cfg.CameraInterpolation = true
  end
  if enable == 0 then
    Cfg.CameraInterpolation = false
  end
  CAM.EnableInterpolation(Cfg.CameraInterpolation)
  if Cfg.CameraInterpolation then
    CONSOLE.AddMessage("camera interpolation is enabled")
  else
    CONSOLE.AddMessage("camera interpolation is disabled")
  end
end

function Console:Cmd_EXIT()
  Exit()
end

function Console:Cmd_QUIT()
  Exit()
end

function Console:Cmd_TPP(enable, view)
  if IsFinalBuild() then
    return
  end
  enable = tonumber(enable)
  view = tonumber(view)
  if enable == nil then
    CONSOLE.AddMessage("third person view [1/0]")
  end
  if enable == 1 then
    Game.TPP = true
  end
  if enable == 0 then
    Game.TPP = false
  end
  if view == 1 then
    Game.TPPView = true
  end
  if view == 0 then
    Game.TPPView = false
  end
  if Player and Player._Entity then
    ENTITY.EnableDraw(Player._Entity, Game.TPP)
  end
  if Game.TPP then
    CONSOLE.AddMessage("current state: on")
  else
    CONSOLE.AddMessage("current state: off")
  end
end

function Console:Cmd_TIMELIMIT(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("timelimit value  (sets time limit)")
  elseif type(val) == "number" then
    Cfg.TimeLimit = val
    if Game:IsServer() then
      Game.SetTimeLimit(Cfg.TimeLimit, Game._TimeLimitOut, Game._countTimer)
    end
  end
  CONSOLE.AddMessage("current time limit:  " .. Cfg.TimeLimit)
end

function Console:Cmd_FRAGLIMIT(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("fraglimit value  (sets frag limit)")
  elseif type(val) == "number" then
    Cfg.FragLimit = val
    if Game:IsServer() then
      Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
    end
  end
  CONSOLE.AddMessage("current frag limit:  " .. Cfg.FragLimit)
end

function Console:Cmd_CAPTURELIMIT(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("capturelimit value  (sets flag capture limit)")
  elseif type(val) == "number" then
    Cfg.CaptureLimit = val
    if Game:IsServer() then
      Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
    end
  end
  CONSOLE.AddMessage("current capture limit:  " .. Cfg.CaptureLimit)
end

function Console:Cmd_LMSLIVES(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("lmslives value  (sets number of lives in LMS mode)")
  elseif type(val) == "number" then
    Cfg.LMSLives = val
    if Game:IsServer() then
      Game.SetConfiguration(Cfg.AllowBrightskins, Cfg.GameMode, Cfg.FragLimit, Cfg.CaptureLimit, Cfg.LMSLives, Cfg.TeamDamage, Cfg.ClientConsoleLockdown)
    end
  end
  CONSOLE.AddMessage("current LMS lives:  " .. Cfg.LMSLives)
end

function Console:Cmd_WEAPONRESPAWNTIME(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("weaponrespawntime value  (sets weapon respawn time)")
  elseif type(val) == "number" then
    Cfg.WeaponRespawnTime = val
  end
  CONSOLE.AddMessage("current weapon respawn time:  " .. Cfg.WeaponRespawnTime)
end

function Console:Cmd_CROSSHAIR(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("crosshair value [1-32] (changes crosshair)")
  elseif type(val) == "number" and val <= 32 and 0 < val then
    Cfg.Crosshair = val
    Cfg:Save()
  end
  CONSOLE.AddMessage("current crosshair:  " .. Cfg.Crosshair)
end

function Console:Cmd_HUDSIZE(val)
  val = tonumber(val)
  if val == nil then
    CONSOLE.AddMessage("hudsize value  (sets HUD size)")
  elseif type(val) == "number" then
    if 3 < val then
      Cfg.HUDSize = 3
    elseif val <= 0 then
      Cfg.HUDSize = 0.1
    else
      Cfg.HUDSize = val
    end
  end
  CONSOLE.AddMessage("current HUD size:  " .. Cfg.HUDSize)
end

function Console:Cmd_SPEEDMETER(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("shows speed meter [1/0]")
  end
  if enable == 1 then
    Tweak.PlayerMove.ShowSpeedmeter = true
  end
  if enable == 0 then
    Tweak.PlayerMove.ShowSpeedmeter = false
  end
  if Tweak.PlayerMove.ShowSpeedmeter then
    CONSOLE.AddMessage("current state: on")
  else
    CONSOLE.AddMessage("current state: off")
  end
end

function Console:Cmd_NAME(name)
  if name == nil then
    CONSOLE.AddMessage("name \"nick\" (changes player name)")
  else
    Cfg.PlayerName = HUD.ColorSubstr(tostring(name), 16)
    Cfg.PlayerName = string.gsub(Cfg.PlayerName, "$KILLER", "KILLER")
    Cfg.PlayerName = string.gsub(Cfg.PlayerName, "$PLAYER", "PLAYER")
    if Player then
      Game.NewPlayerNameRequest(Player.ClientID, Cfg.PlayerName)
    end
  end
end

function Console:Cmd_POS(x, y, z)
  x = tonumber(x)
  y = tonumber(y)
  z = tonumber(z)
  if x then
    GX = x
  end
  if y then
    GY = y
  end
  if z then
    GZ = z
  end
  CONSOLE.AddMessage(GX .. " " .. GY .. " " .. GZ)
end

function Console:Cmd_ROT(x, y, z)
  x = tonumber(x)
  y = tonumber(y)
  z = tonumber(z)
  if x then
    GAX = x
  end
  if y then
    GAY = y
  end
  if z then
    GAZ = z
  end
  CONSOLE.AddMessage(GAX .. " " .. GAY .. " " .. GAZ)
end

function Console:Cmd_WEAPONSPECULAR(enable)
  enable = tonumber(enable)
  if enable == nil then
    CONSOLE.AddMessage("enables weapon specular [1/0]")
  end
  if enable == 1 then
    Cfg.WeaponSpecular = true
  end
  if enable == 0 then
    Cfg.WeaponSpecular = false
  end
  PainMenu:ReloadWeaponsTextures()
end

function Console:Cmd_DEMOPLAY(filename)
  if filename == nil then
    CONSOLE.AddMessage("Usage: demoplay <filename_to_play_from>")
  else
    CONSOLE.DemoPlay(filename)
  end
end

function Console:Cmd_TIMEDEMO(filename)
  if filename == nil then
    CONSOLE.AddMessage("Usage: timedemo <filename_to_play_from>")
  else
    CONSOLE.DemoPlay(filename, true)
  end
end

function Console:Cmd_DEMOPLAYBMP(filename)
  if filename == nil then
    CONSOLE.AddMessage("Usage: demoplaytga <filename_to_play_from>")
  else
    CONSOLE.DemoPlay(filename, true, true)
  end
end

function Console:Cmd_DEMORECORD(filename)
  if filename == nil then
    CONSOLE.AddMessage("Usage: demorecord <filename_to_record_in>")
  else
    CONSOLE.DemoRecord(filename)
    CONSOLE.AddMessage("Demo recording scheduled")
  end
end

function Console:Cmd_DEMOSTOP()
  CONSOLE.DemoStop()
  CONSOLE.AddMessage("Demo stopped")
end

function Console:Cmd_SHOWFPS(show)
  show = tonumber(show)
  if show == nil then
    CONSOLE.AddMessage("enables FPS display [1/0]")
    return
  end
  if show == 1 then
    Hud._showFPS = true
    Cfg.ShowFPS = true
  end
  if show == 0 then
    Hud._showFPS = false
    Cfg.ShowFPS = false
  end
end

function Console:Cmd_SHOWTIMER(show)
  show = tonumber(show)
  if show == nil then
    CONSOLE.AddMessage("enables timer display [1/0]")
    return
  end
  if show == 1 then
    Hud._showTimer = true
    Cfg.ShowTimer = true
  end
  if show == 0 then
    Hud._showTimer = false
    Cfg.ShowTimer = false
  end
end

function Console:Cmd_SHOWTIMERCOUNTUP(show)
  show = tonumber(show)
  if show == nil then
    CONSOLE.AddMessage("enables timer display [1/0]")
    return
  end
  if show == 1 then
    Cfg.ShowTimerCountUp = true
  end
  if show == 0 then
    Cfg.ShowTimerCountUp = false
  end
end

function Console:OnCommand(cmd)
  local exist = false
  cmd = Trim(cmd)
  if cmd == "" then
    return
  end
  local is_cmd = false
  if string.find(cmd, "\\", 1, true) == 1 or string.find(cmd, "/", 1, true) == 1 or string.find(cmd, ".", 1, true) == 1 then
    cmd = string.sub(cmd, 2)
    is_cmd = true
  end
  local i = string.find(cmd, " ", 1, true)
  i = i or string.len(cmd) + 1
  if 2 < i and is_cmd == true then
    local func = string.sub(cmd, 1, i - 1)
    func = string.upper(func)
    if Console["Cmd_" .. func] then
      if Game.GMode == GModes.MultiplayerClient and MPCfg.ClientConsoleLockdown then
        CONSOLE.AddMessage("Console is locked!")
        return
      end
      local params = string.sub(cmd, i + 1)
      local semicolon = string.find(params, ";")
      if semicolon and func ~= "BIND" then
        local part = string.sub(params, 1, semicolon)
        local second = string.sub(params, semicolon + 1)
        params = string.sub(params, 1, semicolon - 1)
        Console:OnCommand(func .. " " .. params)
        Console:OnCommand(second)
        return
      end
      local args = {}
      params = Trim(params)
      for w in string.gfind(params, "[%w~`!@#$%%^&*()%-\" _=%.%+\\|{}%[%]<>?/]+") do
        table.insert(args, w)
      end
      if func ~= "CALLVOTE" and func ~= "BIND" and func ~= "RCON" then
        Console["Cmd_" .. func](self, unpack(args))
      else
        Console["Cmd_" .. func](self, params)
      end
      Cfg:Save()
      return
    end
  end
  if is_cmd == true then
    if IsDedicatedServer() then
      Console:OnPrompt(cmd)
    else
      CONSOLE.AddMessage("Unknown command: " .. cmd)
    end
  else
    cmd = string.sub(cmd, 1, 200)
    Game.SayToAll(NET.GetClientID(), cmd)
  end
end

function Console:OnPrompt(txt)
  txt = Trim(txt)
  if txt == "" then
    return
  end
  if string.find(txt, "\\", 1, true) == 1 or string.find(txt, "/", 1, true) == 1 or string.find(txt, ".", 1, true) == 1 then
    txt = string.sub(txt, 2)
  end
  txt = string.upper(txt)
  local commandlist = {}
  for a, o in self, nil do
    if type(o) == "function" then
      local i = string.find(a, "Cmd_", 1, true)
      if i and string.find(a, txt, 5, true) == 5 then
        table.insert(commandlist, string.lower(string.sub(a, 5)))
      end
    end
  end
  if 1 < table.getn(commandlist) then
    local commonPart = commandlist[1]
    CONSOLE.AddMessage(">" .. string.lower(txt))
    table.sort(commandlist, function(a, b)
      return a < b
    end)
    for i, o in commandlist, nil do
      CONSOLE.AddMessage("    " .. o)
      for j = 1, string.len(commonPart) do
        if string.sub(commonPart, j, j) ~= string.sub(o, j, j) then
          commonPart = string.sub(commonPart, 1, j - 1)
          break
        end
      end
    end
    txt = commonPart
  elseif table.getn(commandlist) == 1 then
    txt = commandlist[1] .. " "
  end
  CONSOLE.SetCurrentText("\\" .. string.lower(txt))
end

function Console:Cmd_ADDBOT()
  if Game:IsServer() then
    local player = Game:AddPlayer(nil, name, "player")
    local cID = math.random(100, 200)
    local name = "CrazyBOT-" .. cID
    Game.NewPlayerRequest(cID, name, Cfg.PlayerModel, Cfg.Team, 0, 0)
    if MPCfg.GameState ~= GameStates.WarmUp then
      Game.PlayerRespawnRequest(cID)
    end
    Game.SetStateRequest(cID, 1)
  end
end
