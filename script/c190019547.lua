local s,id=GetID()
function s.ship(c) return c:IsCode(160007052,160448006) end
function s.fairy(c) return c:IsRace(RACE_FAIRY) and c:IsMonster() end
function s.union(c) return s.fairy(c) and c:IsType(TYPE_UNION) end
function s.recover(c) return (s.ship(c) or c:IsCode(190019544)) and c:IsAbleToHand() end
function s.seven(c) return s.fairy(c) and c:IsLevel(7) end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.discard(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,nil) end
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,1,nil),REASON_COST)
end
function s.recycle(c) return s.fairy(c) and c:IsAbleToDeckAsCost() end
function s.shuffle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recycle,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.recycle,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function s.atk(c,v)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(v) e:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END) c:RegisterEffect(e)
end
function s.revivefilter(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.revive(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return nil end
 local g=Duel.SelectMatchingCard(tp,s.revivefilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 local tc=g:GetFirst() if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then return tc end
end
function s.handproc(c)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_FIELD) e:SetCode(EFFECT_SPSUMMON_PROC) e:SetProperty(EFFECT_FLAG_UNCOPYABLE) e:SetRange(LOCATION_HAND) e:SetCondition(s.handcon) c:RegisterEffect(e)
end
function s.handcon(e,c)
 if c==nil then return true end local tp=c:GetControler()
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.handfilter,tp,LOCATION_GRAVE,0,1,nil)
end
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0)) e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
s.n=2
function s.initial_effect(c)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,190019540,190019542)
 local p=Effect.CreateEffect(c) p:SetType(EFFECT_TYPE_FIELD) p:SetCode(EFFECT_SPSUMMON_PROC) p:SetDescription(aux.Stringid(id,2)) p:SetProperty(EFFECT_FLAG_UNCOPYABLE) p:SetRange(LOCATION_EXTRA) p:SetCondition(s.fcon) p:SetOperation(s.fop) p:SetValue(SUMMON_TYPE_FUSION) c:RegisterEffect(p)
 local e=s.ign(c,s.mill,true) e:SetCondition(function(e) return e:GetHandler():IsStatus(STATUS_SPSUMMON_TURN) end)
end
function s.ufilter(c,code)
 return c:IsFaceup() and c:IsCode(code) and c:IsAbleToDeckAsCost()
end
function s.ufpair(a,b,c,tp)
 if a==b then return false end
 local g=Group.FromCards(a,b)
 return Duel.GetLocationCountFromEx(tp,tp,g,c)>0
end
function s.ufirst(a,g,c,tp)
 return g:IsExists(s.ufpair,1,nil,a,c,tp)
end
function s.fcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local a=Duel.GetMatchingGroup(s.ufilter,tp,LOCATION_ONFIELD,0,nil,190019540)
 local b=Duel.GetMatchingGroup(s.ufilter,tp,LOCATION_ONFIELD,0,nil,190019542)
 return a:IsExists(s.ufirst,1,nil,b,c,tp)
end
function s.fop(e,tp,eg,ep,ev,re,r,rp,c)
 local a=Duel.GetMatchingGroup(s.ufilter,tp,LOCATION_ONFIELD,0,nil,190019540)
 local b=Duel.GetMatchingGroup(s.ufilter,tp,LOCATION_ONFIELD,0,nil,190019542)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
 local ac=a:Filter(s.ufirst,nil,b,c,tp):Select(tp,1,1,nil):GetFirst()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)
 local bc=b:Filter(s.ufpair,nil,ac,c,tp):Select(tp,1,1,nil):GetFirst()
 local g=Group.FromCards(ac,bc)
 c:SetMaterial(g)
 Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_COST|REASON_MATERIAL|REASON_FUSION)
 Duel.SortDeckbottom(tp,tp,2)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.recover,tp,LOCATION_GRAVE,0,1,nil) end
end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.recover,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 if Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  Duel.Destroy(Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil),REASON_EFFECT)
 end
end
