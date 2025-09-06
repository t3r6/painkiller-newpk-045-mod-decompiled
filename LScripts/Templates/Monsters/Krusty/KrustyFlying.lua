function KrustyFlying:OnInitTemplate()
  self:SetAIBrain()
  
  local brain = self._AIBrain
  brain._lastThrow = 0
end

function KrustyFlying:OnCreateEntity()
  ENTITY.PO_EnableGravity(self._Entity, false)
  self._flyWithAngle = true
end

function o:OnThrow(vx, vy, vz)
  local obj = self
  self._objTakenToThrow._selfSpeed = Vector:New(vx, vy, vz)
  if obj._AIBrain.r_closestEnemy then
    self._objTakenToThrow._target = obj._AIBrain.r_closestEnemy
  else
  end
end

function o:OnFinishAnim(anim)
  if anim == "atak_fly" then
    local brain = self._AIBrain
    brain._lastThrow = brain._currentTime + FRand(0, 0.5)
  end
end

o._CustomAiStates = {}
o._CustomAiStates.KrustyFlyingIdle = {
  name = "KrustyFlyingIdle",
  active = false,
  flyPoints = {},
  once = false,
  lastPoint = nil,
  timer = 0
}

function o._CustomAiStates.KrustyFlyingIdle:OnInit(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  self._notMoving = 0
end

function o._CustomAiStates.KrustyFlyingIdle:OnUpdate(brain)
  local actor = brain._Objactor
  local aiParams = actor.AiParams
  if actor.Animation == "atak_fly" and actor._isAnimating then
    return
  end
  if actor._flying or actor.NeverMove then
    if brain._seeEnemy and brain._distToNearestEnemy < aiParams.throwRangeMax and brain._distToNearestEnemy > aiParams.throwRangeMin and brain._lastThrow + aiParams.minDelayBetweenThrow < brain._currentTime then
      local angle = actor.angle
      local v = Vector:New(brain.r_closestEnemy._groundx - actor._groundx, 0, brain.r_closestEnemy._groundz - actor._groundz)
      v:Normalize()
      local angleToPlayer = math.atan2(v.X, v.Z)
      local aDist = AngDist(angle, angleToPlayer)
      if math.abs(aDist) < aiParams.throwMaxAngleYawDiff * 3.14 / 180 then
        actor:Stop()
        actor:RotateToVector(brain.r_closestEnemy._groundx, 0, brain.r_closestEnemy._groundz)
        actor:SetAnim("atak_fly", false)
        brain._lastThrow = brain._currentTime + FRand(0, 0.5)
        return
      else
      end
    end
    local zakres = actor._SphereSize * 0.6
    local rnd1 = FRand(-zakres, zakres)
    local rnd2 = FRand(-zakres, zakres)
    local rnd3 = FRand(-zakres, zakres)
    local v = Vector:New(0, 0, 0)
    local v2 = Vector:New(0, 1, 0)
    if self._lastPos then
      v2 = Vector:New(self._lastPos.X - actor.Pos.X, self._lastPos.Y - actor.Pos.Y, self._lastPos.Z - actor.Pos.Z)
      v = Vector:New(math.sin(actor._angleDest), 0, math.cos(actor._angleDest))
      v:Normalize()
      local zakres = actor._SphereSize * 0.6
      if debugMarek then
        DEBUG1, DEBUG2, DEBUG3 = actor.Pos.X + rnd1, actor.Pos.Y + rnd2, actor.Pos.Z + rnd3
        DEBUG4, DEBUG5, DEBUG6 = actor.Pos.X + rnd1 + v.X * 3, actor.Pos.Y + rnd2 + v.Y * 3, actor.Pos.Z + rnd3 + v.Z * 3
      end
    end
    self._lastPos = Clone(actor.Pos)
    if actor.NeverMove and brain.r_closestEnemy and math.random(100) < 5 then
      actor:RotateToVector(brain.r_closestEnemy._groundx, 0, brain.r_closestEnemy._groundz)
    end
    self.timer = self.timer - 1
    if 0 > self.timer and not actor.NeverMove then
      self.timer = aiParams.traceSpeed1
      ENTITY.RemoveRagdollFromIntersectionSolver(actor._Entity)
      do
        local b, d, x, y, z, nx, ny, nz = WORLD.LineTrace(actor._groundx + rnd1, actor.Pos.Y + rnd2, actor._groundz + rnd3, actor._groundx + rnd1 + v.X * 3, actor.Pos.Y + rnd2 + v.Y * 3, actor._groundz + rnd3 + v.Z * 3)
        if d then
          if debugMarek then
            DEBUG10, DEBUG11, DEBUG12 = x, y, z
            DEBUG13, DEBUG14, DEBUG15 = x + nx, y + ny, z + nz
          end
          local mul = FRand(2, 2.2)
          if math.random(100) < 50 then
            actor:FlyTo(x + nx * mul, y + ny * mul, z + nz * mul, nil, nil, nil, 20)
          else
            actor:FlyForward(-mul * FRand(1, 2), FRand(-30, 30), FRand(-2, 2), nil, true)
            return
          end
        end
      end
      if v2:Len() < 0.01 and not actor.NeverMove then
        self._notMoving = self._notMoving + 1
        if self._notMoving == 4 then
          actor:Stop()
        end
      else
        self._notMoving = 0
      end
      ENTITY.AddRagdollToIntersectionSolver(actor._Entity)
    end
  else
    self._notMoving = 0
    self.timer = -1
    if brain._distToNearestEnemy > 40 then
      local heig = 0
      if brain._distToNearestEnemy > 60 then
        actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 2, actor.FlySpeed * 3)
      else
        actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 1, actor.FlySpeed * 2)
      end
      actor:FlyTo(brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Y + heig, brain._enemyLastSeenPoint.Z, nil, nil, nil, 30)
      self.flyrandcnt = 0
    else
      actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 0.9, actor.FlySpeed * 1.1)
      if brain._seeEnemy then
        actor:FlyTo(brain._enemyLastSeenPoint.X + FRand(-12, 12), brain._enemyLastSeenPoint.Y + FRand(-1, 5), brain._enemyLastSeenPoint.Z + FRand(-12, 12), nil, nil, nil, 30)
      else
        actor:FlyTo(brain._enemyLastSeenPoint.X + FRand(-8, 8), brain._enemyLastSeenPoint.Y + FRand(-1, 2), brain._enemyLastSeenPoint.Z + FRand(-8, 8), nil, nil, nil, 30)
      end
    end
  end
end

function o._CustomAiStates.KrustyFlyingIdle:Evaluate(brain)
  return 0.01
end
