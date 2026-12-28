-- New Memory: The Sage’s Teachings
-- Custom Rush Duel | 190019117
local s,id=GetID()
function s.initial_effect(c)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetDescription(aux.Stringid(id,9))
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCategory(CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local g=Duel.GetMatchingGroup(function(c) return c:IsRace(RACE_WARRIOR|RACE_SPELLCASTER) and c:IsAbleToDeckOrExtraAsCost() end,tp,LOCATION_GRAVE,0,nil)
    local function valid(a,b) return a~=b and ((a:IsRace(RACE_WARRIOR) and b:IsRace(RACE_SPELLCASTER)) or (a:IsRace(RACE_SPELLCASTER) and b:IsRace(RACE_WARRIOR))) end
    local function first(c) return g:IsExists(valid,1,c,c) end
    if chk==0 then return g:IsExists(first,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local a=g:FilterSelect(tp,first,1,1,nil):GetFirst()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local b=g:FilterSelect(tp,valid,1,1,a,a):GetFirst()
    Duel.SendtoDeck(Group.FromCards(a,b),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
    Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,2,tp,0)
end
function s.sf(c,e,tp) return (c:IsCode(190019100)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.revive(e,tp,loc,oploc,max)
    local ft=math.min(max or 1,Duel.GetLocationCount(tp,LOCATION_MZONE))
    if ft<=0 then return 0 end
    local g=Duel.GetMatchingGroup(s.sf,tp,loc,oploc,nil,e,tp)
    if #g==0 then return 0 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    return Duel.SpecialSummon(g:Select(tp,1,math.min(ft,#g),nil),0,tp,tp,false,false,POS_FACEUP)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    if Duel.Draw(tp,2,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sf,tp,LOCATION_HAND,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.BreakEffect()
        s.revive(e,tp,LOCATION_HAND,0,1)
    end
end
