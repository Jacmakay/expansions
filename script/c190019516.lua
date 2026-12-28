local s,id=GetID()
function s.wind(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_DRAGON|RACE_WINGEDBEAST) end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,2) end
 Duel.DiscardDeck(tp,2,REASON_COST)
end
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,s.harpie,s.mat)
 Fusion.AddContactProc(c,s.contact,s.contactop,nil,nil,SUMMON_TYPE_FUSION)
 local f=Effect.CreateEffect(c)
 f:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 f:SetCode(EVENT_SPSUMMON_SUCCESS)
 f:SetOperation(s.mark)
 c:RegisterEffect(f)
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
function s.harpie(c) return c:IsCode(76812113,160424007) end
function s.mat(c) return c:IsAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_DRAGON) end
function s.contact(tp) return Duel.GetMatchingGroup(Card.IsAbleToDeckAsCost,tp,LOCATION_MZONE,0,nil):Filter(Card.IsFaceup,nil) end
function s.contactop(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end
function s.mark(e)
 local c=e:GetHandler()
 if c:IsSummonType(SUMMON_TYPE_FUSION) or (c:IsPreviousLocation(LOCATION_EXTRA) and c:GetMaterialCount()==2) then
  c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetFlagEffect(id)>0 end
end
function s.st(c) return c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.st,tp,0,LOCATION_ONFIELD,1,nil) end end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.st,tp,0,LOCATION_ONFIELD,1,1,nil)
 local c=e:GetHandler()
 if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and c:IsRelateToEffect(e) and c:IsFaceup() then
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(EFFECT_UPDATE_ATTACK) a:SetValue(1000) a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(a)
 end
end
