function IShotgunFZ:OnPrecache()
  Cache:PrecacheActor("Shotgun.CWeapon")
end

function IShotgunFZ:OnInitTemplate()
  self._Synchronize = self.Synchronize
  self.Synchronize = nil
end

function IShotgunFZ:OnCreateEntity()
  ENTITY.EnableNetworkSynchronization(self._Entity, true, true)
  local param = "f"
  if self.Ammo.Shotgun > self.Ammo.IceBullets then
    param = "s"
  end
  ENTITY.SetSynchroString(self._Entity, "IShotgunFZ.CItem" .. ":" .. param)
  self:Client_OnCreateEntity(self._Entity, param)
end

function IShotgunFZ:Client_OnCreateEntity(entity, param)
  local e = ENTITY.Create(ETypes.Billboard, "Script", "IShotgunFZ")
  local tex = "HUD/weapons/ikona_freezer"
  if param == "s" then
    tex = "HUD/weapons/ikona_shell"
  end
  BILLBOARD.SetupCorona(e, 1, 0, 0, 0, 0, 0.25, 0, 0, 0, tex, Color:New(255, 255, 255, 0):Compose(), 4, true)
  ENTITY.SetPosition(e, 0, -0.7, 0)
  ENTITY.RegisterChild(entity, e, true, 0)
  WORLD.AddEntity(e)
end

function IShotgunFZ:OnTake(player)
  if not Cfg.WeaponsStay or not player.EnabledWeapons[self.SlotIndex] then
    self.TakeFX(player._Entity, self.Ammo.Shotgun, self.Ammo.IceBullets)
  end
  if Cfg.WeaponsStay then
    return true
  end
end

function IShotgunFZ:TakeFX(pe, aShotgun, aIceBullets)
  local player = EntityToObject[pe]
  local t = Templates["IShotgunFZ.CItem"]
  if player then
    player.EnabledWeapons[t.SlotIndex] = "Shotgun"
    player.Ammo.Shotgun = player.Ammo.Shotgun + aShotgun
    player.Ammo.IceBullets = player.Ammo.IceBullets + aIceBullets
    player:CheckMaxAmmo()
    if player == Player then
      player:Client_OnTakeWeapon(t.SlotIndex)
      player:PickupFX()
    end
  end
  t:SndEnt("pickup", pe)
end

Network:RegisterMethod("IShotgunFZ.TakeFX", NCallOn.ServerAndAllClients, NMode.Reliable, "euu")
