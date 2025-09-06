function o:OnInitTemplate()
  self:SetAIBrain()
end

function o:OnCreateEntity()
end

function o:CustomOnDamage(he, x, y, z, obj)
  if obj == self then
    return true
  end
end

function o:OnThrow(x, y, z)
  local aiParams = self.AiParams
  local gun = aiParams.weapon
  local v2 = Vector:New(x, y, z)
  v2:Normalize()
  local q = Quaternion:New_FromNormal(v2.X, v2.Y, v2.Z)
  local idx
  local srcx, srcy, srcz = self._objTakenToThrow.Pos.X, self._objTakenToThrow.Pos.Y, self._objTakenToThrow.Pos.Z
  if gun.fireParticle then
    AddPFX(gun.fireParticle, gun.fireParticleSize, Vector:New(srcx, srcy, srcz), q)
  end
end
