function Stake:OnInitTemplate()
  self:ReplaceFunction("_Synchronize", "Synchronize")
  
  self:ReplaceFunction("Synchronize", "nil")
  self.BindedActorIndex = 0
end

function Stake:Update()
  if self.TimeToLive then
    if self.TimeToLive > 0 then
      self.TimeToLive = self.TimeToLive - 1
    else
      GObjects:ToKill(self)
    end
  end
end

function Stake:OnCreateEntity()
  ENTITY.EnableNetworkSynchronization(self._Entity, true, false, 2)
  ENTITY.SetSynchroString(self._Entity, "Stake.CItem")
  self:PO_Create(BodyTypes.Sphere, 0.001, ECollisionGroups.Noncolliding)
  ENTITY.RemoveFromIntersectionSolver(self._Entity)
  ENTITY.PO_SetMovedByExplosions(self._Entity, false)
  self:Client_OnCreateEntity(self._Entity)
  if self.ObjOwner.HasWeaponModifier then
    ENTITY.PO_SetMissile(self._Entity)
  else
    ENTITY.PO_SetMissile(self._Entity, MPProjectileTypes.Stake)
  end
end

function Stake:OnPrecache()
  Cache:PrecacheParticleFX("GrenadeSmoke")
  Cache:PrecacheParticleFX("stakeHitWall")
  Cache:PrecacheParticleFX("stakeflame")
  Cache:PrecacheItem("Grenade.CItem")
  Cache:PrecacheItem("stake_imp.CItem")
  Cache:PrecacheDecal("stake")
  Cache:PrecacheTrail("trail_kolek_combo")
  Cache:PrecacheSounds("actor/hellangel/hella-throw-molotov")
  Cache:PrecacheSounds("weapons/stake/stake_onfly-loop")
  Cache:PrecacheSounds("impacts/barrel-wood-fire-loop")
end

function Stake:Client_OnCreateEntity(entity)
  local t = ENTITY.Create(ETypes.Trail, "trail_kolek", "trailName")
  ENTITY.SetPosition(t, 0, 0, -1.2)
  ENTITY.AttachTrailToBones(entity, t)
  WORLD.AddEntity(t)
  BindSoundToEntity(entity, "weapons/stake/stake_onfly-loop", 3, 18, true, nil, nil, nil, nil, 0.1)
end

Stake.vlen = 1
Stake.ftime = 0.3

function Stake:Trace(ex, ey, ez, sx, sy, sz)
  local entity = ENTITY.GetPtrByIndex(self.BindedActorIndex)
  ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
  ENTITY.RemoveFromIntersectionSolver(entity)
  local b, d, tx, ty, tz, nx, ny, nz, he, e = WORLD.LineTrace(ex, ey, ez, sx, sy, sz)
  ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
  ENTITY.AddToIntersectionSolver(entity)
  return b, d, tx, ty, tz, nx, ny, nz, he, e
end

