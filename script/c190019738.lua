-- Six Samurai Soul- Ryu Force Levi
local s,id=GetID()
local B,A,S=0x3,0x3d,0x16d
s.listed_series={A,S}
function s.initial_effect(c)
 c:EnableReviveLimit()
 c:EnableCounterPermit(B)
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(function(mc) return mc:IsRace(RACE_WARRIOR) end),1,99)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_COUNTER|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetCondition(function(e) return e:GetHandler():GetCounter(B)>0 end)
 e2:SetValue(function(e,re,rp) return rp~=e:GetHandlerPlayer() end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,{id,1})
 e3:SetHintTiming(0,TIMING_MAIN_END|TIMING_BATTLE_START|TIMING_BATTLE_END)
 e3:SetCondition(s.qcon)
 e3:SetTarget(s.qtg)
 e3:SetOperation(s.qop)
 c:RegisterEffect(e3)
end
function s.spfilter(c,e,tp) return c:IsMonster() and (c:IsSetCard(A) or c:IsSetCard(S)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsCanAddCounter(B,4) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsFaceup() or not c:AddCounter(B,4) then return end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function s.qcon(e,tp)
 local p=Duel.GetCurrentPhase()
 return p==PHASE_MAIN1 or p==PHASE_MAIN2 or p==PHASE_BATTLE_START or p==PHASE_BATTLE_STEP or p==PHASE_BATTLE
end
function s.qfilter(c,mc,mg)
 return (c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(mc,mg)) or (c:IsType(TYPE_LINK) and c:IsLinkSummonable(mc,mg))
end
function s.qtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 if chk==0 then return Duel.IsExistingMatchingCard(s.qfilter,tp,LOCATION_EXTRA,0,1,nil,c,mg) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.qop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) or not c:IsControler(tp) then return end
 local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.qfilter,tp,LOCATION_EXTRA,0,1,1,nil,c,mg):GetFirst()
 if not tc then return end
 if tc:IsType(TYPE_SYNCHRO) then Duel.SynchroSummon(tp,tc,c,mg) else Duel.LinkSummon(tp,tc,c,mg) end
end
