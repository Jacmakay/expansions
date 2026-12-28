local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetDescription(aux.Stringid(id,9))
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.zero(c) return c:IsMonster() and c:GetLevel()==0 end
function s.sp(c,e,tp) return s.zero(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.options(e,tp)
 return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_MZONE,1,nil),Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE,0,1,nil,e,tp),Duel.IsExistingMatchingCard(aux.FaceupFilter(s.zero),tp,LOCATION_MZONE,0,1,nil) and Duel.IsPlayerCanDraw(tp,2)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local a,b,c=s.options(e,tp)
 if chk==0 then return a or b or c end
 local opts,ids={},{}
 for i,v in ipairs({a,b,c}) do if v then opts[#opts+1]=aux.Stringid(id,i-1) ids[#ids+1]=i end end
 e:SetLabel(ids[Duel.SelectOption(tp,table.unpack(opts))+1])
end
function s.op(e,tp)
 local n=e:GetLabel()
 if n==1 then Duel.ChangePosition(Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_MZONE,nil),POS_FACEUP_ATTACK)
 elseif n==2 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 elseif n==3 and Duel.IsExistingMatchingCard(aux.FaceupFilter(s.zero),tp,LOCATION_MZONE,0,1,nil) then Duel.Draw(tp,2,REASON_EFFECT) end
end
