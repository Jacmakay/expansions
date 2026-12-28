-- Yhwach — Blade of the Almighty
-- Custom Rush Duel | 190019158
local s,id=GetID()
-- Display protection on the original effect, with its existing scope and reset.
local function packProtectionHint(e)
 local code=e:GetCode()
 local slot
 if code==EFFECT_CANNOT_TO_DECK then slot=8
 else return e end
 local flags,flags2=e:GetProperty()
 e:SetProperty(flags|EFFECT_FLAG_CLIENT_HINT,flags2)
 e:SetDescription(aux.Stringid(190019158,slot))
 return e
end
function s.initial_effect(c)
    c:EnableReviveLimit()
    Fusion.AddProcMix(c,false,true,190019155,190019214)
    local ep=Effect.CreateEffect(c)
    ep:SetType(EFFECT_TYPE_SINGLE) ep:SetCode(EFFECT_CANNOT_TO_DECK)
    ep:SetProperty(EFFECT_FLAG_SINGLE_RANGE) ep:SetRange(LOCATION_MZONE)
    ep:SetCondition(function(e) local n=Duel.GetCurrentChain(); return e:GetHandler():IsFaceup() and n>0 and Duel.GetChainInfo(n,CHAININFO_TRIGGERING_PLAYER)~=e:GetHandlerPlayer() end)
    -- Cannot-to-deck has no effect-source value; limit to opponent's resolving effect.
    ep:SetValue(aux.TRUE)
    c:RegisterEffect(packProtectionHint(ep))
    local el=Effect.CreateEffect(c)
    el:SetType(EFFECT_TYPE_FIELD) el:SetCode(EFFECT_CANNOT_LOSE_LP)
    el:SetProperty(EFFECT_FLAG_PLAYER_TARGET) el:SetRange(LOCATION_MZONE)
    el:SetTargetRange(1,0) el:SetCondition(function(e) return s.snap~=nil and Duel.GetFlagEffect(e:GetHandlerPlayer(),id)==0 end)
    c:RegisterEffect(el)
    local er=Effect.CreateEffect(c)
    er:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) er:SetCode(EVENT_ADJUST) er:SetRange(LOCATION_MZONE)
    er:SetCondition(function(e,tp) return not s.restoring and s.snap and Duel.GetLP(tp)==0 and Duel.GetFlagEffect(tp,id)==0 end)
    er:SetOperation(s.rewind)
    c:RegisterEffect(er)
    if not s.global_check then
        s.global_check=true
        local ge=Effect.GlobalEffect() ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS) ge:SetCode(EVENT_PHASE_START+PHASE_DRAW)
        ge:SetOperation(s.remember) Duel.RegisterEffect(ge,0)
    end
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_IGNITION)
    e:SetRange(LOCATION_MZONE)
    e:SetCountLimit(1)
    e:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON|CATEGORY_ATKCHANGE)
    e:SetCost(s.cost)
    e:SetTarget(s.tg)
    e:SetOperation(s.op)
    c:RegisterEffect(e)
end
function s.cf(c) return (c:IsMonster()) and c:IsAbleToDeckOrExtraAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.cf,tp,LOCATION_GRAVE,0,2,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.cf,tp,LOCATION_GRAVE,0,2,2,nil),nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.atk(c,owner,n,final,lasting)
    if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) then return end
    local e=Effect.CreateEffect(owner)
    e:SetType(EFFECT_TYPE_SINGLE)
    e:SetCode(final and EFFECT_SET_ATTACK_FINAL or EFFECT_UPDATE_ATTACK)
    e:SetValue(n)
    e:SetReset(RESET_EVENT|RESETS_STANDARD|(lasting and 0 or RESET_PHASE|PHASE_END))
    c:RegisterEffect(packProtectionHint(e))
