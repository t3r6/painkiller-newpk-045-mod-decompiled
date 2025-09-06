o.OnInitTemplate = CItem.StdOnInitTemplate

function Cat_bridge1:OnCreateEntity()
  MDL.SetRagdollLinearDamping(self._Entity, 1)
  MDL.SetRagdollAngularDamping(self._Entity, 1)
  MDL.EnableRagdoll(self._Entity, true, ECollisionGroups.RagdollNonColliding)
end
