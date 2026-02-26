function[bP] = getBodyPlan(bpClass,bpOrder)
bpClass
bP.bodyParts = {'maxilla';'mandibles';'pedipalps';'front leg';'mid leg';...
    'hind leg'; 'stinger';'head';'thorax';'neck';'abdomen';'front wings';...
    'hind wings';'antenna'};

% maxilla = 1; mandibles = 2; pedipalps = 3; frontLeg = 4; midLeg = 5;
% hindLeg = 6; stinger = 7; head = 8; thorax = 9; neck = 10; abdomen 



walkingLegs = {'front leg'; 'mid leg'; 'hind leg'};
venomGlands = {};
bP.brain = 1;
bP.runningLeg = strmatch('hind leg',bP.bodyParts);
disAllow = {'front wings'; 'hind wings';'pedipalps'};

%% Type List
bP.typeList{1} = {'feeding','pinchers'};
bP.typeList{2} = {'chewing', 'lance','fangs','pinchers'};
bP.typeList{3} = {'norm','pinchers'};
bP.typeList{4} = {'walking','pinchers','manipulators'};
bP.typeList{5} = {'none','one pair','two pair','ten pair'};
bP.typeList{6} = {'walking','running','jumping'};
bP.typeList{7} = {'lance','hook'};
bP.typeList{8} = {'norm'};
bP.typeList{9} = {'norm'};
bP.typeList{10} = {'norm'};
bP.typeList{11} = {'norm'};
bP.typeList{12} = {'norm','wing covers'};
bP.typeList{13} = {'norm'};
bP.typeList{14} = {'thread','feathered'};

%% Set Abilities
bP.potAbilities = {'land on target';'capture limb'};
bP.abilities = {};

switch bpClass
    case 'Custom'
        attackLimbs = {'maxilla' ; 'mandibles'; 'pedipalps'; 'front leg'; ,...
            'mid leg'; 'hind leg'; 'stinger'};
        venomGlands = bP.bodyParts;
        disAllow = {};
    case 'Bipod'
        attackLimbs = {'front leg';'mid leg'};
        walkingLegs = {'hind leg'};
        venomGlands = {'mid leg'};
        bP.brain = 2;
        bP.typeList{5} = {'none','one pair'};
        bP.potAbilities = cat(1,bP.potAbilities,{'harvest limb'});
    case 'Hexapod'
        attackLimbs = {'mandibles';'front leg';'stinger'};
        venomGlands = {'stinger',;'abdomen'};
        disAllow = {'pedipalps'};
        bP.typeList{5} = {'one pair'};
    case 'Arachnid'
        attackLimbs = {'mandibles';'pedipalps';'stinger'};
        venomGlands = {'mandibles';'stinger'};
        disAllow = {'front wings'; 'hind wings';'antenna';'neck';'front wings';'hind wings'};
        bP.typeList{5} = {'two pair'};
        bP.potAbilities = cat(1,bP.potAbilities,{'web wrap'});
    case 'Chilopod'
        attackLimbs = {'mandibles';'front leg'};
        venomGlands = {'front leg'};
        disAllow = {'front wings'; 'hind wings';'pedipalps';'stinger'};
        bP.typeList{4} = {'forcipules'};
        bP.typeList{5} = {'ten pair','twenty pair','hundred pair'};
        bP.abilities = cat(1,bP.abilities,{'burrow'});
end

for i = 1:length(bP.bodyParts);
    typeList = bP.typeList{i};
    bP.typeString{i} = typeList{1};
end

%% Translate
for i = 1:length(attackLimbs)
    bP.attackLimbs(i)= strmatch(attackLimbs{i},bP.bodyParts);
end
for i = 1:length(walkingLegs)
    bP.walkingLegs(i)= strmatch(walkingLegs{i},bP.bodyParts);
end



%% Set Allowed
bP.allowTrait = ones(length(bP.bodyParts),10);
for i = 1:length(disAllow)
    disAllowID(i)= strmatch(disAllow{i},bP.bodyParts);
    bP.allowTrait(disAllowID(i),:) = 0;
end
if exist('disAllowID')
    bP.Allow = setdiff(1:length(bP.bodyParts),disAllowID);
else
    bP.Allow = 1:length(bP.bodyParts);
end

bP.allowTrait(:,4) = 0;
for i = 1:length(venomGlands)
    bP.allowTrait(strmatch(venomGlands{i},bP.bodyParts),4)=1;
end

%% define minimum traits
startTraits =  zeros(length(bP.bodyParts),8);
startTraits(bP.Allow,1:2) = 5;
startTraits(bP.Allow,3) = 1;
bP.traits = startTraits;
bP.minTraits = startTraits;
























