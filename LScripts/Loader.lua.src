XBOX = nil
XBOX_lev2 = nil
EditorFiles = true
if IsFinalBuild() or XBOX then
  EditorFiles = nil
end
path = "../Data/LScripts/"
DoFile(path .. "Main/Utils.lua")
if XBOX_lev2 then
  DoFile(path .. "Main/Utils.xbox")
end
DoFile(path .. "Main/Cfg.lua")
DoFile(path .. "Main/Tweak.lua")
DoFile(path .. "Main/Definitions.lua")
DoFile(path .. "Main/Network.lua")
DoFile(path .. "Main/Profiler.lua")
if XBOX then
  DoFile(path .. "Classes/TypesXBOX/Vector.lua")
  DoFile(path .. "Classes/TypesXBOX/VectorA.lua")
  DoFile(path .. "Classes/TypesXBOX/Quaternion.lua")
  DoFile(path .. "Classes/TypesXBOX/Color.lua")
  DoFile(path .. "Classes/TypesXBOX/Collection.lua")
else
  DoFile(path .. "Classes/Types/Vector.lua")
  DoFile(path .. "Classes/Types/VectorA.lua")
  DoFile(path .. "Classes/Types/Quaternion.lua")
  DoFile(path .. "Classes/Types/Color.lua")
  DoFile(path .. "Classes/Types/Collection.lua")
end
ToLoadClasses = {
  "CObject",
  "CItem",
  "CActor",
  "CPlayer",
  "CProcess",
  "CLevel",
  "CLight",
  "CBillboard",
  "CSound",
  "CArea",
  "CBox",
  "CWeapon",
  "CAcousticEnv",
  "CMusicEnv",
  "CAction",
  "CSpawnPoint",
  "CParticleFX",
  "CEnvironment"
}
for i, v in ToLoadClasses, nil do
  DoFile(path .. "Classes/" .. v .. ".lua")
  if EditorFiles then
    DoFile(path .. "Classes/" .. v .. ".editor", false)
  end
  if XBOX_lev2 then
    DoFile(path .. "Classes/" .. v .. ".xbox", false)
  end
end
for i, v in ToLoadClasses, nil do
  Inherit(getfenv()[v], CObject)
end
ToLoadClasses = nil
DoFile(path .. "Classes/Ai/CAiBrain.lua")
DoFile(path .. "Classes/Entities/EMesh.lua")
DoFile(path .. "Classes/Entities/EVolumetric.lua")
DoFile(path .. "Main/GObjects.lua")
DoFile(path .. "Main/Game.lua")
DoFile(path .. "Main/GameMP.lua")
DoFile(path .. "Main/Languages.lua")
DoFile(path .. "Main/SaveGame.lua")
DoFile(path .. "Main/Cache.lua")
DoFile(path .. "HUD/HUD.lua")
DoFile(path .. "HUD/Levels.lua")
if not XBOX_lev2 then
  DoFile(path .. "HUD/PainMenu.lua")
end
DoFile(path .. "HUD/MagicBoard.lua")
DoFile(path .. "HUD/Console.lua")
if EditorFiles then
  DoFile(path .. "Editor/EWayPoints.lua")
  DoFile(path .. "Editor/EFloors.lua")
end
DoFile(path .. "Editor/Editor.lua")
if loadfile(path .. "local.lua") then
  dofile(path .. "local.lua")
end
