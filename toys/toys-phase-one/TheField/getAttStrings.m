function[attributeList] = getAttStrings()
%% stores list of bug attributes (aL) and their explanations (aE). 
aS = cell(1,2);

aProp(1,:) = {'walk speed' ['Walk speed consumes negligible energy and is a good speed for exploring the immediate environment']};
aProp(2,:) = {'run speed' ['Run speed consumes a small amount of energy and is good for traveling']};
aProp(3,:) = {'rush speed' ['Rushing is the maximum speed under most circumstances and can only be performed in short bursts']};
aProp(4,:) = {'mass' ['Total mass of bug not counting fat']};

aBodyPlan(1,:) = {'middle leg number' ['middle legs contribute to stability. Insect = 1, Spider = 2, Chilopod = 5-100)']};
aBodyPlan(2,:) = {'wings alowed' ['trait points can be spent on wings']};
aBodyPlan(3,:) = {'pedipalps alowed' ['initially allowed for spiders.']};

%% Morphometry
%%Each part has the following properties
aMorph2(1,:) = {'mass' ['By default, mass determines the strength of a body part']};
aMorph2(2,:) = {'length' ['length contributes to the speed and or reach of a limb']};
aMorph2(3,:) = {'armor' ['determines toughness, diverts mass from strength']};
aMorph2(4,:) = {'venom' ['envenoms bodipart with listed type. Diverts mass from strength']};
aMorph2(5,:) = {'color 1' ['foreground color']};
aMorph2(6,:) = {'color 2' ['background color']};
aMorph2(7,:) = {'pattern' ['color pattern.  useful for camaflouge']};
aMorph2(8,:) = {'spine' ['A spine on a limb becomes a gripping claw.  A spine most other places cn injur attakers. Multiple spines are possible']};

%%Parts
aMorph1(1,:) = {'head' ['Determines feeding speed']};
aMorph1(2,:) = {'thorax' ['Required for limb and wing strength.']};
aMorph1(3,:) = {'neck' ['set to 0 for spider and centiped body class.  Increases bite range']};
aMorph1(4,:) = {'front leg' ['can be used for attack. Poison claw on centipedes']};
aMorph1(5,:) = {'middle leg' ['helps with stability']};
aMorph1(6,:) = {'hind leg' ['determines running speed.  Can be used for some attacks.']};
aMorph1(7,:) = {'abdomen' ['Important for additional fat, venom, egg,  web storage in single thorax animals ']};
aMorph2(8,:) = {'front wings' ['flying or armor']};
aMorph2(9,:) = {'hind wings' ['flight wings']};
aMorph2(10,:) = {'antenna' ['antenna form the surface for most olfactory organs']};
aMorph2(11,:) = {'maxilla' ['help with handeling prey']};
aMorph2(12,:) = {'mandibles' ['primary feeding structure.  Can be used for attack']};
aMorph2(13,:) = {'Pedipalps' ['hands for spiders.']};


attributeList.Properties = aProp;
attributeList.BodyPlan = aBodyPlan;
attributeList.Morph1 = aMorph1;
attributeList.Morph2 = aMorph2;

