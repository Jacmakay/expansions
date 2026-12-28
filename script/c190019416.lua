-- Crimson Nova Servitor of Infinity (190019416)
-- DARK / Fiend / Level 10 / ATK 3000 / DEF 0
-- Can Special Summon itself from hand in Attack Position if 3+ different
-- Fiend names exist in GY. Cannot be destroyed by monster effects from
-- monsters with <=3000 ATK. Can attack monsters twice each Battle Phase.
-- At the end of a Battle Phase in which it attacked: damage BOTH players 1000.
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_INDESTRUCTABLE_EFFECT then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019416,slot))
 return e
end
function s.initial_effect(c)
    -- Inherent Special Summon from hand.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM)
    e1:SetRange(LOCATION_HAND)
    e1:SetTargetRange(POS_FACEUP_ATTACK,0)
    e1:SetCondition(s.spcon)
    c:RegisterEffect(e1)
    -- Protection against effects activated by monsters with <=3000 ATK.
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e2:SetValue(s.indval)
    c:RegisterEffect(packProtectionHint(e2))
    -- One additional attack on a monster per Battle Phase.
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
    e3:SetValue(1)
    c:RegisterEffect(e3)
    -- Track attacks during each Battle Phase.
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    e4:SetRange(LOCATION_MZONE)
    e4:SetCode(EVENT_ATTACK_ANNOUNCE)
    e4:SetCondition(s.attackcon)
    e4:SetOperation(s.attackop)
    c:RegisterEffect(e4)
    -- Damage both players at the end of a Battle Phase it attacked in.
    local e5=Effect.CreateEffect(c)
    e5:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
    e5:SetDescription(aux.Stringid(id,9))
    e5:SetRange(LOCATION_MZONE)
    e5:SetCode(EVENT_PHASE+PHASE_BATTLE)
    e5:SetCategory(CATEGORY_DAMAGE)
    e5:SetCountLimit(1)
    e5:SetCondition(s.damcon)
    e5:SetTarget(s.damtg)
    e5:SetOperation(s.damop)
    c:RegisterEffect(e5)
end
function s.fiendfilter(c) return c:IsMonster() and c:IsRace(RACE_FIEND) end
function s.spcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    local g=Duel.GetMatchingGroup(s.fiendfilter,tp,LOCATION_GRAVE,0,nil)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and g:GetClassCount(Card.GetCode)>=3
end
function s.indval(e,re,rp)
    if not re or not re:IsActiveType(TYPE_MONSTER) then return false end
    local rc=re:GetHandler()
    return rc and rc:GetAttack()>=0 and rc:GetAttack()<=3000
end
function s.attackcon(e,tp,eg,ep,ev,re,r,rp)
    return Duel.GetAttacker()==e:GetHandler()
end
function s.attackop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
end
function s.damcon(e,tp) return e:GetHandler():GetFlagEffect(id)>0 end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,1000)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Damage(tp,1000,REASON_EFFECT,true)
    Duel.Damage(1-tp,1000,REASON_EFFECT,true)
    Duel.RDComplete()
end
