function o:OnInitTemplate()
  self.Update = nil
  
  self._Synchronize = self.Synchronize
  self.Synchronize = nil
end

function o:OnCreateEntity()
  self:PO_Create(BodyTypes.FromMesh)
end

function o:OnDestroy()
  local parts = WORLD.GetLastExplodedEntities(entity)
  for i, v in parts, nil do
    MESH.SetMeshGroup(v, 70)
    ENTITY.EnableCollisions(v, true, 2, 6)
  end
end
