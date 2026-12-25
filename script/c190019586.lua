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
s.n=2
function s.initial_effect(c) s.ign(c,s.mill,true) end
function s.sp(c) return c:IsCode(160019156,160005052) and c:IsAbleToHand() end
function s.high(c) return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevelAbove(7) and c:IsAbleToHand() end
function s.pick(c) return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevelBelow(4) end
function s.options(e,tp) return Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE,0,1,nil),s.canrev(e,tp),Duel.IsExistingMatchingCard(s.high,tp,LOCATION_GRAVE,0,1,nil) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then local a,b,c=s.options(e,tp) return a or b or c end end
function s.op(e,tp) local a,b,c=s.options(e,tp) local o,m={},{} for i,v in ipairs({a,b,c}) do if v then o[#o+1]=aux.Stringid(id,i+3) m[#m+1]=i end end if #o==0 then return end local x=m[Duel.SelectOption(tp,table.unpack(o))+1] if x==1 then s.add(tp,s.sp) elseif x==2 then s.rev(e,tp) else s.add(tp,s.high) end end
