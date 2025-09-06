o.MagicNumber = 8

function o:OnInitTemplate()
  self:SetAIBrain()
  self._disableHits = true
end

function o:CustomOnRagdollCollision(x, y, z, nx, ny, nz, j, velocity_me, velocity_other)
  if velocity_me and velocity_other and velocity_other < velocity_me + 2 then
    AddPFX("but", 0.6, Vector:New(x, y, z))
    self:PlaySound("bodyfalls", nil, nil, nil, nil, x, y, z)
  end
end

function o:CustomOnDeathAfterRagdoll()
  MDL.RagdollSelfExplosion(self._Entity, self.Pos.X, self.Pos.Y, self.Pos.Z, self.SelfExplStr, 40)
end

function o:CustomOnDeath(he, x, y, z, obj, damage, type, nx, ny, nz)
  if self._immPFX then
    for i, v in self._immPFX, nil do
      PARTICLE.Die(v)
    end
  end
  self._immPFX = nil
  self:PlaySound("decon")
end

function o:CustomOnDamage(he, x, y, z, obj, damage, type, nx, ny, nz)
  if type == AttackTypes.StickyBomb then
    Game:Print("sg on damage")
    return false, 99999
  end
  if type == AttackTypes.Shotgun or type == AttackTypes.MiniGun or type == AttackTypes.Painkiller or type == AttackTypes.Rifle or type == AttackTypes.PainkillerRotor or type == AttackTypes.Shuriken then
    if nz then
      local q = Quaternion:New_FromNormal(nx, ny, nz)
      AddPFX("monsterweap_hitground", 0.2, Vector:New(x, y, z), q)
    end
    if z then
      self:PlaySound("SoundHitByBullet", nil, nil, nil, nil, x, y, z)
    end
  end
  if self._enabledRD then
    return true
  end
end

function o:Stomp(joint)
  local x, y, z = self:GetJointPos(joint)
  y = y - 4
  Game._EarthQuakeProc:Add(x, y, z, self.StompTimeOut, self.StompRange, self.CameraM, self.CameraM, 1)
  if debugMarek then
    DebugSphereX = x
    DebugSphereY = y
    DebugSphereZ = z
    DebugSphereRange = self.AiParams.explosionWhenWalkRange
  end
  WORLD.Explosion2(x, y, z, self.AiParams.explosionWhenfStreng, self.AiParams.explosionWhenWalkRange, nil, AttackTypes.Step, self.AiParams.explosionWhenWalkDamage)
  local j = MDL.GetJointIndex(self._Entity, joint)
  AddPFX("but", 0.6, Vector:New(x, y, z))
end

function o:CustomDelete()
  if not LEVEL_RELEASING then
    AddAction({
      {"Wait:5"},
      {
        "L:Lev:Respawn(a[1],a[2],a[3])"
      }
    }, nil, nil, self._orygPos.X, self._orygPos.Y, self._orygPos.Z)
  end
end

function o:OnConfuseEnemyLost()
  local brain = self._AIBrain
  brain._confuseEnemy = nil
  brain._lockedEnemy = nil
  for i, v in Actors, nil do
    if v._AIBrain and v.Health > 0 and v.Model ~= self.Model and v.AIenabled and v.Animation ~= "stuned" then
      brain._confuseEnemyTimer = 99999
      brain._confuseEnemy = v
      brain._forceUpdateVisibility = true
      brain._enemyLastSeenPoint.X = v._groundx
      brain._enemyLastSeenPoint.Y = v._groundy
      brain._enemyLastSeenPoint.Z = v._groundz
      Game:Print(self._Name .. " atakuje " .. v._Name)
      self:Stop()
      break
    end
  end
  if not brain._confuseEnemy then
    Game:Print(self._Name .. " nie atakuje nikogo ")
    self:OnDamage(99999, self, AttackTypes.StickyBomb)
  end
end

function o:HiT()
  local brain = self._AIBrain
  if brain._lastHitTime > brain._lastMissedTime or not self.AIenabled then
    self:AddPFX("hit")
  end
end

