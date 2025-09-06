function o:OnInitTemplate()
  self:SetAIBrain()
end

function o:OnCreateEntity()
  self._AIBrain._lastThrowTime = FRand(-2, 2)
end

function o:WeaponFireL(par3, par4, par5)
  self._AIBrain._useSecondWeapon = true
  self._AIBrain:WeaponFire(par3, par4, par5)
  self._AIBrain._useSecondWeapon = false
end

function o:WeaponFireR(par3, par4, par5)
  self._AIBrain:WeaponFire(par3, par4, par5)
end