function Stake:Tick(delta)
  if not ENTITY.PO_IsEnabled(self._Entity) then
    return
  end
  local x, y, z = ENTITY.GetPosition(self._Entity)
  local vx, vy, vz, l = ENTITY.GetVelocity(self._Entity)
  local dx, dy, dz = vx / l, vy / l, vz / l
  if not self.r_BindedActor then
    if not self.combo then
      local s = Templates["StakeGunGL.CWeapon"]:GetSubClass()
      for i, o in GObjects.UpdateListItems, nil do
        if not o._collided and o.BaseObj == "Grenade.CItem" and Vector:New_FromEntity(o._Entity):Dist(x, y, z) < s.ComboCatchDistance then
          GObjects:ToKill(o)
          self:Combo()
        end
      end
    end
    self.BurnAfterTime = self.BurnAfterTime - delta
    if self.BurnAfterTime <= 0 and not self._burning and not self.combo then
      self._burning = true
      self.BurnFX(self._Entity)
    end
    if not self.ObjOwner.HasWeaponModifier then
      self.ftime = self.ftime + delta
      if not self.falling and self.ftime > 0.5 then
        ENTITY.PO_EnableGravity(self._Entity, true)
        local a = 0.35
        if self.combo then
          a = 0.7
        end
        ENTITY.SetAngularVelocity(self._Entity, dz * a, 0, -dx * a)
        self.falling = true
      end
    end
  end
  self.Rot:FromEntity(self._Entity)
  local x1, y1, z1 = self.Rot:TransformVector(0, 0, self.vlen)
  local sx, sy, sz = x, y, z
  local ex, ey, ez = x + x1, y + y1, z + z1
  if self._lastTraceStartPoint then
    sx, sy, sz = self._lastTraceStartPoint.X, self._lastTraceStartPoint.Y, self._lastTraceStartPoint.Z
  else
    self._lastTraceStartPoint = Vector:New(x, y, z)
  end
  self._lastTraceStartPoint:Set(x, y, z)
  local b, d, tx, ty, tz, nx, ny, nz, he, e = self:Trace(sx, sy, sz, ex, ey, ez)
  local cg = ENTITY.PO_GetCollisionGroup(e)
  if CheckStartGlass(he, tx, ty, tz, 0.3, vx, vy, vz) or cg == 7 or cg == 8 then
    return
  end
  if e then
    if self.combo then
      local s = Templates["StakeGunGL.CWeapon"]:GetSubClass()
      local grenade = CloneTemplate("Grenade.CItem")
      grenade._Entity = self._Entity
      grenade.ExplosionStrength = s.ComboExplosionStrength
      grenade.ExplosionRange = s.ComboExplosionRange
      grenade.Damage = s.ComboExplosionDamage
      grenade.ObjOwner = self.ObjOwner
      grenade.WMGasAmount = s.GrenadeWMGasAmount
      grenade.WMGasDamage = s.GrenadeWMGasDamage
      grenade.WMGasRange = s.GrenadeWMGasRange
      grenade.WMGasLifeTime = s.GrenadeWMGasLifeTime
      grenade:Explode()
      Templates["Stake.CItem"].OnHitSomething(self._Entity, e, 1)
      GObjects:ToKill(self)
      return
    end
    PlayLogicSound("RICOCHET", tx, ty, tz, 8, 16, Player)
    local obj = EntityToObject[e]
    if obj then
      if (obj._Class == "CActor" or obj._Class == "CPlayer") and not obj.stakeCanHitNotLinkedJoint then
        local joint = MDL.GetJointFromHavokBody(e, he)
        local cb = MDL.JointsLinked(e, joint, MDL.GetJointIndex(e, "root"))
        cb = cb or MDL.JointsLinked(e, joint, MDL.GetJointIndex(e, "k_sub_root"))
        if not cb and not obj.DontTestRootLink then
          local ohe = he
          PHYSICS.RemoveHavokBodyFromIS(ohe, true)
          b, d, tx, ty, tz, nx, ny, nz, he, e = self:Trace(ex, ey, ez, sx, sy, sz)
          PHYSICS.RemoveHavokBodyFromIS(ohe, false)
          if not (b and e) or not EntityToObject[e] then
            return
          end
          obj = EntityToObject[e]
        end
      end
      local d = self.Damage
      if self._burning then
        d = self.BurningDamage
      end
      if obj.OnDamage then
        obj:OnDamage(d, self.ObjOwner, AttackTypes.Stake, tx, ty, tz, nx, ny, nz, he)
      end
      if obj.bulletsFliesThru then
        return
      end
      if (obj._Class == "CActor" or obj._Class == "CPlayer") and obj._died then
        if self.r_BindedActor then
          Game:Print(self.r_BindedActor._Name)
        end
        if obj._gibbed then
          GObjects:ToKill(self)
          return
        end
        if obj._dontPinStake then
          RawCallMethod(CItem.DestroyItemFX, self._Entity, "Stake.CItem", 0)
          GObjects:ToKill(self)
          return
        end
        local range = 10
        if not obj.Pinned and not obj._pinnedByAI then
          PlaySound3D("impacts/stake-body" .. math.random(1, 2), tx, ty, tz, 9, 33)
          x, y, z = tx - dx * 0.5, ty - dy * 0.5, tz - dz * 0.5
          ENTITY.SetPosition(self._Entity, x, y, z)
        else
          range = 1.8
        end
        local hx, hy, hz = PHYSICS.GetHavokBodyPosition(he)
        self.ox, self.oy, self.oz = x - hx, y - hy, z - hz
        ENTITY.RemoveFromIntersectionSolver(e)
        local b, d, tx1, ty1, tz1, nx, ny, nz, he1, e1 = WORLD.LineTrace(tx, ty, tz, tx + dx * range, ty + dy * range, tz + dz * range)
        ENTITY.AddToIntersectionSolver(e)
        if b and ENTITY.IsFixedMesh(e1) then
          ENTITY.SetVelocity(self._Entity, vx / 2, vy / 2, vz / 2)
          self.r_BindedActor = obj
          self.BindedActorIndex = ENTITY.GetIndex(e)
          self.he = he
          self.vlen = self.vlen + 0.3
          if obj.Pinned then
            WORLD.HitPhysicObject(he, tx, ty, tz, dx * 500, dy * 500, dz * 500)
          end
          return
        end
      end
    end
    local mode = 0
    ENTITY.PO_Enable(self._Entity, false)
    if obj and (obj._Class == "CActor" or obj._Class == "CPlayer") then
      ENTITY.SetPosition(self._Entity, tx, ty, tz)
    else
      ENTITY.SetPosition(self._Entity, tx - dx / 2, ty - dy / 2, tz - dz / 2)
    end
    if self.r_BindedActor then
      if self._setVel then
        local x, y, z = ENTITY.GetPosition(self._Entity)
        PHYSICS.SetHavokBodyPosition(self.he, x + self.ox, y + self.oy, z + self.oz)
      end
      PHYSICS.PinHavokBody(self.he)
      self.r_BindedActor.Pinned = true
      PlaySound3D("weapons/stake/stake_hit" .. math.random(1, 2), tx, ty, tz, 12)
    end
    if obj and (obj._Class == "CActor" or obj._Class == "CPlayer") and not obj._died then
      local ib = self.EnemyThrowBack
      local iu = self.EnemyThrowUp
      if not (obj.NeverMove or obj._disableHits) or 0 >= obj.Health then
        ENTITY.PO_Hit(e, tx, ty, tz, dx * ib, dy * ib + iu, dz * ib)
        if obj._Class == "CPlayer" then
          ENTITY.PO_SetPlayerShocked(e)
        end
      end
      mode = 1
    else
      ENTITY.PO_Remove(self._Entity)
      local joint = MDL.GetJointFromHavokBody(e, he)
      ENTITY.ComputeChildMatrix(self._Entity, e, joint)
      ENTITY.RegisterChild(e, self._Entity, true, joint)
    end
    Templates["Stake.CItem"].OnHitSomething(self._Entity, e, mode)
    GObjects:ToKill(self, true)
    if mode == 1 then
      ENTITY.Release(self._Entity)
    else
      ENTITY.SetTimeToDie(self._Entity, 3)
    end
    WORLD.HitPhysicObject(he, tx, ty, tz, dx * 800, FRand(1, 700), dz * 800)
    return
  end
  if self.r_BindedActor then
    local entity = ENTITY.GetPtrByIndex(self.BindedActorIndex)
    if not entity then
      GObjects:ToKill(self)
      return
    else
      local obj = EntityToObject[entity]
      if obj and (obj.Pinned or obj._pinnedByAI) then
      else
        MDL.ApplyVelocitiesToAllJoints(entity, vx * 0.7, vy * 0.7, vz * 0.7, 0, 0, 0)
        PHYSICS.SetHavokBodyPosition(self.he, x + self.ox, y + self.oy, z + self.oz)
        self._setVel = true
      end
    end
  end