function o:Respawn()
  if not self._enabledRD and not self._ABdo then
    ENTITY.EnableDraw(self._Entity, true)
    self:EnableRagdoll(true, true)
    self.disableNoAnimDetection = true
    self._DontCheckFloors = true
    MDL.SetRagdollLinearDamping(self._Entity, 0.9)
    MDL.SetRagdollAngularDamping(self._Entity, 0.9)
    local vv = Vector:New(self:GetJointPos("ROOOT"))
    self._vv2 = Vector:New(self:GetJointPos("root"))
    self._vv2:Sub(vv.X, vv.Y, vv.Z)
    self._vectorz = {}
    for i = 0, 60 do
      local joint = i
      local a = MDL.GetJointName(self._Entity, i)
      if a ~= "<none>" then
        local x, y, z = MDL.GetRagdollJointPos(self._Entity, joint)
        self._vectorz[joint] = {}
        self._vectorz[joint].Pos = Vector:New(x, y, z)
        self._vectorz[joint].Pos:Sub(vv)
        self._vectorz[joint].Pos.Y = self._vectorz[joint].Pos.Y + self.MagicNumber
        self._vectorz[joint].RotDst = Quaternion:New(MDL.GetRagdollJointRotation(self._Entity, joint))
      end
    end
    self._oleAngle = self.angle
    self.uglyHackToForceAnimateRagdoll = self:BindFX("pinokio", 0.001, "root")
    self:ReleaseTimers()
    self.AIenabled = false
    MDL.SetBlendAlpha(self._Entity, 0)
    self:AddPFX("spawn")
  end
  self:ReleaseTimers()
end

function o:OnApply()
  if not self._skipShit then
    self._orygPos = Clone(self.Pos)
    self:ReleaseTimers()
    self:Respawn()
  end
end

function o:WakeUp()
  if not self._ABdo and not self.AIenabled then
    self._ABdo = 1
    self._timerUnGib = self.enableUnGib
    self._mode = 0
    MDL.SetMaterial(self._Entity, self.effect)
    self._alpha = 1
    self:PlaySound("con")
  end
end

