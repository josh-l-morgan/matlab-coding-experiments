function[bP] = getBodyPlans(bpClass,bpOrder)

bP.bodyParts = {'maxilla';'mandibles';'pedipalps';'front leg';'mid leg';...
    'hind leg'; 'stinger';'head';'thorax';'neck';'abdomen';'front wings';...
    'hind wings';'antenna'};

switch bpClass
    case 'custom'
        bP.attackLimbs = {'maxilla' ; 'mandibles'; 'pedipalps'; 'front leg'; ,...
            'mid leg'; 'hind leg'; 'stinger'};
    case 'bipod'
        bP.attackLimbs = {'front leg';'mid leg'};
    case 'hexapod'
        bP.attackLimbs = {'mandibles';'front leg';'stinger'};
    case 'arachnid'
        bP.attackLimbs = {'mandibles';'pedipalps';'stinger'};
    case 'chilopod'
end



