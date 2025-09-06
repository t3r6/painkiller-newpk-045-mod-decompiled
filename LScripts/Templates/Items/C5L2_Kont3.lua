o.OnInitTemplate = CItem.StdOnInitTemplate

function o:OnCreateEntity()
  MDL.SetRagdollLinearDamping(self._Entity, 0.8)
  MDL.SetRagdollAngularDamping(self._Entity, 0.8)
  MDL.EnableRagdoll(self._Entity, true, ECollisionGroups.RagdollNonColliding)
end
