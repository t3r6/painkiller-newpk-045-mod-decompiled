aGameStates = {
  WarmUp = 1,
  Counting = 2,
  Playing = 3,
  Finished = 4
}
aMPCfg = {
  GameMode = "Free For All",
  GameState = GameStates.Finished,
  TeamDamage = true,
  AllowBrightskins = true,
  FragLimit = 0,
  TimeLimit = 0,
  CaptureLimit = 0,
  LMSLives = 5,
  ClientConsoleLockdown = false
}
aMPGameRules = {
  ["Free For All"] = {
    StartState = GameStates.Counting,
    AutoRespawnAfterCountdown = false,
    Teams = false
  },
  Voosh = {
    StartState = GameStates.Counting,
    AutoRespawnAfterCountdown = false,
    Teams = false
  },
  ["The Light Bearer"] = {
    StartState = GameStates.Counting,
    AutoRespawnAfterCountdown = false,
    Teams = false
  }
}

function Rocket:OnCreateEntity()
  ENTITY.EnableNetworkSynchronization(self._Entity, true, false, 2)
  ENTITY.SetSynchroString(self._Entity, "Rocket.CItem")
  self:PO_Create(BodyTypes.Sphere, 0.001, ECollisionGroups.Particles)
  ENTITY.EnableCollisions(self._Entity, true, 0, 0)
  ENTITY.PO_SetMovedByExplosions(self._Entity, false)
  ENTITY.RemoveFromIntersectionSolver(self._Entity)
  ENTITY.PO_EnableGravity(self._Entity, false)
  self._time = 0
  self._lPos = Vector:New(self.Pos)
  self._StartPos = Vector:New(self.Pos)
  ENTITY.PO_SetMissile(self._Entity)
  self:Client_OnCreateEntity(self._Entity)
end

function Rocket:Client_OnCreateEntity(entity)
  local e = ENTITY.Create(ETypes.Trail, "trail_grenade", "trailName")
  ENTITY.AttachTrailToBones(entity, e)
  WORLD.AddEntity(e)
  BindSoundToEntity(entity, "weapons/machinegun/rl-flyingnoise-loop", 3, 18, true, nil, nil, nil, nil, 0.3, 0.4)
end

function Rocket:Client_OnCreatePO(entity, po)
  if Game.GMode == GModes.MultiplayerClient then
    ENTITY.PO_SetCollisionGroup(entity, ECollisionGroups.Noncolliding)
  end
end

function Rocket:OnPrecache()
  Cache:PrecacheActor("FX_rexplode.CActor")
  Cache:PrecacheParticleFX("RocketSmoke")
  Cache:PrecacheItem("KamykWybuchRakieta.CItem")
  Cache:PrecacheDecal("rockethole")
  Cache:PrecacheTrail("trail_grenade")
end

function Rocket:Update()
  self.Timeout = self.Timeout - 1
  if self.Timeout <= 0 then
    self:OnCollision(self.Pos.X, self.Pos.Y, self.Pos.Z, 0, -1, 0)
  end
end

function Rocket:Tick(delta)
  self._time = self._time + delta
  local x, y, z = ENTITY.GetPosition(self._Entity)
  local vx, vy, vz, vl = ENTITY.GetVelocity(self._Entity)
  ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
  ENTITY.RemoveFromIntersectionSolver(self._Entity)
  local b, d, lx, ly, lz, nx, ny, nz, he, e = WORLD.LineTrace(self._lPos.X, self._lPos.Y, self._lPos.Z, x, y, z)
  ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
  ENTITY.AddToIntersectionSolver(self._Entity)
  self._lPos:Set(x, y, z)
  if b then
    local cg = ENTITY.PO_GetCollisionGroup(e)
    if not CheckStartGlass(he, lx, ly, lz, 0.3, vx, vy, vz) and cg ~= 7 and cg ~= 8 then
      self:OnCollision(lx, ly, lz, nx, ny, nz, e)
    end
  end
end

