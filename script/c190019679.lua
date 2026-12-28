local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019679,slot))
 return e
end
local BOTON=160208031
local TUBARDICHE=160208025
local BALLET=160208033
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,BOTON,function(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsType(TYPE_FUSION) end,s.wind)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1) e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)

end
function s.cf(c) return s.wind(c) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST) end
function s.fd(c) return c:IsFacedown() and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.fd,tp,0,LOCATION_ONFIELD,2,nil) end end
function s.op(e,tp) local g=Duel.SelectMatchingCard(tp,s.fd,tp,0,LOCATION_ONFIELD,2,2,nil) local n=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) local c=e:GetHandler() if c:IsRelateToEffect(e) then s.boost(c,EFFECT_UPDATE_ATTACK,n*1000,RESET_PHASE|PHASE_END) s.boost(c,EFFECT_INDESTRUCTABLE_EFFECT,1,RESET_PHASE|PHASE_END,2) end end

function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WARRIOR) and c:IsMonster() end
function s.boost(c,code,v,reset,count) local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(code) e:SetValue(v) e:SetReset(RESET_EVENT|RESETS_STANDARD|reset,count or 1) c:RegisterEffect(packProtectionHint(e)) end
