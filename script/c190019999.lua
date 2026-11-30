-- Dawn - The Fallen Destruction
local s,id=GetID()
function s.initial_effect(c)
    -- Allow the database's original Level 0 instead of clamping it to 1.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_ALLOW_NEGATIVE or 405)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e1:SetValue(1)
    c:RegisterEffect(e1)
end
