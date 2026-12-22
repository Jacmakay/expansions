-- Toon Dawn Fragment Shark
local s,id=GetID()
function s.initial_effect(c)
 local p=Effect.CreateEffect(c)
 p:SetType(EFFECT_TYPE_FIELD) p:SetCode(EFFECT_SPSUMMON_PROC)
 p:SetProperty(EFFECT_FLAG_UNCOPYABLE) p:SetRange(LOCATION_HAND)
 p:SetCondition(s.spcon) p:SetOperation(s.spop)
 c:RegisterEffect(p)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) e:SetCountLimit(1,id)
 e:SetCost(s.cost) e:SetTarget(s.tg) e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.mat(c,tp)
 return c:IsMonster() and c:IsAbleToGraveAsCost()
  and (c:IsLocation(LOCATION_HAND) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or c:IsLocation(LOCATION_MZONE) and c:IsFaceup())
end
function s.spcon(e,c)
 if not c then return true end
 local tp=c:GetControler()
 return Duel.IsExistingMatchingCard(s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c,tp)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.mat,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c,tp),REASON_COST)
end
function s.cf(c) return c:IsSpell() and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_HAND,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
function s.temp(c,tc,code,value)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_SINGLE) a:SetCode(code) a:SetValue(value)
 a:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) tc:RegisterEffect(a)
end
function s.op(e,tp)
 local c=e:GetHandler()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 local tc=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 if not tc then return end
 local atk=math.max(0,tc:GetBaseAttack())
 s.temp(c,tc,EFFECT_SET_ATTACK_FINAL,0)
 s.temp(c,tc,EFFECT_SET_DEFENSE_FINAL,0)
 if c:IsFaceup() and c:IsRelateToEffect(e) then s.temp(c,c,EFFECT_UPDATE_ATTACK,atk) end
end
