o.OnInitTemplate = CItem.StdOnInitTemplate

function kamulecKiller:OnCreateEntity()
  self:PO_Create(BodyTypes.FromMesh)
  ENTITY.PO_SetMovedByExplosions(self._Entity, false)
end

function o:CustomOnCollision(e_other, velocity_me, velocity_other)
  local x, y, z = ENTITY.GetPosition(self._Entity)
  Game._EarthQuakeProc:Add(x, y, z, 6, 16, 0.15, 0.15, 1)
  if e_other and 1.4 < velocity_me then
    local obj = EntityToObject[e_other]
    if obj and obj.OnDamage then
      obj:OnDamage(10000, self)
    end
  end
end