end

function Stake:OnHitSomething(se, e, mode)
  if not se then
    return
  end
  if mode == 1 then
    RawCallMethod(CItem.DestroyItemFX, se, "Stake.CItem", 0)
  else
    ENTITY.UnregisterAllChildren(se, ETypes.Trail)
    ENTITY.KillAllChildrenByName(se, "weapons/stake/stake_onfly-loop")
    if ENTITY.KillAllChildrenByName(se, "stakeflame") then
      local smokefx = AddPFX("GrenadeSmoke", 1)
      PARTICLE.SetParentOffset(smokefx, 0, 0, 0.4)
      ENTITY.RegisterChild(se, smokefx)
    end
  end
  if e then
    if ENTITY.IsFixedMesh(e) then
      local x, y, z = ENTITY.GetPosition(se)
      local rot = Quaternion:New_FromEntity(se)
      local x1, y1, z1 = rot:TransformVector(0, 0, -0.4)
      local x2, y2, z2 = rot:TransformVector(0, 0, 0.8)
      PlaySound3D("impacts/stake-default" .. math.random(1, 5), x, y, z, 12, 36, false)
      ENTITY.RemoveFromIntersectionSolver(se)
      local b, d, tx, ty, tz, nx, ny, nz, he, e = ENTITY.PO_LineTrace(e, x + x1, y + y1, z + z1, x + x2, y + y2, z + z2)
      if b then
        local px, py, pz = tx + nx * 0.3, ty + ny * 0.3, tz + nz * 0.3
        if e and mode == 0 then
          ENTITY.SpawnDecal(e, "stake", tx, ty, tz, nx, ny, nz)
        end
        local r = Quaternion:New_FromNormal(nx, ny, nz)
        AddPFX("stakeHitWall", 0.25, Vector:New(px, py, pz), r)
      end
    else
      local obj = EntityToObject[e]
      if obj and obj.Health and (0 < obj.Health or obj._enabledRD or obj._gibbed) then
        if obj._Class == "CActor" and obj._enabledRD then
          PlaySound3D("impacts/stake-body" .. math.random(1, 2), x, y, z, 12, 36, false)
        elseif obj.s_SubClass and obj.s_SubClass.SoundsDefinitions and obj.s_SubClass.SoundsDefinitions.SoundHitByBullet then
          if obj.s_SubClass.SoundsDefinitions.SoundHitByBullet.samples[1] == "bullet-metal" then
            PlaySound3D("impacts/stake-shield" .. math.random(1, 3), x, y, z, 12, 36, false)
          elseif not obj.SoundHitByBulletMiniGunOnly then
            obj:PlaySound("SoundHitByBullet")
          end
        else
          PlaySound3D("impacts/stake-default" .. math.random(1, 5), x, y, z, 12, 36, false)
        end
      end
    end
  end
