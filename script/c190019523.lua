local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 elseif code==EFFECT_IMMUNE_EFFECT then slot=7
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019523,slot))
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
 c:RegisterEffect(packProtectionHint(e))
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,190019601,190019600)
 s.protect(c,EFFECT_INDESTRUCTABLE_EFFECT,true)
 s.returnprot(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(packProtectionHint(e))
end
function s.filter(c) return (c:IsMonster() and c:IsRace(RACE_SPELLCASTER) or c:IsSpell()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return #g>=5 end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(g:Select(tp,5,5,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
-- Experimental: copy an activation operation without paying its original cost.
function s.spell(c)
 return c:IsSpell() and c:IsAbleToHand() and c:GetActivateEffect()~=nil
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.spell,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.spell,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not tc then return end
 local ae=tc:GetActivateEffect()
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,tc)
 local tg=ae:GetTarget()
 local op=ae:GetOperation()
 if tg and not tg(ae,tp,eg,ep,ev,re,r,rp,0) then return end
 if tg then tg(ae,tp,eg,ep,ev,re,r,rp,1) end
 if op then op(ae,tp,eg,ep,ev,re,r,rp) end
 if c:IsRelateToEffect(e) and c:IsFaceup() then
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK)
 a:SetValue(1500) a:SetReset(RESET_EVENT|RESETS_STANDARD) c:RegisterEffect(a)
 end
end
