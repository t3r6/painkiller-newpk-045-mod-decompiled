function o:CustomUpdate()
  if self._AIBrain.r_closestEnemy and self._changeAnimIn > 6 then
    self._changeAnimIn = FRand(4, 6)
  end
  if self._lastTimeChangeAnim + self._changeAnimIn < self._AIBrain._currentTime and not self._isWalking and not self._notIsWalkingTimer then
    self._changeAnimIn = FRand(15, 25)
    self._lastTimeChangeAnim = self._AIBrain._currentTime
    if self._AIBrain.r_closestEnemy then
      if FRand(0, 1) < self.AiParams.runChance then
        self._forceWalkAnim = "run"
        return
      else
        if math.random(100) < 50 then
          if self._forceWalkAnim == "run" or math.random(100) < 50 then
            self._animMode = math.random(1, 6)
          end
          self._forceWalkAnim = self.s_SubClass.walkList[self._animMode]
        end
        return
      end
    end
    self._animMode = math.random(1, 6)
    self._forceWalkAnim = self.s_SubClass.walkList[self._animMode]
  end
end