function o:OnTick(delta)
  if self._alpha and self._alpha > 0 then
    self._alpha = self._alpha - delta * self.BlendOutSpeed
    if self._alpha <= 0 then
      self._alpha = 0
      MDL.SetMaterial(self._Entity, "")
    end
    MDL.SetBlendAlpha(self._Entity, self._alpha)
  end
  local brain = self._AIBrain
  if 0 < brain._lastHitTime and brain._lastHitTime > brain._lastMissedTime and 0 < self.Health then
    Game:Print(self._Name .. " walnal alastora")
    self:OnDamage(99999, self, AttackTypes.StickyBomb)
    return
  end
  if not self._ABdo then
  elseif self._ABdo == 1 then
    if self._booting then
      if self._enabledRD then
        self._enabledRD = nil
        MDL.EnableRagdoll(self._Entity, false)
        ENTITY.PO_Enable(self._Entity, true)
        self.Pos = Vector:New(self:GetJointPos("root"))
        self.Pos:Sub(self._vv2.X, self._vv2.Y, self._vv2.Z)
        self.Animation = "idle1"
        self.angle = self._oleAngle
        self._gibJoinMode = nil
        self._skipShit = true
        self:Apply()
        self._vectorz = nil
        self.disableNoAnimDetection = false
        self._immPFX = {}
        local p = self.s_SubClass.ParticlesDefinitions.forJoints
        for i, v in self.s_SubClass.jointsT, nil do
          table.insert(self._immPFX, self:BindFX(p.pfx, p.scale, v))
        end
      end
      self:SetAnimSpeed((self.enableUnGibStart - self._booting) / self.enableUnGibStart)
      self._booting = self._booting - delta
      if 0 > self._booting then
        self._booting = nil
        if debugMarek then
          Game:Print("end bootong")
        end
        self:SetAnimSpeed(1)
        self.AIenabled = true
        self._ABdo = 2
        self:OnConfuseEnemyLost()
      end
      return
    end
    if not self._gibJoinMode then
      if not self._timerUnGib then
        MsgBox(self._Name .. " nie ma ungib")
        return
      end
      self._timerUnGib = self._timerUnGib - delta
      if 1 > self._timerUnGib then
        local a = 0.5 + (1 - self._timerUnGib)
        MDL.SetRagdollLinearDamping(self._Entity, a)
      end
      if 0 > self._timerUnGib then
        self._mode = 0
        self._timerUnGib = self.enableUnGibReturn
        self._gibJoinMode = true
        self:PlaySound("reconstruct")
        local vv = Vector:New(self:GetJointPos("root"))
        local zn, idx = WPT.GetClosest(vv.X, vv.Y, vv.Z)
        if -1 < idx then
          vv.X, vv.Y, vv.Z = WPT.GetPosition(zn, idx)
        end
        for i, v in self._vectorz, nil do
          v.Pos:Add(vv.X, vv.Y, vv.Z)
        end
        for i = 0, 60 do
          local joint = i
          local a = MDL.GetJointName(self._Entity, i)
          if a ~= "<none>" then
            local x, y, z = MDL.GetRagdollJointPos(self._Entity, joint)
            self._vectorz[joint].v = Vector:New(x - self._vectorz[joint].Pos.X, y - self._vectorz[joint].Pos.Y, z - self._vectorz[joint].Pos.Z)
            self._vectorz[joint].RotSrc = Quaternion:New(MDL.GetRagdollJointRotation(self._Entity, joint))
            MDL.SetPinnedJoint(self._Entity, joint, true)
          end
        end
      end
    else
      local t = self._timerUnGib
      if 0 > self._timerUnGib then
        if self.s_SubClass.GibEmitters then
          for i, v in self.s_SubClass.GibEmitters, nil do
            local gibFX = self.s_SubClass.reverseGibFX
            if gibFX then
              self:BindFX(gibFX, 0.2, v[1], nil, nil, nil, v[3])
            end
          end
        end
        Game:Print("->boot")
        self._booting = self.enableUnGibStart
        self._timerUnGib = 0
        t = 0
      end
      for i = 0, 60 do
        local joint = i
        local a = MDL.GetJointName(self._Entity, i)
        if a ~= "<none>" then
          local v2 = Clone(self._vectorz[joint].v)
          local coe = self._timerUnGib / self.enableUnGibReturn
          local coe2 = 1 - (1 - coe) * (1 - coe)
          v2:MulByFloat(coe2)
          local pos = self._vectorz[joint].Pos
          MDL.SetJointPositionLowLevel(self._Entity, joint, pos.X + v2.X, pos.Y + v2.Y, pos.Z + v2.Z)
          self._qsrc = self._vectorz[joint].RotSrc
          self._qdst = self._vectorz[joint].RotDst
          self._qrot = 1 - t / self.enableUnGibReturn
          local qtemp = Quaternion:New(1, 0, 0, 0)
          local flip = false
          local coeff0, coeff1
          local qdot = self._qsrc.X * self._qdst.X + self._qsrc.Y * self._qdst.Y + self._qsrc.Z * self._qdst.Z + self._qsrc.W * self._qdst.W
          if qdot < 0 then
            flip = true
          end
          coeff0 = 1 - self._qrot
          coeff1 = self._qrot
          if flip then
            qtemp.X = self._qsrc.X * coeff0 - self._qdst.X * coeff1
            qtemp.Y = self._qsrc.Y * coeff0 - self._qdst.Y * coeff1
            qtemp.Z = self._qsrc.Z * coeff0 - self._qdst.Z * coeff1
            qtemp.W = self._qsrc.W * coeff0 - self._qdst.W * coeff1
          else
            qtemp.X = self._qsrc.X * coeff0 + self._qdst.X * coeff1
            qtemp.Y = self._qsrc.Y * coeff0 + self._qdst.Y * coeff1
            qtemp.Z = self._qsrc.Z * coeff0 + self._qdst.Z * coeff1
            qtemp.W = self._qsrc.W * coeff0 + self._qdst.W * coeff1
          end
          qtemp:Normalize()
          MDL.ApplyRotationToJoint(self._Entity, joint, qtemp.W, qtemp.X, qtemp.Y, qtemp.Z)
        end
      end
      self._timerUnGib = self._timerUnGib - delta
    end
  end
end
