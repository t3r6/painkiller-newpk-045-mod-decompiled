function o:OnInitTemplate()
  self:SetAIBrain()
end

function o:OnCreateEntity()
  self._AIBrain._lastThrowTime = FRand(-2, 2)
end
