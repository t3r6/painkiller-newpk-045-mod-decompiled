CProcess = {
  Obj = nil,
  ChildProc = nil,
  _Class = "CProcess"
}
Inherit(CProcess, CObject)

function CProcess:New(...)
  return Clone(getfenv()[self._Class])
end

function CProcess:ChildProcIs(class)
  if self.ChildProc and self.ChildProc._Class == class then
    return true
  else
    return false
  end
end

function CProcess:GetMsg(msg, arg)
  if self.ChildProc then
    self.ChildProc:GetMsg(msg, arg)
  end
end

function CProcess:AttachProcess(proc)
  self._PrevChildProc = self.ChildProc
  self.ChildProc = AttachProcess(proc, self.Obj)
end

function CProcess:SetPrevProcess()
  self.ChildProc = self._PrevChildProc
  self:OnRestore()
end

function CProcess:OnRestore()
  if self.ChildProc and self.ChildProc.OnRestore then
    self.ChildProc:OnRestore()
  end
end

function CProcess:Render(delta)
  if self.ChildProc then
    self.ChildProc:Render(delta)
  end
end

function AttachProcess(proc, obj)
  if not proc then
    return nil
  end
  local p = proc
  p.Obj = obj
  p:Init()
  obj:Synchronize()
  return p
end
