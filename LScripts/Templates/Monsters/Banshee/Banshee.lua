function Banshee:OnInitTemplate()
  self:SetAIBrain()
end

function Banshee:CustomOnDeath()
  if self._lastAttackAmbient then
    SOUND3D.Delete(self._lastAttackAmbient)
    self._lastAttackAmbient = nil
  end
  if Game._procBanshee then
    Game._procBanshee._killme = true
    Game._procBanshee = nil
  end
end

Banshee.CustomDelete = Banshee.CustomOnDeath

function Banshee:Attack()
  local br = self._AIBrain
  local aiParams = self.AiParams
  local cam = aiParams.nearAttack
  br._succesfulAttack = false
  if br and br.r_closestEnemy then
    local dist = Dist3D(self._groundx, self._groundy, self._groundz, br.r_closestEnemy._groundx, br.r_closestEnemy._groundy, br.r_closestEnemy._groundz)
    local angleAttack = math.atan2(br.r_closestEnemy._groundx - self._groundx, br.r_closestEnemy._groundz - self._groundz)
    local aDist = AngDist(self.angle, angleAttack)
    if dist <= aiParams.attackRange and math.abs(aDist) < aiParams.attackRangeAngle * math.pi / 180 then
      self:PlayRandomSound2D("damage")
      if not Game._procBanshee then
        Game._procBanshee = GObjects:Add(TempObjName(), CloneTemplate("BansheeStrike.CProcess"))
        Game._procBanshee.strike = 1
      else
        Game._procBanshee.strike = 1
      end
    end
  end
end

function Banshee:Scream()
  local aiParams = self.AiParams
  self._sndScream = self:PlaySoundAndStopLast("scream", aiParams.screamDistance, aiParams.screamDistanceMax)
end

function Banshee:CustomOnHit()
  if self._sndScream then
    self:StopLastSound(self._sndScream)
    self._sndScream = nil
  end
end

o._CustomAiStates = {}
o._CustomAiStates.bansheeAttack = {
  name = "bansheeAttack",
  lastTimeCiach = -100,
  lastTimeOnAttackAmbient = 0
}

function o._CustomAiStates.bansheeAttack:OnInit(brain)
  local actor = brain._Objactor
  self.mode = 0
end

function o._CustomAiStates.bansheeAttack:OnUpdate(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  if actor.s_SubClass.SoundsDefinitions.attackAmbient and self.lastTimeOnAttackAmbient + aiParams.soundAmbientDelay < brain._currentTime and math.random(100) < 3 then
    actor._lastAttackAmbient = actor:PlaySoundHit("attackAmbient")
    if actor._lastAttackAmbient then
      self.lastTimeOnAttackAmbient = brain._currentTime
    end
  end
  if brain._distToNearestEnemy < aiParams.screamDistanceMax and FRand(0, 1) < aiParams.screamFreq and self.mode ~= 1 and self.mode ~= 2 then
    Game:Print("scream")
    actor:Stop()
    actor:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
    actor:SetAnim("atak1", false)
    actor._state = "ATTACKING"
    self.mode = 1
  end
  if self.mode == 5 then
    if not actor._isWalking then
      self.mode = 0
    elseif brain._distToNearestEnemy < aiParams.attackRange then
      actor:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
      self.mode = 0
    end
  end
  if self.mode == 1 then
    if not actor._isAnimating then
      self.mode = 0
      actor._state = "IDLE"
      Game:Print("koniec atak1")
    else
      if math.random(100) < 45 then
        actor:RotateToVector(Player._groundx, Player._groundy, Player._groundz)
      end
      if actor.Animation == "atak1" and actor._sndScream and actor:IsPlayingLastSound(actor._sndScream) then
        local dist = Dist3D(Player._groundx, Player._groundy, Player._groundz, actor._groundx, actor._groundy, actor._groundz)
        if dist <= aiParams.screamDistanceMax then
          if not Game._procBanshee then
            Game._procBanshee = GObjects:Add(TempObjName(), CloneTemplate("BansheeStrike.CProcess"))
            Game._procBanshee:Add(1)
          elseif dist < aiParams.screamDistance then
            Game._procBanshee:Add(1)
          else
            Game._procBanshee:Add(1 - (dist - aiParams.screamDistance) / (aiParams.screamDistanceMax - aiParams.screamDistance) + 0.1)
          end
        end
      end
    end
  end
  if self.mode == 0 and brain.r_closestEnemy then
    if brain._distToNearestEnemy < aiParams.attackRange then
      Game:Print("banshee atak")
      actor:WalkForward(2, true, 25, 3, "atak2")
      self.mode = 2
    elseif not actor._isWalking or actor._isWalking and math.random(100) < 15 then
      local v = Vector:New(actor._groundz - brain.r_closestEnemy._groundz, 0, brain.r_closestEnemy._groundx - actor._groundx)
      v:Normalize()
      local dxx = brain.r_closestEnemy._groundx - v.X * 0.2
      local dzz = brain.r_closestEnemy._groundz - v.Z * 0.2
      actor:WalkTo(dxx, brain.r_closestEnemy._groundy, dzz, true)
    end
  end
  if self.mode == 2 and not actor._isWalking then
    Game:Print("banshee end atak - forward")
    actor:WalkForward(math.random(4, 9), true, math.random(0, 20), 10)
    self.mode = 5
  end
end

function o._CustomAiStates.bansheeAttack:OnRelease(brain)
  local actor = brain._Objactor
end

function o._CustomAiStates.bansheeAttack:Evaluate(brain)
  if brain.r_closestEnemy or brain._Objactor._state == "ATTACKING" then
    return 0.5
  end
  return 0
end
