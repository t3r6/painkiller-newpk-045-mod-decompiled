function BoltStick:OnInitTemplate()
  self:ReplaceFunction("_Synchronize", "Synchronize")
  
  self:ReplaceFunction("Synchronize", "nil")
end

function BoltStick:Update()
  if self.TimeToLive then
    if self.TimeToLive > 0 then
      self.TimeToLive = self.TimeToLive - 1
    else
      GObjects:ToKill(self)
    end
  end
end

function BoltStick:OnCreateEntity()
  ENTITY.EnableNetworkSynchronization(self._Entity, true, false, 2)
  self:PO_Create(BodyTypes.FromMesh, nil, ECollisionGroups.Noncolliding)
  ENTITY.RemoveFromIntersectionSolver(self._Entity)
  ENTITY.PO_SetMovedByExplosions(self._Entity, false)
  local param = ""
  if self.ObjOwner.HasWeaponModifier then
    param = "w"
  end
  self:Client_OnCreateEntity(self._Entity, param)
  ENTITY.SetSynchroString(self._Entity, "BoltStick.CItem" .. ":" .. param)
  ENTITY.PO_SetMissile(self._Entity)
end

function BoltStick:OnPrecache()
  Cache:PrecacheParticleFX("GrenadeSmoke")
  Cache:PrecacheParticleFX("stakeHitWall")
  Cache:PrecacheParticleFX("stakeflame")
  Cache:PrecacheItem("Grenade.CItem")
  Cache:PrecacheItem("stake_imp.CItem")
  Cache:PrecacheDecal("boltstick")
  Cache:PrecacheParticleFX("bomb_glow")
  Cache:PrecacheTrail("trail_kolek_combo")
  Cache:PrecacheSounds("actor/hellangel/hella-throw-molotov")
  Cache:PrecacheSounds("weapons/stake/stake_onfly-loop")
  Cache:PrecacheSounds("impacts/barrel-wood-fire-loop")
end

function BoltStick:Client_OnCreateEntity(entity, param)
  BindSoundToEntity(entity, "weapons/stake/stake_onfly-loop", 3, 18, true, nil, nil, nil, nil, 0.1)
  local t = ENTITY.Create(ETypes.Trail, "trail_kolek", "trailName")
  ENTITY.SetPosition(t, 0, 0, -1)
  ENTITY.AttachTrailToBones(entity, t)
  WORLD.AddEntity(t)
  if param == "w" then
    local fxFire = AddPFX("stakeflame", 0.25)
    ENTITY.RegisterChild(entity, fxFire)
    PARTICLE.SetParentOffset(fxFire, 0, 0, -1)
    BindSoundToEntity(entity, "actor/hellangel/hella-throw-molotov", 3, 18)
    BindSoundToEntity(entity, "impacts/barrel-wood-fire-loop", 3, 18, true, nil, nil, nil, nil, 0.1)
  end
end

BoltStick.vlen = 0.8
BoltStick.ftime = 0.3

function BoltStick:Trace(ex, ey, ez, sx, sy, sz)
  ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
  if self.r_BindedActor then
    ENTITY.RemoveFromIntersectionSolver(self.r_BindedActor._Entity)
  end
  local b, d, tx, ty, tz, nx, ny, nz, he, e = WORLD.LineTrace(ex, ey, ez, sx, sy, sz)
  ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
  if self.r_BindedActor then
    ENTITY.RemoveFromIntersectionSolver(self.r_BindedActor._Entity)
  end
  return b, d, tx, ty, tz, nx, ny, nz, he, e
end

