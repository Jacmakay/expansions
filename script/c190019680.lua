local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019680,slot))
 return e
end
function s.initial_effect(c)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_FIELD) a:SetCode(EFFECT_SPSUMMON_PROC) a:SetProperty(EFFECT_FLAG_UNCOPYABLE) a:SetRange(LOCATION_HAND) a:SetCondition(function(e,c) if c==nil then return true end local tp=c:GetControler() return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0) end) c:RegisterEffect(a)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT) a:SetCondition(function(e) return e:GetHandler():GetEquipGroup():IsExists(function(c) return c:IsType(TYPE_EQUIP) or c:IsOriginalType(TYPE_UNION) end,1,nil) end) a:SetValue(1) c:RegisterEffect(packProtectionHint(a))
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return (true) and Duel.IsPlayerCanDiscardDeckAsCost(tp,3) end Duel.DiscardDeck(tp,3,REASON_COST) end
function s.af(c) return (c:IsType(TYPE_EQUIP) or c:IsType(TYPE_UNION)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.af,tp,LOCATION_GRAVE,0,1,nil) end end
function s.op(e,tp) s.add(tp,s.af) end

function s.add(tp,f) local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil) if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end return false end
