local s,id=GetID()
function s.ign(c,cost,hard)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_IGNITION) e:SetRange(LOCATION_MZONE)
 if hard then e:SetCountLimit(1,id) else e:SetCountLimit(1) end
 e:SetCost(cost) e:SetTarget(s.tg) e:SetOperation(s.op) c:RegisterEffect(e)
end
function s.mill(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDiscardDeckAsCost(tp,s.n) end
 Duel.DiscardDeck(tp,s.n,REASON_COST)
end
function s.rec(c) return c:IsAbleToDeckAsCost() end
function s.recycle(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.rec,tp,LOCATION_GRAVE,0,s.n,nil) end
 Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.rec,tp,LOCATION_GRAVE,0,s.n,s.n,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.name(c,code,range)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_CHANGE_CODE) e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) e:SetRange(range) e:SetValue(code) c:RegisterEffect(e)
end
function s.atk(c,v,reset)
 local e=Effect.CreateEffect(c) e:SetType(EFFECT_TYPE_SINGLE) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(v) e:SetReset(reset or (RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)) c:RegisterEffect(e)
end
function s.rf(c,e,tp) return s.pick(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
function s.canrev(e,tp,opp) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.rf,tp,LOCATION_GRAVE,opp or 0,1,nil,e,tp) end
function s.rev(e,tp,opp)
 if not s.canrev(e,tp,opp) then return nil end
 local c=Duel.SelectMatchingCard(tp,s.rf,tp,LOCATION_GRAVE,opp or 0,1,1,nil,e,tp):GetFirst()
 if c and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then return c end
end
function s.add(tp,f)
 local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) return true end
end
local codes={160024047,160024048,160024061,160024008}
function s.initial_effect(c)
 s.name(c,160024046,LOCATION_ALL)
 local a=Effect.CreateEffect(c) a:SetType(EFFECT_TYPE_ACTIVATE) a:SetCode(EVENT_FREE_CHAIN) a:SetCost(s.cost) a:SetTarget(s.tg) a:SetOperation(s.op) c:RegisterEffect(a)
end
function s.cf(c,code) return c:IsAbleToDeckAsCost() and (c:IsCode(code) or code==160024008 and c:IsCode(160024108)) end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then for _,code in ipairs(codes) do if not Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,1,nil,code) then return false end end return true end
 local g=Group.CreateGroup() for _,code in ipairs(codes) do g:Merge(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,1,1,g,code)) end Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.rc(c,e,tp) return c:IsType(TYPE_RITUAL) and c:IsCode(160024037,190019560) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true,POS_FACEUP) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.rc,tp,LOCATION_EXTRA,0,1,nil,e,tp) end end
function s.op(e,tp)
 local c=Duel.SelectMatchingCard(tp,s.rc,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst() if not c then return end
 c:SetMaterial(Group.CreateGroup()) if Duel.SpecialSummon(c,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then c:CompleteProcedure() end
end
