o.OnInitTemplate = CItem.StdOnInitTemplate

function C5L2_Crane:OnCreateEntity()
  self:PO_Create(BodyTypes.FromMesh)
end

function o:OnDestroy()
  local parts = WORLD.GetLastExplodedEntities(entity)
  for i, v in parts, nil do
    local mass = ENTITY.PO_GetMass(v)
    if 100 < mass then
      MESH.SetMeshGroup(v, 70)
      ENTITY.EnableCollisions(v, true, 2, 6)
    end
  end
end
