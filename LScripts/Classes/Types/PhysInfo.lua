PhysInfo = {
  Type = -1,
  Scale = -1,
  Collision = {
    Enabled = false,
    MinVelocity = -1,
    Interval = -1,
    IntervalForFixed = -1
  },
  Mass = -1,
  Restitution = -1,
  Friction = -1,
  LinearDamping = -1,
  AngularDamping = -1,
  Traceable = true,
  MovedByExplosions = true,
  _Entity = nil
}

function PhysInfo:Create(entity)
end

function PhysInfo:SetVelocity(v, av)
end

function PhysInfo:Impulse(i, ai)
end

function PhysInfo:EnableRagdoll(enable)
end
