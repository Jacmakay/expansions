local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019522,slot))
 return e
end
function s.buff(c,tc,code,val,n)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(val)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n or 1)
 tc:RegisterEffect(packProtectionHint(e))
end
function s.mark(e)
 e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
end
function s.contact(tp)
 return Duel.GetMatchingGroup(Card.IsAbleToDeckOrExtraAsCost,tp,LOCATION_MZONE,0,nil):Filter(Card.IsFaceup,nil)
end
function s.contactop(g)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION)
end
function s.protect(c,code,opponent)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(function(e,re,rp) return not opponent or rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(packProtectionHint(e))
end
function s.returnprot(c,n)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_IMMUNE_EFFECT)
 e:SetValue(function(e,re) return re:GetOwnerPlayer()~=e:GetHandlerPlayer() and re:IsHasCategory(CATEGORY_TODECK) end)
 if n then e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,n) end
 c:RegisterEffect(e)
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,s.lady,s.girl,190019307)
 local f=Effect.CreateEffect(c)
 f:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EVENT_SPSUMMON_SUCCESS)
 f:SetOperation(s.mark)
 c:RegisterEffect(f)
 s.protect(c,EFFECT_INDESTRUCTABLE_EFFECT,false)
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
function s.lady(c) return c:IsCode(160006013,160022000) end
function s.girl(c) return c:IsCode(160022012,160022112) end
function s.filter(c) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_WIND) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return e:GetHandler():GetFlagEffect(id)>0 and #g>=3 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(g:Select(tp,3,3,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end end
function s.op(e,tp)
 local c=e:GetHandler()
 for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)) do
 s.buff(c,tc,EFFECT_UPDATE_ATTACK,-2400,2) s.buff(c,tc,EFFECT_UPDATE_DEFENSE,-2400,2)
 end
 if c:IsRelateToEffect(e) and c:IsFaceup() then s.buff(c,c,EFFECT_EXTRA_ATTACK,1) end
end