end

Network:RegisterMethod("Stake.OnHitSomething", NCallOn.AllClients, NMode.Reliable, "eeb")

function Stake:BurnFX(se)
  local x, y, z = ENTITY.GetPosition(se)
  local fxFire = AddPFX("stakeflame", 0.25)
  ENTITY.RegisterChild(se, fxFire)
  PARTICLE.SetParentOffset(fxFire, 0, 0, 1)
  BindSoundToEntity(se, "actor/hellangel/hella-throw-molotov", 3, 18)
  BindSoundToEntity(se, "impacts/barrel-wood-fire-loop", 3, 18, true, nil, nil, nil, nil, 0.1)
end

Network:RegisterMethod("Stake.BurnFX", NCallOn.AllClients, NMode.Reliable, "e")

function Stake:_EditRender()
  self.Rot:FromEntity(self._Entity)
  local x, y, z = ENTITY.GetPosition(self._Entity)
  local x1, y1, z1 = self.Rot:TransformVector(0, 0, 1)
  local x2, y2, z2 = self.Rot:TransformVector(0, 0, 0)
  R3D.RenderBox(x + x1 - 0.1, y + y1 - 0.1, z + z1, x + x1 + 0.1, y + y1 + 0.1, z + z1 + 0.1, 2222)
  R3D.RenderBox(x + x2 - 0.1, y + y2 - 0.1, z + z2, x + x2 + 0.1, y + y2 + 0.1, z + z2 + 0.1, 1112)
end

function Stake:Combo()
  self.combo = true
  local g = ENTITY.Create(ETypes.Mesh, "../Data/Items/granat.dat", "polySurfaceShape234", 6)
  local rot = Quaternion:New_FromEuler(-math.pi / 2, 0, 0)
  WORLD.AddEntity(g)
  rot:ToEntity(g)
  ENTITY.SetPosition(g, 0, 0, 9)
  ENTITY.RegisterChild(self._Entity, g, true)
  ENTITY.UnregisterAllChildren(self._Entity, ETypes.Trail)
  local t = ENTITY.Create(ETypes.Trail, "trail_kolek_combo", "trailName")
  ENTITY.SetPosition(t, 0, 0, -1.2)
  ENTITY.AttachTrailToBones(self._Entity, t)
  WORLD.AddEntity(t)
  local t = Templates["StakeGunGL.CWeapon"]
  t:SndEnt("combo_shot", self._Entity)
end