function BoltStick:Tick(delta)
  if not ENTITY.PO_IsEnabled(self._Entity) then
    return
  end
  local x, y, z = ENTITY.GetPosition(self._Entity)
  local vx, vy, vz, l = ENTITY.GetVelocity(self._Entity)
  local dx, dy, dz = vx / l, vy / l, vz / l
  self.Rot:FromEntity(self._Entity)
  local x1, y1, z1 = self.Rot:TransformVector(0, 0, self.vlen)
  local sx, sy, sz = x, y, z
  local ex, ey, ez = x + x1, y + y1, z + z1
  if self._lastTraceStartPoint then
    if Dist3D(ex, ey, ez, self._lastTraceStartPoint.X, self._lastTraceStartPoint.Y, self._lastTraceStartPoint.Z) > Dist3D(ex, ey, ez, sx, sy, sz) then
      sx, sy, sz = self._lastTraceStartPoint.X, self._lastTraceStartPoint.Y, self._lastTraceStartPoint.Z
    end
  else
    self._lastTraceStartPoint = Vector:New(x, y, z)
  end
  self._lastTraceStartPoint:Set(ex, ey, ez)
  local b, d, tx, ty, tz, nx, ny, nz, he, e = self:Trace(sx, sy, sz, ex, ey, ez)
  local cg = ENTITY.PO_GetCollisionGroup(e)
  if CheckStartGlass(he, tx, ty, tz, 0.3, vx, vy, vz) or cg == 7 or cg == 8 then
    return
  end
  if not self.combo then
    local s = Templates["BoltGunHeater.CWeapon"]:GetSubClass()
    for i, o in GObjects.UpdateListItems, nil do
      if not o._collided and o.BaseObj == "HeaterBomb.CItem" and Vector:New_FromEntity(o._Entity):Dist(x, y, z) < s.ComboCatchDistance then
        GObjects:ToKill(o)
        self.combo = true
        self:Combo()
      end
    end
  end
  if e then
    if self.combo then
      local s = Templates["BoltGunHeater.CWeapon"]:GetSubClass()
      local bomb = CloneTemplate("HeaterBomb.CItem")
      bomb._Entity = self._Entity
      bomb.ExplosionStrength = s.ComboExplosionStrength
      bomb.ExplosionRange = s.ComboExplosionRange
      bomb.Damage = s.ComboExplosionDamage
      bomb.ObjOwner = self.ObjOwner
      bomb:Explode()
      self.OnHitSomething(self._Entity, e, 1)
      GObjects:ToKill(self)
      return
    end
    PlayLogicSound("RICOCHET", tx, ty, tz, 8, 16, Player)
    local obj = EntityToObject[e]
    if obj and not self.r_BindedActor then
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
      if obj.OnDamage then
        obj:OnDamage(d, self.ObjOwner, AttackTypes.BoltStick, tx, ty, tz, nx, ny, nz, he)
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
          RawCallMethod(CItem.DestroyItemFX, self._Entity, "BoltStick.CItem", 0)
          GObjects:ToKill(self)
          return
        end
        local range = 8
        if not obj.Pinned and not obj._pinnedByAI then
          PlaySound3D("impacts/stake-body" .. math.random(1, 2), tx, ty, tz, 9, 33)
          x, y, z = tx - dx * 0.35, ty - dy * 0.35, tz - dz * 0.35
          ENTITY.SetPosition(self._Entity, x, y, z)
        else
          range = 1.5
        end
        local hx, hy, hz = PHYSICS.GetHavokBodyPosition(he)
        self.ox, self.oy, self.oz = x - hx, y - hy, z - hz
        ENTITY.RemoveFromIntersectionSolver(e)
        local b, d, tx1, ty1, tz1, nx, ny, nz, he1, e1 = WORLD.LineTrace(tx, ty, tz, tx + dx * range, ty + dy * range, tz + dz * range)
        ENTITY.AddToIntersectionSolver(e)
        if b and ENTITY.IsFixedMesh(e1) then
          self.r_BindedActor = obj
          self.he = he
          if not self.r_BindedActor.Pinned and not obj[he] then
            obj[he] = true
            self._moveActor = true
          else
          end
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
    if self.r_BindedActor and ENTITY.IsFixedMesh(e) then
      if self._moveActor then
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
    self.OnHitSomething(self._Entity, e, mode)
    GObjects:ToKill(self, true)
    if mode == 1 then
      ENTITY.Release(self._Entity)
    else
      ENTITY.SetTimeToDie(self._Entity, 3)
    end
    if not obj or not self._moveActor then
      WORLD.HitPhysicObject(he, tx, ty, tz, dx * 200, FRand(1, 200), dz * 200)
    end
    return
  end
  if self.r_BindedActor then
    local entity = ENTITY.GetPtrByIndex(self.r_BindedActor._Entity)
    if not entity then
      GObjects:ToKill(self)
      return
    elseif not self.r_BindedActor.Pinned and self._moveActor then
      MDL.ApplyVelocitiesToAllJoints(entity, vx * 0.8, vy * 0.8, vz * 0.8, 0, 0, 0)
      PHYSICS.SetHavokBodyPosition(self.he, x + self.ox, y + self.oy, z + self.oz)
    end
  end
end

function BoltStick:OnHitSomething(se, e, mode)
  if not se then
    return
  end
  if mode == 1 then
    RawCallMethod(CItem.DestroyItemFX, se, "BoltStick.CItem", 0)
  else
    ENTITY.UnregisterAllChildren(se, ETypes.Trail)
    ENTITY.KillAllChildrenByName(se, "weapons/stake/stake_onfly-loop")
    ENTITY.KillAllChildrenByName(se, "impacts/barrel-wood-fire-loop")
    if ENTITY.KillAllChildrenByName(se, "stakeflame") then
      local smokefx = AddPFX("GrenadeSmoke", 1)
      PARTICLE.SetParentOffset(smokefx, 0, 0, -1)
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
          ENTITY.SpawnDecal(e, "boltstick", tx, ty, tz, nx, ny, nz)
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

Network:RegisterMethod("BoltStick.OnHitSomething", NCallOn.AllClients, NMode.Reliable, "eeb")

function BoltStick:EditRender()
  self.Rot:FromEntity(self._Entity)
  local x, y, z = ENTITY.GetWorldPosition(self._Entity)
  local x1, y1, z1 = self.Rot:TransformVector(0, 0, self.vlen)
  R3D.RenderBox(x + x1 - 0.1, y + y1 - 0.1, z + z1, x + x1 + 0.1, y + y1 + 0.1, z + z1 + 0.1, 2222)
end

function BoltStick:Combo()
  local g = ENTITY.Create(ETypes.Mesh, "../Data/Items/ball.dat", "ballShape11", 2)
  local rot = Quaternion:New_FromEuler(-math.pi / 2, 0, 0)
  WORLD.AddEntity(g)
  rot:ToEntity(g)
  ENTITY.SetPosition(g, 0, 0, 9)
  ENTITY.RegisterChild(self._Entity, g, true)
  local glow = AddPFX("bomb_glow", 0.2)
  ENTITY.RegisterChild(g, glow)
  PARTICLE.SetParentOffset(glow, 0, 0, 0, nil, 0.2, 0.2, 0.2)
  ENTITY.UnregisterAllChildren(self._Entity, ETypes.Trail)
  local t = ENTITY.Create(ETypes.Trail, "player_eye", "trailName")
  ENTITY.SetPosition(t, 0, 0, -1.2)
  ENTITY.AttachTrailToBones(self._Entity, t)
  WORLD.AddEntity(t)
  local t = Templates["StakeGunGL.CWeapon"]
  t:SndEnt("combo_shot", self._Entity)
end
