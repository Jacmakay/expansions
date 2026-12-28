--El Shaddoll Pulao
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019810,slot))
 return e
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,s.dark,s.wind)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_SINGLE)
 p:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 p:SetRange(LOCATION_MZONE)
 p:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 
 p:SetValue(s.spellprotect)
 c:RegisterEffect(packProtectionHint(p))
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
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
function s.attrcost(c,a)
 if not c:IsMonster() or not c:IsAttribute(a) then return false end
 -- Rush Duel Ritual Monsters, like Fusion Monsters, return to the Extra Deck.
 if c:IsType(TYPE_FUSION|TYPE_RITUAL) then
  return c:IsAbleToExtraAsCost()
 end
 return c:IsAbleToDeckOrExtraAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local dg=Duel.GetMatchingGroup(s.attrcost,tp,LOCATION_GRAVE,0,nil,ATTRIBUTE_DARK)
 local wg=Duel.GetMatchingGroup(s.attrcost,tp,LOCATION_GRAVE,0,nil,ATTRIBUTE_WIND)
 if chk==0 then return dg:IsExists(function(c) return wg:IsExists(aux.TRUE,1,c) end,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=dg:Filter(function(c) return wg:IsExists(aux.TRUE,1,c) end,nil):Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 g:Merge(wg:Select(tp,1,1,g:GetFirst()))
 -- SendtoDeck automatically redirects Rush Fusion and Ritual Monsters to the Extra Deck.
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.backrowfilter,tp,0,LOCATION_ONFIELD,1,nil) end
 
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,s.backrowfilter,tp,0,LOCATION_ONFIELD,1,2,nil)
 local ct=Duel.Destroy(g,REASON_EFFECT)
 local c=e:GetHandler()
 if ct>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
  local p=Effect.CreateEffect(c)
  p:SetType(EFFECT_TYPE_SINGLE)
  p:SetCode(EFFECT_UPDATE_ATTACK)
  p:SetValue(ct*500)
  p:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(p)
 end
end

function s.backrowfilter(c) return c:IsType(TYPE_SPELL|TYPE_TRAP) end
