function o:OnInitTemplate()
  self:SetAIBrain()
end

function o:OnCreateEntity()
  local brain = self._AIBrain
  brain._lastThrowTime = brain._currentTime + FRand(-2, 1)
end

function o:WeaponFireL(par3, par4, par5)
  self._AIBrain._useSecondWeapon = true
  self._AIBrain:WeaponFire(par3, par4, par5)
  self._AIBrain._useSecondWeapon = false
end

function o:WeaponFireR(par3, par4, par5)
  self._AIBrain:WeaponFire(par3, par4, par5)
end
