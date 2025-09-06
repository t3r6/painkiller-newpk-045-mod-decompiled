function Leper_monk:OnInitTemplate()
  self:SetAIBrain()
  
  self._AIBrain._lastThrowTime = FRand(-3, 3)
end

function Leper_monk:OnPrecache()
  Cache:PrecacheParticleFX(self.AiParams.ragdollThrowFX)
  Cache:PrecacheParticleFX(self.AiParams.bindedRagdollFX.name)
end

function Leper_monk:CustomOnDeath()
  if self._rtfx then
    PARTICLE.Die(self._rtfx)
    self._rtfx = nil
  end
  ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
  local brain = self._AIBrain
  if brain.Objhostage2 then
    MDL.SetPinnedJoint(brain.Objhostage2._Entity, brain._JointH, false)
    brain.Objhostage2._locked = nil
    brain.Objhostage2._pinnedByAI = nil
    brain.Objhostage2 = nil
    if self._bindedRagdollFX then
      for i, v in self._bindedRagdollFX, nil do
        PARTICLE.Die(v)
      end
      self._bindedRagdollFX = nil
    end
    if self._bindedRagdollSound then
      local e = ENTITY.GetPtrByIndex(self._bindedRagdollSound)
      if e then
        ENTITY.Release(e)
      end
      self._bindedRagdollSound = nil
    end
  end
end

function Leper_monk:CustomOnGib()
  if self._AIBrain._throwed then
    MDL.SetMeshVisibility(self._Entity, "polySurfaceShape991", false)
    MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "br1"), false)
  end
end

function Leper_monk:GetThrowItemRotation()
  local q = Quaternion:New()
  q:FromEuler(0, -self.angle - math.pi / 2, math.pi / 2)
  self._AIBrain._throwed = true
  return q
end

function Leper_monk:Take()
  local brain = self._AIBrain
  if brain.Objhostage2 then
    local aiParams = self.AiParams
    local x, y, z = self:GetJointPos(aiParams.holdJointSrc)
    local x2, y2, z2 = brain.Objhostage2:GetJointPos(aiParams.holdJointDst)
    brain._JointH = MDL.GetJointIndex(brain.Objhostage2._Entity, aiParams.holdJointDst)
    if brain._JointH > 0 then
      if debugMarek then
        self.DEBUGl4 = x
        self.DEBUGl5 = y
        self.DEBUGl6 = z
        self.DEBUGl1 = x2
        self.DEBUGl2 = y2
        self.DEBUGl3 = z2
      end
      MDL.SetRagdollLinearDamping(brain.Objhostage2._Entity, aiParams.hostagesRagdollDamping)
      MDL.SetRagdollAngularDamping(brain.Objhostage2._Entity, aiParams.hostagesRagdollDamping)
      MDL.ApplyVelocitiesToAllJoints(brain.Objhostage2._Entity, 0, 0, 0, 0, 0, 0)
      MDL.SetPinnedJoint(brain.Objhostage2._Entity, brain._JointH, true)
      MDL.SetPinned(brain.Objhostage2._Entity, true)
      self._test = true
      if self.AiParams.rotateRagdollToPlayer then
        local v = Vector:New(Player._groundx - x2, Player._groundy - y2, Player._groundz - z2)
        v:Normalize()
        local angle = math.atan2(v.X, v.Z)
        if aiParams.throwRagdollRotationInterpolation then
          self._qsrc = Quaternion:New(MDL.GetJointRotation(brain.Objhostage2._Entity, brain._JointH))
          self._qdst = Quaternion:New_FromEuler(0, angle, 0)
          self._qrot = 0
        else
          self._angleRagdoll = angle
          MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, 0, angle, 0)
        end
      elseif aiParams.throwRagdollRotationInterpolation then
        self._qsrc = Quaternion:New(MDL.GetJointRotation(brain.Objhostage2._Entity, brain._JointH))
        self._qdst = Quaternion:New(1, 0, 0, 0)
        self._qrot = 0
      else
        MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, 1, 0, 0, 0)
      end
      self._holdBastardPos = Vector:New(x2, y2, z2)
      self._bindedRagdollFX = {}
      if aiParams.bindedRagdollFX and brain.Objhostage2.s_SubClass.DeathJoints then
        for i, v in brain.Objhostage2.s_SubClass.DeathJoints, nil do
          local fx = brain.Objhostage2:BindFX(aiParams.bindedRagdollFX.name, aiParams.bindedRagdollFX.scale, v)
          table.insert(self._bindedRagdollFX, fx)
        end
        local snd
        snd, self._bindedRagdollSound = brain.Objhostage2:BindSound("actor/leper_monk/lepper-charm-loop", 5, 20, true, MDL.GetJointIndex(brain.Objhostage2._Entity, "root"))
        local sndPtr = SND.GetSound3DPtr(snd)
        SOUND3D.SetVolume(sndPtr, 0, 0)
        SOUND3D.SetVolume(sndPtr, 100, 2)
      end
      brain.Objhostage2._pinnedByAI = true
    else
      brain.Objhostage2._locked = nil
      brain.Objhostage2 = nil
    end
  end
