function HellAngel:OnInitTemplate()
  self:SetAIBrain()
end

function HellAngel:Throw()
  local brain = self._AIBrain
  if brain and self._AIBrain._enemyLastSeenTime > 0 then
    local aiParams = self.AiParams
    if 0 < aiParams.weaponAmmo then
      aiParams.weaponAmmo = aiParams.weaponAmmo - 1
      local distToTarget = Dist3D(brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Y, brain._enemyLastSeenPoint.Z, self.Pos.X, self.Pos.Y, self.Pos.Z)
      if 5 < distToTarget then
        local obj = GObjects:Add(TempObjName(), CloneTemplate(aiParams.ThrowableItem))
        self.Joint = MDL.GetJointIndex(self._Entity, aiParams.throwItemBindTo)
        local x, y, z = MDL.TransformPointByJoint(self._Entity, self.Joint, aiParams.throwItemBindToOffset.X, aiParams.throwItemBindToOffset.Y, aiParams.throwItemBindToOffset.Z)
        obj.ObjOwner = self
        obj.Pos.X = x
        obj.Pos.Y = y
        obj.Pos.Z = z
        obj.Rot:FromEuler(0, -self.angle, 0)
        obj:Apply()
        obj:Synchronize()
        self._objTakenToThrow = obj
        self:ThrowTaken()
      else
      end
    end
  end
end
