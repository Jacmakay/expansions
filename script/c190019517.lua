local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019517,slot))
 return e
end
function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_DRAGON|RACE_WINGEDBEAST) end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019512,190019515,s.mat)
 Fusion.AddContactProc(c,s.contact,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
 local f=Effect.CreateEffect(c)
 f:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EVENT_SPSUMMON_SUCCESS)
 f:SetOperation(s.mark)
 c:RegisterEffect(f)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 p:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER) end)
 c:RegisterEffect(packProtectionHint(p))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.mat(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WINGEDBEAST) end
function s.contact(tp) return Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_MZONE,0,nil):Filter(Card.IsFaceup,nil) end
function s.contactop(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end
function s.contactlimit(e,se,sp,st) return (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION end
function s.mark(e)
 local c=e:GetHandler()
 if c:IsSummonType(SUMMON_TYPE_FUSION) or (c:IsPreviousLocation(LOCATION_EXTRA) and c:GetMaterialCount()==3) then
  c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetFlagEffect(id)>0 end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end
function s.op(e,tp)
 local c=e:GetHandler()
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
 for tc in aux.Next(g) do
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(-2000) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2) tc:RegisterEffect(a)
 end
 if c:IsRelateToEffect(e) and c:IsFaceup() then
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_EXTRA_ATTACK_MONSTER) a:SetValue(2) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 end
end