end

function Leper_monk:OnTick(delta)
  if not self.AIenabled then
    return
  end
  if self._holdBastardPos then
    local brain = self._AIBrain
    local aiParams = self.AiParams
    MDL.ApplyPositionToJoint(brain.Objhostage2._Entity, brain._JointH, self._holdBastardPos.X, self._holdBastardPos.Y, self._holdBastardPos.Z)
    self._holdBastardPos.Y = self._holdBastardPos.Y + delta * aiParams.ragdollLiftSpeed
    if aiParams.throwRagdollRotationInterpolation then
      if aiParams.ragdollLiftRotationSpeed then
        self._qrot = self._qrot + delta * aiParams.ragdollLiftRotationSpeed
      end
      if self._qrot < 1 then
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
        MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, qtemp.W, qtemp.X, qtemp.Y, qtemp.Z)
      else
        MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, self._qdst.W, self._qdst.X, self._qdst.Y, self._qdst.Z)
      end
    elseif aiParams.rotateRagdollToPlayer then
      MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, 0, self._angleRagdoll, 0)
    else
      MDL.ApplyRotationToJoint(brain.Objhostage2._Entity, brain._JointH, 1, 0, 0, 0)
    end
    if self._test then
      MDL.SetPinned(brain.Objhostage2._Entity, false)
      MDL.SetPinnedJoint(brain.Objhostage2._Entity, brain._JointH, true)
      self._test = false
    end
  end
end

Leper_monk._CustomAiStates = {}
Leper_monk._CustomAiStates.throwCorpse = {
  name = "throwCorpse",
  delayRandom = FRand(0, 1)
}

