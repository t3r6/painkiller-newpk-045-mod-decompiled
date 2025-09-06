function o:OnInitTemplate()
  self:SetAIBrain()
end

function o:OnPrecache()
  Cache:PrecacheParticleFX("monsterweap_hitground")
end

function o:IfMissedPlaySound()
  local brain = self._AIBrain
  if brain and brain._lastHitTime < brain._lastMissedTime then
    self:PlaySound("missed")
    if self.s_SubClass.hitGroundJoint then
      local idx = MDL.GetJointIndex(self._Entity, self.s_SubClass.hitGroundJoint)
      local x, y, z = MDL.TransformPointByJoint(self._Entity, idx, 0, -0.6, 0)
      local b, d, x1, y1, z1 = WORLD.LineTraceFixedGeom(x, y, z, x, y - 1, z)
      if b then
        local q = Quaternion:New_FromNormal(nx, ny, nz)
        AddPFX("monsterweap_hitground", 0.2, Vector:New(x1, y1, z1), q)
      end
    end
  end
end

function o:CustomOnDeath()
  ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
end
