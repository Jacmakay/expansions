-- Naruto - The Ninja Sage of the Outer Dimensions
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,false,190019141,s.material)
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
s.listed_names={190019141}

function s.material(c,fc,sumtype,tp,sub,mg,sg,contact)
 return c:IsRace(RACE_SPELLCASTER,fc,sumtype,tp)
end

function s.apply(c,source,code,value)
 local e=Effect.CreateEffect(source)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(code)
 e:SetValue(value)
 e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e)
end

function s.warrior(c)
 return c:IsRace(RACE_WARRIOR) and c:IsAbleToDeckAsCost()
end
function s.caster(c)
 return c:IsRace(RACE_SPELLCASTER) and c:IsAbleToDeckAsCost()
end
function s.valid(g)
 return #g==2 and g:IsExists(function(c,g) return s.warrior(c) and g:IsExists(s.caster,1,c) end,1,nil,g)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(function(c) return s.warrior(c) or s.caster(c) end,tp,LOCATION_GRAVE,0,nil)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,s.valid,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.valid,1,tp,HINTMSG_TODECK)
 Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.filter(c)
 return c:IsFaceup() and c:IsAttackBelow(2500) and (c:IsAbleToHand() or (c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) and c:IsAbleToExtra()))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,1-tp,LOCATION_MZONE)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 s.apply(c,c,EFFECT_UPDATE_ATTACK,1000)
 if not Duel.IsExistingMatchingCard(s.filter,tp,0,LOCATION_MZONE,1,nil) or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
  s.apply(c,c,EFFECT_EXTRA_ATTACK_MONSTER,1)
 end
end