function Leper_monk._CustomAiStates.throwCorpse:OnInit(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  actor:Stop()
  actor:SetAnim("trupami_rzut", false)
  actor._rtfx = actor:BindFX(aiParams.ragdollThrowFX, aiParams.ragdollThrowFXScale, "dlo_lewa_root")
  actor._disableHits = true
  self.active = true
  if brain.Objhostage2 then
    brain.Objhostage2.enableGibWhenHPBelow = nil
  end
end

function Leper_monk._CustomAiStates.throwCorpse:OnUpdate(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  if self._animating then
    if not actor._isAnimating or actor.Animation ~= self._animating then
      self.active = false
      self._animating = nil
    end
    return
  end
  if brain.Objhostage2 then
    if brain.Objhostage2._deathTimer and brain.Objhostage2._deathTimer > 2 then
      brain.Objhostage2._deathTimer = brain.Objhostage2._deathTimer + 1
    else
      if debugMarek then
        Game:Print("death timer too low!")
      end
      actor:SetAnim("idle02", false)
      self._animating = "idle02"
      return
    end
    if brain.Objhostage2.Pinned then
      if debugMarek then
        Game:Print("ktos przybil kolkiem kolesia!")
      end
      actor:SetAnim("idle02", false)
      self._animating = "idle02"
      return
    end
  end
  if not actor._isAnimating or actor.Animation ~= "trupami_rzut" then
    self.active = false
  end
  brain._lastThrowTime = brain._currentTime
end

function Leper_monk._CustomAiStates.throwCorpse:OnRelease(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  actor._holdBastardPos = nil
  self._animating = nil
  if brain.Objhostage2 then
    MDL.SetPinnedJoint(brain.Objhostage2._Entity, brain._JointH, false)
    brain.Objhostage2._locked = nil
    brain.Objhostage2._pinnedByAI = nil
    brain.Objhostage2 = nil
  end
  if actor._rtfx then
    PARTICLE.Die(actor._rtfx)
    actor._rtfx = nil
  end
  if actor._bindedRagdollFX then
    for i, v in actor._bindedRagdollFX, nil do
      PARTICLE.Die(v)
    end
  end
  if actor._bindedRagdollSound then
    local e = ENTITY.GetPtrByIndex(actor._bindedRagdollSound)
    if e then
      ENTITY.Release(e)
    end
    actor._bindedRagdollSound = nil
  end
  self.active = false
  actor._disableHits = false
end

function Leper_monk._CustomAiStates.throwCorpse:Evaluate(brain)
  if self.active then
    return 0.8
  else
    local actor = brain._Objactor
    local aiParams = actor.AiParams
    if brain._seeEnemy and brain._distToNearestEnemy > aiParams.throwRangeMin and brain._distToNearestEnemy < aiParams.throwRangeMax and math.random(100) < 10 and not brain.Objhostage2 and not actor._hitDelay and brain._lastThrowTime + aiParams.minDelayBetweenThrow < brain._currentTime then
      local maxDist = aiParams.ragdollToThrowDistSearch
      local maxDistDeadBody = aiParams.ragdollToThrowDistSearch
      for i, v in Actors, nil do
        if v.Health <= 0 and not v._locked and not v._gibbed and not v.Pinned and (not v.NotCountable or v.Model == "dead_body") and v._enabledRD then
          local j = MDL.GetJointIndex(v._Entity, aiParams.holdJointDst)
          local _velocityx, _velocityy, _velocityz, _velocity = MDL.GetVelocitiesFromJoint(v._Entity, j)
          local x, y, z = MDL.GetJointPos(v._Entity, j)
          local dist = Dist3D(x, y, z, actor._groundx, actor._groundy, actor._groundz)
          if _velocity < 1 and (maxDist > dist or v.Model == "dead_body" and maxDistDeadBody > dist) then
            if debugMarek then
              actor.d1 = actor._groundx
              actor.d2 = actor._groundy + 1.5
              actor.d3 = actor._groundz
              actor.d4 = x
              actor.d5 = y
              actor.d6 = z
            end
            local b, d, x, y, z, nx, ny, nz = WORLD.LineTraceFixedGeom(actor._groundx, actor._groundy + 1.5, actor._groundz, x, y, z)
            if not b then
              local x, y, z = v:GetJointPos(aiParams.holdJointDst)
              local b = WORLD.LineTraceFixedGeom(x, y, z, x, y + 3, z)
              if not b then
                if v.Model == "dead_body" then
                  if maxDistDeadBody > dist then
                    maxDistDeadBody = dist
                    self._deadbody = v
                  end
                else
                  brain.Objhostage2 = v
                  maxDist = dist
                end
              else
              end
            else
            end
          end
        end
      end
      if brain.Objhostage2 then
        if debugMarek then
          Game:Print("NORMAL target found")
        end
        brain.Objhostage2._locked = true
        self._deadbody = nil
        return 0.8
      elseif self._deadbody then
        if debugMarek then
          Game:Print("dead-body target found")
        end
        brain.Objhostage2 = self._deadbody
        brain.Objhostage2._locked = true
        self._deadbody = nil
        return 0.8
      end
    end
  end
  return 0
end

function Leper_monk:ThrowRagdoll()
  local brain = self._AIBrain
  local aiParams = self.AiParams
  local x, y, z
  MDL.SetPinnedJoint(brain.Objhostage2._Entity, brain._JointH, false)
  local v = Vector:New(Player._groundx - self._holdBastardPos.X, Player._groundy - self._holdBastardPos.Y, Player._groundz - self._holdBastardPos.Z)
  local distToTarget = v:Len()
  v:Normalize()
  local angle = math.atan2(v.Z, v.X)
  if aiParams.throwRagdollAngle then
    x, y, z = CalcThrowVectorGivenAngle(distToTarget - aiParams.throwRagdollDistMinus, aiParams.throwRagdollAngle, angle, Player._groundy + 1.6 - self._holdBastardPos.Y)
  else
    x, y, z = CalcThrowVectorGivenVelocity(distToTarget - aiParams.throwRagdollDistMinus, aiParams.throwRagdollVelocity, angle, Player._groundy + 1.6 - self._holdBastardPos.Y, math.pi / 2)
  end
  brain.Objhostage2.RagdollCollDamage = aiParams.damageByThrowenRagdoll
  MDL.ApplyVelocitiesToAllJoints(brain.Objhostage2._Entity, x, y, z, 0, 0, 0)
  local mul = 1.8
  MDL.ApplyVelocitiesToJoint(brain.Objhostage2._Entity, brain._JointH, x * mul, y * mul, z * mul, 0, 0, 0)
  if brain.Objhostage2._deathTimer < 200 then
    brain.Objhostage2._deathTimer = brain.Objhostage2._deathTimer + FRand(60, 70)
  end
  brain.Objhostage2:BindSound("actor/devilmonk/devil_swish1", 24, 60, false)
  brain.Objhostage2._locked = nil
  brain.Objhostage2._pinnedByAI = nil
  brain.Objhostage2 = nil
  self._holdBastardPos = nil
  if self._rtfx then
    PARTICLE.Die(self._rtfx)
    self._rtfx = nil
  end
  for i, v in self._bindedRagdollFX, nil do
    PARTICLE.Die(v)
  end
  self._bindedRagdollFX = nil
  if self._bindedRagdollSound then
    local e = ENTITY.GetPtrByIndex(self._bindedRagdollSound)
    if e then
      ENTITY.Release(e)
    end
    self._bindedRagdollSound = nil
  end
end

function Leper_monk:CustomOnHit()
  local aiParams = self.AiParams
  if not self._ABdo and self._HealthMax * aiParams.ABHp > self.Health and ENTITY.PO_IsOnFloor(self._Entity) and self._AIBrain._enemyLastSeenTime > 0 then
    local brain = self._AIBrain
    if self._AIBrain.r_lastDamageWho == Player or not self._AIBrain.r_lastDamageWho then
      self._AIBrain._goals = {}
      self._AIBrain._currentGoal = nil
      self._disableHits = true
      self:Stop()
      self:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
      self._ABdo = 0
    end
  end
end

function Leper_monk:CustomUpdate()
  if self._ABdo then
    if self._ABdo == 0 and not self._isRotating then
      self:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
      ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
      self:SetAnim(self.AiParams.ThrowAnim, false)
      self._ABdo = 1
    end
    if self._ABdo == 1 then
      if not self._isAnimating or self.Animation ~= self.AiParams.ThrowAnim then
        self:OnDamage(self.Health + 2, self)
        self._ABdo = 2
      elseif not self._AIBrain._AxethrowedRight then
        self:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
      end
    end
  end
end
