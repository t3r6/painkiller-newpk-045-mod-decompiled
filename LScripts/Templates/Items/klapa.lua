o.OnInitTemplate = CItem.StdOnInitTemplate

function klapa:OnCreateEntity()
  self:PO_Create(BodyTypes.FromMesh)
end
