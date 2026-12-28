-- Voidvelgr Hecatoncheir of Peace | Creation Pack 03
local s,id=GetID()
function s.initial_effect(c)
    -- Optional alternative to the regular Tribute Summon. No reduced Set.
    -- Let the core procedure handle selection, materials and release.
    aux.AddNormalSummonProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,nil,s.tribute)

    local name=Effect.CreateEffect(c)
    name:SetType(EFFECT_TYPE_SINGLE)
    name:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    name:SetCode(EFFECT_CHANGE_CODE)
    name:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
    name:SetValue(160317007)
    c:RegisterEffect(name)

    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetDescription(aux.Stringid(id,9))
    e:SetRange(LOCATION_MZONE)
    e:SetCategory(CATEGORY_DAMAGE|CATEGORY_DESTROY)
    e:SetCountLimit(1,id)
    e:SetCost(s.cost)
    e:SetOperation(s.resolve)
    c:RegisterEffect(e)
end
function s.tribute(tc)
    return tc:IsRace(RACE_FAIRY|RACE_GALAXY)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAttackPos() and c:IsCanChangePosition() end
    Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
end
function s.level8(tc)
    return tc:IsFaceup() and tc:IsLevel(8)
end
function s.resolve(e,tp)
    Duel.Damage(1-tp,1000,REASON_EFFECT)
    if not Duel.IsExistingMatchingCard(s.level8,tp,LOCATION_MZONE,0,1,nil)
        or Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)==0 then return end
    Duel.BreakEffect()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
    local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
    if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
