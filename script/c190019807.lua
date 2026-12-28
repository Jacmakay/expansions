--El Shaddoll Apkallone
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_BATTLE then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019807,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,s.dark,s.nondark)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 p:SetCondition(s.atkpos)
 p:SetValue(1)
 c:RegisterEffect(packProtectionHint(p))
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetDescription(aux.Stringid(id,9))
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetCost(s.cost)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.dark(c)
 return c:IsMonster() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_SPELLCASTER)
end
function s.costfilter(c)
 return s.dark(c) and c:IsAbleToDeckAsCost()
end
function s.handfilter(c)
 return s.dark(c) and c:IsAbleToGraveAsCost()
end
function s.anyhand(c)
 return c:IsAbleToGraveAsCost()
end
function s.monhand(c)
 return c:IsMonster() and c:IsAbleToGraveAsCost()
end
function s.anydeck(c)
 return c:IsMonster() and c:IsAbleToDeckAsCost()
end
function s.recoverfilter(c)
 return c:IsCode(190019805,190019806) and c:IsAbleToHand()
end
function s.recover(e,tp)
 if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.recoverfilter),tp,LOCATION_GRAVE,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
function s.nondark(c) return not c:IsAttribute(ATTRIBUTE_DARK) end
function s.light(c) return c:IsAttribute(ATTRIBUTE_LIGHT) end
function s.earth(c) return c:IsAttribute(ATTRIBUTE_EARTH) end
function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) end
function s.monprotect(e,re,rp) return rp~=e:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER) end
function s.spellprotect(e,re,rp) return rp~=e:GetHandlerPlayer() and re:IsActiveType(TYPE_SPELL) end
function s.atkpos(e) return e:GetHandler():IsPosition(POS_FACEUP_ATTACK) end
function s.lockfilter(c) return c:IsFaceup() and c:IsType(TYPE_EFFECT) end
function s.actlimit(e,re,tp)
 return re:IsActiveType(TYPE_MONSTER) and re:GetHandler():GetOriginalCode()==e:GetLabel()
end
function s.reset(e,tp) return Duel.GetTurnPlayer()==tp end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.lockfilter,tp,0,LOCATION_MZONE,1,nil) end
 
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local g=Duel.SelectMatchingCard(tp,s.lockfilter,tp,0,LOCATION_MZONE,1,1,nil)
 local tc=g:GetFirst()
 if not tc then return end
 local lock=Effect.CreateEffect(e:GetHandler())
 lock:SetType(EFFECT_TYPE_FIELD)
 lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 lock:SetCode(EFFECT_CANNOT_ACTIVATE)
 lock:SetTargetRange(0,1)
 lock:SetLabel(tc:GetOriginalCode())
 lock:SetValue(s.actlimit)
 lock:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN)
 Duel.RegisterEffect(lock,tp)
 s.recover(e,tp)
end
