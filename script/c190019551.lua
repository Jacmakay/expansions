local s,id=GetID()
local V,N,W=190019091,190019548,190019555
function s.gz(c) return c:IsMonster() and c:IsRace(RACE_GALAXY|RACE_ZOMBIE) end
function s.rec(c) return s.gz(c) and c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,2,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g==0 then return false end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
 return false
end
function s.rf(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.canrev(e,tp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
function s.rev(e,tp) if not s.canrev(e,tp) then return false end
 local g=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 end
function s.ign(c,cost,hard,spell)
 local e=Effect.CreateEffect(c) e:SetDescription(aux.Stringid(id,0))
 if spell then e:SetType(EFFECT_TYPE_ACTIVATE) e:SetCode(EVENT_FREE_CHAIN) else e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE) end
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 if cost then e:SetCost(cost) end e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e) return e
end
function s.contact(c,a,b)
 c:EnableReviveLimit() Fusion.AddProcMix(c,true,true,a,b)
 Fusion.AddContactProc(c,function(tp) return Duel.GetMatchingGroup(function(x) return x:IsFaceup() and x:IsAbleToDeckAsCost() end,tp,LOCATION_MZONE,0,nil) end,function(g) Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST|REASON_MATERIAL|REASON_FUSION) end)
end
function s.mat(c,e,tp) return s.race(c) and c:IsMonster() and c:HasLevel() and (c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_NORMAL) and c:IsAbleToDeck() or not c:IsLocation(LOCATION_GRAVE) and c:IsAbleToGrave()) end
function s.check(g,rc,tp) return g:GetSum(Card.GetLevel)>=rc:GetLevel() and Duel.GetLocationCountFromEx(tp,tp,g:Filter(Card.IsLocation,nil,LOCATION_MZONE),rc)>0 end
function s.rc(c,e,tp,mg) return c:IsType(TYPE_RITUAL) and s.boss(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) and aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(g) return s.check(g,c,tp) end,0) end
function s.pool(e,tp) return Duel.GetMatchingGroup(s.mat,tp,s.locations(tp),0,nil,e,tp) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then local mg=s.pool(e,tp) return #mg>0 and Duel.IsExistingMatchingCard(s.rc,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg) end end
function s.ritual(e,tp) local mg=s.pool(e,tp) if #mg==0 then return false end
 local rc=Duel.SelectMatchingCard(tp,s.rc,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg):GetFirst() if not rc then return false end
 local g=aux.SelectUnselectGroup(mg,e,tp,1,#mg,function(g) return s.check(g,rc,tp) end,1,tp,HINTMSG_RELEASE) if #g==0 then return false end
 rc:SetMaterial(g) local gy=g:Filter(Card.IsLocation,nil,LOCATION_GRAVE) local rest=g-gy
 if #gy>0 then Duel.SendtoDeck(gy,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) end
 if #rest>0 then Duel.SendtoGrave(rest,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) end
 if Duel.SpecialSummon(rc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then rc:CompleteProcedure() return true end return false end
function s.race(c) return c:IsRace(RACE_GALAXY|RACE_FIEND|RACE_BEASTWARRIOR|RACE_ZOMBIE) end
s.boss=s.race
function s.locations(tp) return LOCATION_MZONE end
function s.initial_effect(c) s.contact(c,190019549,190019550) s.ign(c,nil,true) end
function s.df(c) return c:IsFacedown() and c:IsDestructable() end
function s.op(e,tp) if s.ritual(e,tp) and Duel.IsExistingMatchingCard(s.df,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.Destroy(Duel.SelectMatchingCard(tp,s.df,tp,0,LOCATION_ONFIELD,1,1,nil),REASON_EFFECT) end end
