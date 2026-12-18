local s,id=GetID()
local SET=0x135
function s.initial_effect(c)
local e1=Effect.CreateEffect(c)
e1:SetType(EFFECT_TYPE_IGNITION)
e1:SetCode(EVENT_FREE_CHAIN)
e1:SetRange(LOCATION_HAND)
e1:SetCountLimit(1,{id,1})
e1:SetCondition(s.cond)
e1:SetTarget(s.selftg)
e1:SetOperation(s.selfop)
c:RegisterEffect(e1)
local e2=Effect.CreateEffect(c)
e2:SetType(EFFECT_TYPE_IGNITION)
e2:SetCode(EVENT_FREE_CHAIN)
e2:SetRange(LOCATION_MZONE)
e2:SetCountLimit(1,{id,2})

e2:SetTarget(s.attrtg)
e2:SetOperation(s.attrop)
c:RegisterEffect(e2)
s.install_link_credit()
local e4=Effect.CreateEffect(c)
e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
e4:SetCode(EVENT_BE_MATERIAL)
e4:SetRange(LOCATION_GRAVE)
e4:SetCountLimit(1,{id,4})
e4:SetCondition(function(e,tp,eg,ep,ev,re,r) return (r&REASON_LINK)~=0 end)
e4:SetProperty(EFFECT_FLAG_DELAY)
e4:SetTarget(s.revtg)
e4:SetOperation(s.revop)
c:RegisterEffect(e4)

end
function s.ign(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.sp(c,e,tp) return s.ign(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.selftg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end end
function s.selfop(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end end
function s.revop(e,tp) if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end local g=Duel.SelectMatchingCard(tp,s.sp,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,e:GetHandler(),e,tp) if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end end
function s.cond(e,tp) return Duel.IsExistingMatchingCard(function(c) return c:IsFaceup() and c:IsRace(RACE_CYBERSE) end,tp,LOCATION_MZONE,0,1,nil) end
function s.attrtg(e,tp,eg,ep,ev,re,r,rp,chk) return true end
function s.attrop(e,tp) local c=e:GetHandler() if not c:IsRelateToEffect(e) then return end local a=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL) local x=Effect.CreateEffect(c) x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_CHANGE_ATTRIBUTE) x:SetValue(a) x:SetReset(RESET_EVENT+RESETS_STANDARD) c:RegisterEffect(x) end

-- CP05: alternate material credit. The standard engine has no
-- EFFECT_LINK_MATERIAL constant. Keep the ordinary Link checks, including
-- zone availability, material filters and required physical material count.
function s.install_link_credit()
    if not Link or Link.CP05CreditInstalled then return end
    if type(Link.CheckGoal)~="function" or type(Link.GetLinkCount)~="function" then return end
    local original_goal=Link.CheckGoal
    Link.CheckGoal=function(tp,sg,lc,...)
        if not lc or not lc:IsSetCard(0x135) then
            return original_goal(tp,sg,lc,...)
        end
        local special={}
        for tc in aux.Next(sg) do
            if tc:IsFaceup() and tc:IsLocation(LOCATION_MZONE) and not tc:IsDisabled() then
                if tc:IsCode(190019714) then
                    special[#special+1]={tc,2}
                elseif tc:IsCode(190019717) then
                    special[#special+1]={tc,4}
                end
            end
        end
        if #special==0 then return original_goal(tp,sg,lc,...) end
        -- Try both normal and alternate credit for every eligible card.
        local args=table.pack(...)
        local normal_count=Link.GetLinkCount
        local chosen={}
        local function evaluate()
            Link.GetLinkCount=function(tc,...)
                for i,v in ipairs(special) do
                    if chosen[i] and tc==v[1] then return 1+v[2]*0x10000 end
                end
                return normal_count(tc,...)
            end
            local ok,result=pcall(original_goal,tp,sg,lc,table.unpack(args,1,args.n))
            Link.GetLinkCount=normal_count
            if not ok then error(result,0) end
            return result
        end
        local function try(i)
            if i>#special then return evaluate() end
            chosen[i]=false
            if try(i+1) then return true end
            chosen[i]=true
            return try(i+1)
        end
        return try(1)
    end
    Link.CP05CreditInstalled=true
end
