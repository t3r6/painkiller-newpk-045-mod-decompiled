function o:OnInitTemplate()
  self:SetAIBrain()
  
  self._AIBrain._lastThrowTime = FRand(-1, 1)
end