end
function s.rf(c) return c:IsFaceup() and c:IsType(TYPE_FUSION|TYPE_RITUAL) and c:IsAbleToDeck() end
function s.mf(c,e,tp) return c:IsLocation(LOCATION_GRAVE) and c:GetControler()==tp and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.rf,tp,0,LOCATION_MZONE,1,nil) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,s.rf,tp,0,LOCATION_MZONE,1,2,nil)
    local materials={}
    for tc in aux.Next(g) do
        local mg=tc:GetMaterial()
        if mg then materials[tc]=mg:Clone() end
    end
    if #g==0 or Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
    local mats=Group.CreateGroup()
    for tc,mg in pairs(materials) do
        if tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) then mats:Merge(mg) end
    end
    local p=1-tp
    local mg=mats:Filter(s.mf,nil,e,p)
    local ft=Duel.GetLocationCount(p,LOCATION_MZONE)
    if #mg==0 or ft<=0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
    if #mg>ft then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON) mg=mg:Select(tp,ft,ft,nil) end
    Duel.BreakEffect()
    local summoned=Group.CreateGroup()
    for tc in aux.Next(mg) do
        if Duel.SpecialSummonStep(tc,0,tp,p,false,false,POS_FACEUP_ATTACK) then summoned:AddCard(tc) end
    end
    Duel.SpecialSummonComplete()
    for tc in aux.Next(summoned) do s.atk(tc,e:GetHandler(),0,true,true) end
end

-- Experimental Turn 1 snapshot; physical cards/LP only, based on the existing Samasara approach.
function s.remember(e,tp)
    if s.snap or Duel.GetTurnCount()~=1 then return end
    local loc=LOCATION_DECK|LOCATION_HAND|LOCATION_MZONE|LOCATION_SZONE|LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_EXTRA
    local g=Duel.GetFieldGroup(0,loc,loc) g:KeepAlive()
    s.snap={group=g,lp={[0]=Duel.GetLP(0),[1]=Duel.GetLP(1)},cards={}}
    for tc in aux.Next(g) do
        table.insert(s.snap.cards,{card=tc,location=tc:GetLocation(),player=tc:GetControler(),owner=tc:GetOwner(),sequence=tc:GetSequence(),position=tc:GetPosition()})
    end
end
function s.rewind(e,tp)
    local snap=s.snap
    if not snap or s.restoring then return end
    s.restoring=true
    -- Restore LP first so that the loss-prevention effect can safely expire when this card leaves the field.
    Duel.SetLP(0,snap.lp[0]) Duel.SetLP(1,snap.lp[1])
    Duel.RegisterFlagEffect(tp,id,0,0,1)
    Duel.DisableShuffleCheck()
    local field=Duel.GetFieldGroup(0,LOCATION_ONFIELD,LOCATION_ONFIELD)
    if #field>0 then Duel.SendtoGrave(field,REASON_RULE) end
    local decks=Duel.GetFieldGroup(0,LOCATION_DECK,LOCATION_DECK)
    if #decks>0 then Duel.SendtoGrave(decks,REASON_RULE) end
    for _,v in ipairs(snap.cards) do
        local tc,p,loc=v.card,v.player,v.location
        if loc==LOCATION_GRAVE and not tc:IsLocation(loc) then Duel.SendtoGrave(tc,REASON_RULE,p)
        elseif loc==LOCATION_HAND and (not tc:IsLocation(loc) or tc:GetControler()~=p) then Duel.SendtoHand(tc,p,REASON_RULE)
        elseif loc==LOCATION_REMOVED and (not tc:IsLocation(loc) or tc:GetPosition()~=v.position) then Duel.Remove(tc,v.position,REASON_RULE,p)
        elseif loc==LOCATION_EXTRA and not tc:IsLocation(loc) then Duel.SendtoDeck(tc,v.owner,SEQ_DECKBOTTOM,REASON_RULE) end
    end
    for p=0,1 do
        local d={}
        for _,v in ipairs(snap.cards) do if v.location==LOCATION_DECK and v.player==p then table.insert(d,v) end end
        table.sort(d,function(a,b) return a.sequence>b.sequence end)
        for _,v in ipairs(d) do Duel.SendtoDeck(v.card,p,SEQ_DECKBOTTOM,REASON_RULE) end
    end
    for _,v in ipairs(snap.cards) do
        if v.location==LOCATION_MZONE or v.location==LOCATION_SZONE then
            local loc=v.location
            if loc==LOCATION_SZONE and v.sequence==5 and v.card:IsType(TYPE_FIELD) then loc=LOCATION_FZONE end
            Duel.MoveToField(v.card,tp,v.player,loc,v.position,true,1<<v.sequence)
        end
    end
    Duel.SetLP(0,snap.lp[0]) Duel.SetLP(1,snap.lp[1])
    s.restoring=false
end