function Rocket:OnCollision(x, y, z, nx, ny, nz, e, h_me, h_other, vx, vy, vz, vl)
  if not vx then
    vx, vy, vz = ENTITY.GetVelocity(self._Entity)
  end
  if 0 < vx * nx + vy * ny + vz * nz then
    nx = -nx
    ny = -ny
    nz = -nz
  end
  local obj = EntityToObject[e]
  local factorY = 0.9
  if MPCfg.GameMode == "People Can Fly" then
    self.ExplosionRange = 4.5
    self.ExplosionStrength = self.ExplosionStrength * 0.5
    factorY = 5
    local d = self._StartPos:Dist(x, y, z)
    self.Damage = self.Damage * d * d / 33
    if obj and obj._Class == "CPlayer" then
      obj._score = 1
      if 6 < d then
        obj._score = 2
      end
      if 16 < d then
        obj._score = 3
      end
      if 23 < d then
        obj._score = 5
      end
      if 30 < d then
        obj._score = 10
      end
    end
  end
  local crazyfactor = 1 + math.abs(vy) / 40 * 0.23
  self.ExplosionStrength = 3150
  crazyfactor = math.pow(crazyfactor, 5.2)
  if MPCfg.GameMode == "People Can Fly" then
    self.ExplosionRange = 4.5
    self.ExplosionStrength = 3150 * 0.5
    Explosion(x, y, z, self.ExplosionStrength / crazyfactor, self.ExplosionRange, self.ObjOwner.ClientID, AttackTypes.Rocket, self.Damage, crazyfactor * 5)
  else
    Explosion(x, y, z, self.ExplosionStrength / crazyfactor, self.ExplosionRange, self.ObjOwner.ClientID, AttackTypes.Rocket, self.Damage, crazyfactor)
  end
  if self.ObjOwner.HasQuad then
    self.ExplosionStrength = self.ExplosionStrength * 1.2
  end
  local obj = EntityToObject[e]
  if obj and not obj._ToKill and obj.OnDamage then
    obj:OnDamage(self.Damage, self.ObjOwner, AttackTypes.Rocket, x, y, z)
    if obj.bulletsFliesThru then
      return
    end
    obj._GotInstantExplosion = Game.Counter
  end
  ENTITY.EnableCollisions(self._Entity, false)
  ENTITY.RemoveFromIntersectionSolver(self._Entity)
  ENTITY.PO_Enable(self._Entity, false)
  self.ExplosionFX(self._Entity, x, y, z, nx, ny, nz)
  GObjects:ToKill(self)
end

function Rocket:ExplosionFX(entity, x, y, z, nx, ny, nz)
  ENTITY.EnableDraw(entity, false)
  local vx, vy, vz = ENTITY.GetVelocity(entity)
  local b, d, dx, dy, dz, dnx, dny, dnz, he, e = WORLD.LineTrace(x, y, z, x - nx, y - ny, z - nz)
  if b and e and not EntityToObject[e] then
    ENTITY.SpawnDecal(e, "rockethole", dx, dy, dz, dnx, dny, dnz)
  end
  SOUND.Play3D("weapons/machinegun/rocket_hit", x, y, z, 30, 200)
  local r = Quaternion:New_FromNormal(nx, ny, nz)
  if MPCfg.GameMode == "People Can Fly" then
    AddObject("FX_rexplodePCF.CActor", 1, Vector:New(x, y, z), r, true)
  elseif Cfg.Explosions then
    AddObject("FX_rexplode.CActor", 1, Vector:New(x, y, z), r, true)
  end
  local lx, ly, lz = x + nx * 2, y + ny * 2, z + nz * 2
  if Game._EarthQuakeProc then
    local g = Templates["Grenade.CItem"]
    Game._EarthQuakeProc:Add(x, y, z, 5, g.ExplosionCamDistance, g.ExplosionCamMove, g.ExplosionCamRotate, false)
  end
end

Network:RegisterMethod("Rocket.ExplosionFX", NCallOn.AllClients, NMode.Reliable, "effffff")
