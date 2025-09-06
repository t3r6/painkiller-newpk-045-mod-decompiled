EFloors = {SelFloor = -1}

function EFloors:Init()
end

function EFloors:Tick(delta)
  if not Editor.ObjEdited and (MOUSE.LB() == 1 or MOUSE.RB() == 1) then
    local selectMode = 1
    if MOUSE.RB() == 1 then
      selectMode = 0
    end
    WPT.SelectFloors(MX, MY, MX, MY, selectMode)
  end
end

function EFloors:Render()
end
