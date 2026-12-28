-- Mischief Angel Servitor of Fear (190019428)
-- DARK / Spellcaster / Level 10 / 2800 ATK / 2000 DEF
-- Continuous: Your Set cards cannot be destroyed by card effects.
-- If the opponent controls a Set monster, this card can attack directly.
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019428,slot))
 return e
end
function s.initial_effect(c)
    -- Protect all YOUR Set cards (monsters, Spells, and Traps).
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e1:SetRange(LOCATION_MZONE)
    e1:SetTargetRange(LOCATION_ONFIELD,0)
    e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e1:SetTarget(function(e,tc) return tc:IsFacedown() end)
    e1:SetValue(1)
    c:RegisterEffect(packProtectionHint(e1))
    -- Direct attack is available while the opponent has a face-down monster.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_DIRECT_ATTACK)
    e2:SetCondition(s.dircon)
    c:RegisterEffect(e2)
end
function s.dircon(e,tp)
    return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_MZONE,1,nil)
end
