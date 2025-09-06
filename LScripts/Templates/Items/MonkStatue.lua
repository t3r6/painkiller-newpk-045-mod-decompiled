o.OnInitTemplate = CItem.StdOnInitTemplate

function MonkStatue:OnCreateEntity()
  self:PO_Create(BodyTypes.FromMesh)
end

function MonkStatue:CustomOnDeath()
  if self._pffx then
    PARTICLE.Die(self._pffx)
    self._pffx = nil
  end
end
